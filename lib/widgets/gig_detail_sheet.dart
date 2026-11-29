// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/gig_model.dart';
import '../repositories/user_repository.dart';
import '../utils/whatsapp.dart';

class GigDetailSheet extends StatefulWidget {
  const GigDetailSheet({super.key, required this.gig});

  final GigModel gig;

  static Future<void> show(BuildContext context, GigModel gig) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => GigDetailSheet(gig: gig),
    );
  }

  @override
  State<GigDetailSheet> createState() => _GigDetailSheetState();
}

class _GigDetailSheetState extends State<GigDetailSheet> {
  late final Future<String?> _ownerPhoneFuture;

  @override
  void initState() {
    super.initState();
    _ownerPhoneFuture = context
        .read<UserRepository>()
        .getUser(widget.gig.ownerId)
        .then((user) => user?.phone);
  }

  Future<void> _contact(Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not open WhatsApp.')),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open WhatsApp.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gig = widget.gig;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(gig.title, style: theme.textTheme.titleLarge),
            if (gig.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final tag in gig.tags)
                    Chip(
                      label: Text(tag),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Text(gig.description, style: theme.textTheme.bodyMedium),
            if (gig.neighborhood != null) ...[
              const SizedBox(height: 12),
              _DetailLine(label: 'Neighborhood', value: gig.neighborhood!),
            ],
            if (gig.priceRange != null) ...[
              const SizedBox(height: 4),
              _DetailLine(label: 'Price range', value: gig.priceRange!),
            ],
            const SizedBox(height: 20),
            FutureBuilder<String?>(
              future: _ownerPhoneFuture,
              builder: (context, snapshot) {
                final loading =
                    snapshot.connectionState == ConnectionState.waiting;
                final uri = buildWhatsAppUri(snapshot.data);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      onPressed: loading || uri == null
                          ? null
                          : () => _contact(uri),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: Text(loading ? 'Loading contact...' : 'Contact'),
                    ),
                    if (!loading && uri == null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'This gig has no contact phone available.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text('$label: $value');
  }
}
