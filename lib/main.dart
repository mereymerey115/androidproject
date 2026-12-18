import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_links/app_links.dart';

import 'providers/flora_store.dart';
import 'services/auth_service.dart';
import 'screens/main_screen.dart';
import 'screens/flower_detail_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs =
  await SharedPreferences.getInstance();

  final auth = AuthService(prefs);

  FloraUser? user;

  try {
    user = await auth.restore();
  } catch (_) {}

  runApp(
    ChangeNotifierProvider(
      create: (_) {
        return FloraStore(
          prefs,
          auth,
          user,
        )..refresh();
      },

      child: const FloraApp(),
    ),
  );
}

class FloraApp extends StatefulWidget {
  const FloraApp({super.key});

  @override
  State<FloraApp> createState() => _FloraAppState();
}

class _FloraAppState extends State<FloraApp> {
  final nav = GlobalKey<NavigatorState>();

  StreamSubscription<Uri>? subscription;

  @override
  void initState() {
    super.initState();

    initLinks();
  }

  Future<void> initLinks() async {
    try {
      final links = AppLinks();

      subscription = links.uriLinkStream.listen(
        openLink,
        onError: (_) {},
      );

      final initialLink =
      await links.getInitialLink();

      if (initialLink != null && mounted) {
        openLink(initialLink);
      }
    } catch (_) {}
  }

  void openLink(Uri uri) {
    WidgetsBinding.instance.addPostFrameCallback(
          (_) {
        if (!mounted) return;

        final store =
        context.read<FloraStore>();

        if (uri.scheme != 'flora') return;

        if (uri.host == 'bouquet') {
          nav.currentState?.popUntil(
                (route) => route.isFirst,
          );

          store.navigate(1);
        } else if (uri.host == 'flower' &&
            uri.pathSegments.isNotEmpty) {
          for (final flower in store.flowers) {
            if (flower.id ==
                uri.pathSegments.first) {
              nav.currentState?.push(
                MaterialPageRoute(
                  builder: (_) {
                    return FlowerDetailScreen(
                      flower: flower,
                      tag: 'deep-${flower.id}',
                    );
                  },
                ),
              );

              break;
            }
          }
        }
      },
    );
  }

  @override
  void dispose() {
    subscription?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();

    return MaterialApp(
      navigatorKey: nav,

      title: 'Flora',

      debugShowCheckedModeBanner: false,

      theme: floraTheme(false),

      darkTheme: floraTheme(true),

      themeMode: store.dark
          ? ThemeMode.dark
          : ThemeMode.light,

      builder: (context, child) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: pageGradient(store.dark),
          ),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1200,
              ),

              child: SizedBox.expand(
                child: child,
              ),
            ),
          ),
        );
      },

      home: const MainScreen(),
    );
  }
}