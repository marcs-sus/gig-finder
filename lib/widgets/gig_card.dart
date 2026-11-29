// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/gig_model.dart';

class GigCard extends StatelessWidget {
  const GigCard({super.key, required this.gig, required this.onTap});

  final GigModel gig;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tags = gig.tags.join(' · ');
    final meta = <String>[
      if (gig.neighborhood != null) gig.neighborhood!,
      if (gig.priceRange != null) gig.priceRange!,
    ].join(' · ');

    return Card(
      child: ListTile(
        title: Text(gig.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (tags.isNotEmpty) Text(tags),
            if (meta.isNotEmpty) Text(meta),
            const SizedBox(height: 4),
            Text(gig.description, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
