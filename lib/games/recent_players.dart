/// The names in [games] without doubles, in the order they first appear.
/// "anna" and "Anna" are the same person; the first spelling is kept.
List<String> recentPlayers(Iterable<List<String>> games, {int max = 12}) {
  final seen = <String>{};
  return [
    for (final players in games)
      for (final name in players)
        if (name.trim().isNotEmpty && seen.add(name.trim().toLowerCase()))
          name.trim(),
  ].take(max).toList();
}
