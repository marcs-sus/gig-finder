// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/gig_model.dart';
import '../../providers/shell_controller.dart';
import '../../providers/user_provider.dart';
import '../../repositories/gig_repository.dart';
import '../../widgets/gig_card.dart';
import '../../widgets/gig_detail_sheet.dart';

class SearchGigsTab extends StatefulWidget {
  const SearchGigsTab({super.key});

  @override
  State<SearchGigsTab> createState() => _SearchGigsTabState();
}

class _SearchGigsTabState extends State<SearchGigsTab>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedTags = <String>{};

  Stream<List<GigModel>>? _cachedStream;
  String? _cachedCity;
  int _lastSearchRequestId = 0;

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

  Stream<List<GigModel>>? _streamForCity(String? city) {
    final trimmed = city?.trim() ?? '';
    if (trimmed.isEmpty) {
      _cachedCity = null;
      _cachedStream = null;
      return null;
    }

    if (_cachedCity != trimmed || _cachedStream == null) {
      _cachedCity = trimmed;
      _cachedStream = context.read<GigRepository>().streamActiveGigsByCity(
        trimmed,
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

  @override
  Widget build(BuildContext context) {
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

    final city = context.watch<UserProvider>().profile?.city;
    final stream = _streamForCity(city);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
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
          const _MapPlaceholder(),
          _buildSearchView(context, city, stream),
        ],
      ),
    );
  }

  Widget _buildSearchView(
    BuildContext context,
    String? city,
    Stream<List<GigModel>>? stream,
  ) {
    final trimmedCity = city?.trim() ?? '';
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
        const SizedBox(height: 4),
        Expanded(
          child: trimmedCity.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Set your city in Profile to see gigs in your area.',
                      textAlign: TextAlign.center,
                    ),
                  ),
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
          return const Center(child: Text('Could not load gigs.'));
        }

        final gigs = snapshot.data ?? const <GigModel>[];
        final availableTags = <String>{
          for (final gig in gigs) ...gig.tags,
          ..._selectedTags,
        }.toList()..sort();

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
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('No gigs match your filters.'),
                      ),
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

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.map_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('Map coming soon', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Gig markers will appear here in a future update.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
