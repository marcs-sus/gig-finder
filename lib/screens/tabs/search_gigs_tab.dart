// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/gig_model.dart';
import '../../providers/shell_controller.dart';
import '../../providers/user_provider.dart';
import '../../repositories/gig_repository.dart';
import '../../widgets/gig_card.dart';
import '../../widgets/gig_detail_sheet.dart';
import '../../widgets/gig_map.dart';

class SearchGigsTab extends StatefulWidget {
  const SearchGigsTab({super.key});

  @override
  State<SearchGigsTab> createState() => _SearchGigsTabState();
}

class _SearchGigsTabState extends State<SearchGigsTab>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedTags = <String>{};

  Stream<List<GigModel>>? _cachedStream;
  String? _cachedCity;
  int _lastSearchRequestId = 0;

  /// City chosen manually; `null` keeps using the profile city.
  String? _cityOverride;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 1);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Stream<List<GigModel>>? _streamForCity(String city) {
    if (city.isEmpty) {
      _cachedCity = null;
      _cachedStream = null;
      return null;
    }

    if (_cachedCity != city || _cachedStream == null) {
      _cachedCity = city;
      _cachedStream = context.read<GigRepository>().streamActiveGigsByCity(
        city,
      );
    }

    return _cachedStream;
  }

  void _toggleTag(String value, bool selected) {
    setState(() {
      if (selected) {
        _selectedTags.add(value);
      } else {
        _selectedTags.remove(value);
      }
    });
  }

  Future<void> _changeCity(String currentCity) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _CityDialog(initial: currentCity),
    );
    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _cityOverride = result.isEmpty ? null : result;
      _selectedTags.clear();
      _cachedCity = null;
      _cachedStream = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final shell = context.watch<ShellController>();
    if (shell.searchTabRequestId != _lastSearchRequestId) {
      _lastSearchRequestId = shell.searchTabRequestId;
      final target = shell.requestedSearchTab.clamp(0, 1).toInt();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && target != _tabController.index) {
          _tabController.animateTo(target);
        }
      });
    }

    final profileCity = context.watch<UserProvider>().profile?.city.trim();
    final city = (_cityOverride ?? profileCity ?? '').trim();
    final stream = _streamForCity(city);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: [
          IconButton(
            tooltip: 'Change city',
            icon: const Icon(Icons.edit_location_alt_outlined),
            onPressed: () => _changeCity(city),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const <Widget>[
            Tab(text: 'Map'),
            Tab(text: 'Search'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: <Widget>[
          _buildMapView(context, city, stream),
          _buildSearchView(context, city, stream),
        ],
      ),
    );
  }

  Widget _buildMapView(
    BuildContext context,
    String city,
    Stream<List<GigModel>>? stream,
  ) {
    if (city.isEmpty) {
      return const _Message(
        icon: Icons.location_city,
        text:
            'Set your city in Profile or tap the city button to browse '
            'gigs in another city.',
      );
    }

    final currentStream = stream;
    if (currentStream == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<List<GigModel>>(
      stream: currentStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const _Message(
            icon: Icons.error_outline,
            text: 'Could not load gigs. Try again.',
          );
        }

        final gigs = snapshot.data ?? const <GigModel>[];
        final located = gigs
            .where((gig) => gig.location != null)
            .toList(growable: false);

        if (located.isEmpty) {
          return _Message(
            icon: Icons.map_outlined,
            text: 'No active gigs with a location in $city yet.',
          );
        }

        return GigMap(
          key: ValueKey<String>('map-$city'),
          gigs: located,
          onGigTap: (gig) => GigDetailSheet.show(context, gig),
        );
      },
    );
  }

  Widget _buildSearchView(
    BuildContext context,
    String city,
    Stream<List<GigModel>>? stream,
  ) {
    final query = _searchController.text.trim().toLowerCase();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Search by title',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.clear),
                      onPressed: _searchController.clear,
                    ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const Icon(Icons.place_outlined, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  city.isEmpty ? 'No city selected' : city,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => _changeCity(city),
                child: const Text('Change'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: city.isEmpty
              ? const _Message(
                  icon: Icons.location_city,
                  text:
                      'Set your city in Profile or tap Change to browse '
                      'gigs in another city.',
                )
              : _buildResults(context, stream, query),
        ),
      ],
    );
  }

  Widget _buildResults(
    BuildContext context,
    Stream<List<GigModel>>? stream,
    String query,
  ) {
    final currentStream = stream;
    if (currentStream == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<List<GigModel>>(
      stream: currentStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const _Message(
            icon: Icons.error_outline,
            text: 'Could not load gigs. Try again.',
          );
        }

        final gigs = snapshot.data ?? const <GigModel>[];
        final tagCounts = <String, int>{};
        for (final gig in gigs) {
          for (final tag in gig.tags) {
            tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
          }
        }
        for (final tag in _selectedTags) {
          tagCounts.putIfAbsent(tag, () => 0);
        }
        final availableTags = tagCounts.keys.toList()
          ..sort((a, b) {
            final byCount = tagCounts[b]!.compareTo(tagCounts[a]!);
            return byCount != 0 ? byCount : a.compareTo(b);
          });

        final filtered = gigs
            .where((gig) {
              final matchesTitle =
                  query.isEmpty || gig.title.toLowerCase().contains(query);
              final matchesTags =
                  _selectedTags.isEmpty || gig.tags.any(_selectedTags.contains);
              return matchesTitle && matchesTags;
            })
            .toList(growable: false);

        return Column(
          children: [
            if (availableTags.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    for (final tag in availableTags)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(tag),
                          selected: _selectedTags.contains(tag),
                          onSelected: (selected) => _toggleTag(tag, selected),
                        ),
                      ),
                    if (_selectedTags.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(_selectedTags.clear);
                        },
                        child: const Text('Clear'),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Expanded(
              child: filtered.isEmpty
                  ? const _Message(
                      icon: Icons.search_off,
                      text: 'No gigs match your filters.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final gig = filtered[index];
                        return GigCard(
                          gig: gig,
                          onTap: () => GigDetailSheet.show(context, gig),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _CityDialog extends StatefulWidget {
  const _CityDialog({required this.initial});

  final String initial;

  @override
  State<_CityDialog> createState() => _CityDialogState();
}

class _CityDialogState extends State<_CityDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final city = _controller.text.trim();
    if (city.isNotEmpty) {
      Navigator.pop(context, city);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('City'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'City name'),
        onSubmitted: (_) => _apply(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, ''),
          child: const Text('My city'),
        ),
        FilledButton(onPressed: _apply, child: const Text('Apply')),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
