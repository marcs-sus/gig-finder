// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/gig_model.dart';

enum MyGigAction { edit, close, reopen, delete }

class MyGigCard extends StatelessWidget {
  const MyGigCard({super.key, required this.gig, required this.onAction});

  final GigModel gig;
  final ValueChanged<MyGigAction> onAction;

  @override
  Widget build(BuildContext context) {
    final isActive = gig.isActive;
    final tags = gig.tags.join(' · ');

    return Card(
      child: ListTile(
        title: Text(gig.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (tags.isNotEmpty) Text(tags),
            const SizedBox(height: 4),
            Text(
              '${DateFormat.yMMMd().format(gig.createdAt)} · '
              '${isActive ? 'Active' : 'Closed'}',
            ),
            const SizedBox(height: 4),
            Text(gig.description, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
        trailing: PopupMenuButton<MyGigAction>(
          onSelected: onAction,
          itemBuilder: (context) => <PopupMenuEntry<MyGigAction>>[
            if (isActive)
              const PopupMenuItem<MyGigAction>(
                value: MyGigAction.edit,
                child: Text('Edit'),
              ),
            if (isActive)
              const PopupMenuItem<MyGigAction>(
                value: MyGigAction.close,
                child: Text('Close'),
              ),
            if (!isActive)
              const PopupMenuItem<MyGigAction>(
                value: MyGigAction.reopen,
                child: Text('Reopen'),
              ),
            const PopupMenuItem<MyGigAction>(
              value: MyGigAction.delete,
              child: Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }
}
