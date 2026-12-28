import '../bridge/bridge_game.dart';
import '../spades/spades_game.dart';
import 'saved_game.dart';

/// "Anna en Bram tegen Cas en Dewi", or all players of a Boeren Bridge game.
String gameTitle(SavedGame game) => switch (game) {
  SpadesGame() => '${teamName(game, 0)} tegen ${teamName(game, 1)}',
  _ => game.players.join(', '),
};

String gameSubtitle(SavedGame game) => switch (game) {
  SpadesGame() => 'Spades, ${rounds(game.hands.length)}',
  BridgeGame() => 'Boeren Bridge, ${rounds(game.rounds.length)}',
  _ => '',
};

String gameRoute(SavedGame game) => switch (game) {
  SpadesGame() => '/spades/${game.id}',
  _ => '/bridge/${game.id}',
};

String teamName(SpadesGame game, int team) =>
    game.teamPlayers(team).join(' en ');

/// "Anna", "Anna en Bram" or "Anna, Bram en Cas".
String listOf(List<String> names) => names.length < 2
    ? names.join()
    : '${names.sublist(0, names.length - 1).join(', ')} en ${names.last}';

/// "Anna wint" or "Anna en Bram winnen".
String winText(List<String> winners) =>
    '${listOf(winners)} ${winners.length == 1 ? 'wint' : 'winnen'}';

String rounds(int count) => countOf(count, 'ronde', 'rondes');

String countOf(int count, String one, String many) =>
    '$count ${count == 1 ? one : many}';

/// "+80", "-59" or "0".
String signed(int points) => points > 0 ? '+$points' : '$points';

const _months = [
  'jan', 'feb', 'mrt', 'apr', 'mei', 'jun', //
  'jul', 'aug', 'sep', 'okt', 'nov', 'dec',
];

/// "28 dec 2026, 13:05", in the time zone of the device.
String dateText(DateTime time) {
  final local = time.toLocal();
  String two(int number) => number.toString().padLeft(2, '0');
  return '${local.day} ${_months[local.month - 1]} ${local.year}, '
      '${two(local.hour)}:${two(local.minute)}';
}
