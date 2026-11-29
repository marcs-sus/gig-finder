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
    final location = <String>[
      if (gig.neighborhood != null) gig.neighborhood!,
      if (gig.city.trim().isNotEmpty) gig.city,
    ].join(' · ');

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(gig.title, style: theme.textTheme.headlineSmall),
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
                  Text(gig.description, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  if (location.isNotEmpty)
                    _InfoRow(icon: Icons.place_outlined, text: location),
                  if (gig.priceRange != null)
                    _InfoRow(
                      icon: Icons.payments_outlined,
                      text: gig.priceRange!,
                    ),
                  if (gig.ownerName != null)
                    _InfoRow(
                      icon: Icons.person_outline,
                      text: 'Published by ${gig.ownerName}',
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset),
            child: FutureBuilder<String?>(
              future: _ownerPhoneFuture,
              builder: (context, snapshot) {
                final loading =
                    snapshot.connectionState == ConnectionState.waiting;
                final uri = buildWhatsAppUri(
                  snapshot.data,
                  title: widget.gig.title,
                );

                return FilledButton.icon(
                  onPressed: loading || uri == null
                      ? null
                      : () => _contact(uri),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: Text(
                    loading
                        ? 'Loading contact...'
                        : uri == null
                        ? 'Contact unavailable'
                        : 'Contact',
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
