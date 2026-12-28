import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'colors.dart';
import 'screens/bridge_screen.dart';
import 'screens/games_screen.dart';
import 'screens/home_screen.dart';
import 'screens/spades_screen.dart';
import 'widget/message_page.dart';

void main() => runApp(const ProviderScope(child: App()));

const _theme = CupertinoThemeData(
  brightness: Brightness.dark,
  primaryColor: AppColors.accent,
  scaffoldBackgroundColor: AppColors.background,
  barBackgroundColor: AppColors.background,
  textTheme: CupertinoTextThemeData(
    textStyle: TextStyle(color: AppColors.textPrimary, fontSize: 15),
    navTitleTextStyle: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 17,
      fontWeight: FontWeight.w600,
    ),
  ),
);

GoRouter createRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
    GoRoute(path: '/games', builder: (_, _) => const GamesScreen()),
    GoRoute(
      path: '/spades/:id',
      builder: (_, state) => SpadesScreen(gameId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/bridge/:id',
      builder: (_, state) => BridgeScreen(gameId: state.pathParameters['id']!),
    ),
  ],
  errorBuilder: (context, _) => MessagePage(
    title: 'Scorebord',
    message: 'Deze pagina bestaat niet.',
    buttonLabel: 'Naar het begin',
    onPressed: () => context.go('/'),
  ),
);

class App extends StatefulWidget {
  /// Where the app opens, for tests. The browser's address wins otherwise.
  final String initialLocation;

  const App({super.key, this.initialLocation = '/'});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final _router = createRouter(initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CupertinoApp.router(
    title: 'Scorebord',
    // The app is Dutch only. This also tells the browser which language the
    // page is in, so it does not offer to translate it.
    locale: const Locale('nl'),
    supportedLocales: const [Locale('nl')],
    localizationsDelegates: GlobalCupertinoLocalizations.delegates,
    theme: _theme,
    routerConfig: _router,
    debugShowCheckedModeBanner: false,
  );
}
