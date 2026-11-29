/// Parses user-entered tags.
///
/// Tags are separated by spaces. Commas are also accepted defensively because
/// the stored Firestore field keeps them comma-separated.
List<String> parseTags(String input) {
  final seen = <String>{};
  final tags = <String>[];

  for (final token in input.split(RegExp(r'[\s,]+'))) {
    final tag = token.trim().toLowerCase();
    if (tag.isEmpty || !seen.add(tag)) {
      continue;
    }
    tags.add(tag);
  }

  return tags;
}

/// Normalizes tags into the comma-separated format stored in Firestore.
String joinTags(Iterable<String> tags) => parseTags(tags.join(' ')).join(',');
