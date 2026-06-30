class SearchTextMatch {
  const SearchTextMatch({
    required this.matches,
    required this.indices,
  });

  final bool matches;
  final Set<int> indices;
}

SearchTextMatch matchSearchText(String text, String query) {
  final normalizedText = text.toLowerCase();
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedText.isEmpty || normalizedQuery.isEmpty) {
    return const SearchTextMatch(matches: false, indices: {});
  }

  final directStart = normalizedText.indexOf(normalizedQuery);
  if (directStart >= 0) {
    return SearchTextMatch(
      matches: true,
      indices: {
        for (var index = directStart;
            index < directStart + normalizedQuery.length;
            index++)
          index,
      },
    );
  }

  final indices = <int>{};
  var queryIndex = 0;
  for (var textIndex = 0;
      textIndex < normalizedText.length && queryIndex < normalizedQuery.length;
      textIndex++) {
    final queryChar = normalizedQuery[queryIndex];
    if (queryChar.trim().isEmpty) {
      queryIndex += 1;
      textIndex -= 1;
      continue;
    }
    if (normalizedText[textIndex] != queryChar) continue;
    indices.add(textIndex);
    queryIndex += 1;
  }

  while (queryIndex < normalizedQuery.length &&
      normalizedQuery[queryIndex].trim().isEmpty) {
    queryIndex += 1;
  }

  return SearchTextMatch(
    matches: queryIndex == normalizedQuery.length,
    indices: indices,
  );
}
