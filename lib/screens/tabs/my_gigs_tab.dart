// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/gig_model.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/gig_repository.dart';
import '../../widgets/my_gig_card.dart';
import '../publish_gig_screen.dart';

class MyGigsTab extends StatefulWidget {
  const MyGigsTab({super.key});

  @override
  State<MyGigsTab> createState() => _MyGigsTabState();
}

class _MyGigsTabState extends State<MyGigsTab> {
  Stream<List<GigModel>>? _stream;

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid != null) {
      _stream = context.read<GigRepository>().streamMyGigs(uid);
    }
  }

  Future<void> _openPublish() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const PublishGigScreen()),
    );
  }

  Future<void> _edit(GigModel gig) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => PublishGigScreen(gig: gig)),
    );
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );

    return confirmed ?? false;
  }

  Future<void> _handleAction(MyGigAction action, GigModel gig) async {
    switch (action) {
      case MyGigAction.edit:
        await _edit(gig);
      case MyGigAction.close:
        final confirmed = await _confirm(
          title: 'Close gig?',
          message:
              '“${gig.title}” will be hidden from search until you reopen it.',
          confirmLabel: 'Close',
        );
        if (confirmed) {
          await _run(
            () => context.read<GigRepository>().closeGig(gig.id),
            'Gig closed.',
          );
        }
      case MyGigAction.reopen:
        final confirmed = await _confirm(
          title: 'Reopen gig?',
          message: '“${gig.title}” will be visible in search again.',
          confirmLabel: 'Reopen',
        );
        if (confirmed) {
          await _run(
            () => context.read<GigRepository>().reopenGig(gig.id),
            'Gig reopened.',
          );
        }
      case MyGigAction.delete:
        final confirmed = await _confirm(
          title: 'Delete gig?',
          message: '“${gig.title}” will be permanently deleted.',
          confirmLabel: 'Delete',
        );
        if (confirmed) {
          await _run(
            () => context.read<GigRepository>().deleteGig(gig.id),
            'Gig deleted.',
          );
        }
    }
  }

  Future<void> _run(
    Future<void> Function() action,
    String successMessage,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('Action failed: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Gigs')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Publish gig',
        onPressed: _openPublish,
        child: const Icon(Icons.add),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final stream = _stream;
    if (stream == null) {
      return const Center(child: Text('Sign in to see your gigs.'));
    }

    return StreamBuilder<List<GigModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Could not load your gigs.'));
        }

        final gigs = snapshot.data ?? const <GigModel>[];
        if (gigs.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'You have not published any gigs yet. '
                'Use the button below to create your first one.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: gigs.length,
          itemBuilder: (context, index) {
            final gig = gigs[index];
            return MyGigCard(
              gig: gig,
              onAction: (action) => _handleAction(action, gig),
            );
          },
        );
      },
    );
  }
}
