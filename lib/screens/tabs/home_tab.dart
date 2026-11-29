// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/gig_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/shell_controller.dart';
import '../../providers/user_provider.dart';
import '../../repositories/gig_repository.dart';
import '../profile_screen.dart';
import '../publish_gig_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  Future<void> _openPublish(BuildContext context) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const PublishGigScreen()),
    );

    if (saved == true && context.mounted) {
      context.read<ShellController>().selectTab(1);
    }
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProvider>().profile;
    final uid = context.watch<AuthProvider>().user?.uid;
    final theme = Theme.of(context);
    final greeting = profile == null || profile.displayName.trim().isEmpty
        ? 'Hello!'
        : 'Hello, ${profile.displayName}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('BicoLocal'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => _openProfile(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(greeting, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Find work or post a gig in your city.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _openPublish(context),
            icon: const Icon(Icons.add),
            label: const Text('Publish gig'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.read<ShellController>().openSearchTab(0),
            icon: const Icon(Icons.map_outlined),
            label: const Text('View map'),
          ),
          const SizedBox(height: 24),
          _Counters(uid: uid, city: profile?.city),
        ],
      ),
    );
  }
}

class _Counters extends StatefulWidget {
  const _Counters({required this.uid, required this.city});

  final String? uid;
  final String? city;

  @override
  State<_Counters> createState() => _CountersState();
}

class _CountersState extends State<_Counters> {
  Stream<List<GigModel>>? _myGigsStream;
  Stream<List<GigModel>>? _cityGigsStream;
  String? _loadedUid;
  String? _loadedCity;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshIfNeeded();
  }

  @override
  void didUpdateWidget(covariant _Counters oldWidget) {
    super.didUpdateWidget(oldWidget);
    _refreshIfNeeded();
  }

  void _refreshIfNeeded() {
    if (_initialized &&
        _loadedUid == widget.uid &&
        _loadedCity == widget.city) {
      return;
    }

    _initialized = true;
    _loadedUid = widget.uid;
    _loadedCity = widget.city;

    final repository = context.read<GigRepository>();
    _myGigsStream = widget.uid == null
        ? null
        : repository.streamMyGigs(widget.uid!);

    final city = widget.city?.trim() ?? '';
    _cityGigsStream = city.isEmpty
        ? null
        : repository.streamActiveGigsByCity(city);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _CounterCard(
            label: 'My active gigs',
            stream: _myGigsStream,
            countOnlyActive: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _CounterCard(
            label: 'Active gigs in my city',
            stream: _cityGigsStream,
          ),
        ),
      ],
    );
  }
}

class _CounterCard extends StatelessWidget {
  const _CounterCard({
    required this.label,
    required this.stream,
    this.countOnlyActive = false,
  });

  final String label;
  final Stream<List<GigModel>>? stream;
  final bool countOnlyActive;

  Widget _buildValue(BuildContext context) {
    final currentStream = stream;
    if (currentStream == null) {
      return const Text('—');
    }

    return StreamBuilder<List<GigModel>>(
      stream: currentStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Text('—');
        }

        final gigs = snapshot.data ?? const <GigModel>[];
        final count = countOnlyActive
            ? gigs.where((gig) => gig.isActive).length
            : gigs.length;
        return Text('$count');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DefaultTextStyle.merge(
              style: theme.textTheme.headlineMedium,
              child: _buildValue(context),
            ),
            const SizedBox(height: 4),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
