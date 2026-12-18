import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/flora_store.dart';
import '../theme/app_theme.dart';

import 'home_screen.dart';
import 'bouquet_screen.dart';
import 'favorites_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  static const labels = [
    'Home',
    'Bouquet',
    'Favorites',
    'Orders',
    'Profile',
  ];

  static const icons = [
    Icons.home_outlined,
    Icons.local_florist_outlined,
    Icons.favorite_border,
    Icons.shopping_bag_outlined,
    Icons.person_outline,
  ];

  static const pages = [
    HomeScreen(),
    BouquetScreen(),
    FavoritesScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();
    final wide =
        MediaQuery.sizeOf(context).width >= 850;

    Widget icon(int index) {
      if (index == 3) {
        final active = store.activeOrders;

        return Badge(
          isLabelVisible: active > 0,
          backgroundColor: leaf,
          label: Text('$active'),
          child: Icon(icons[index]),
        );
      }

      if (index == 1) {
        return Badge(
          isLabelVisible: store.count > 0,
          label: Text('${store.count}'),
          child: Icon(icons[index]),
        );
      }

      return Icon(icons[index]);
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: pageGradient(store.dark),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,

        appBar: AppBar(
          toolbarHeight: wide ? 76 : 62,
          backgroundColor: Colors.transparent,

          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: store.dark
                    ? [
                  const Color(0xFF4A2141),
                  const Color(0xFF2C3A24),
                ]
                    : [
                  const Color(0xFFFCD3E6),
                  const Color(0xFFEFE2FA),
                  const Color(0xFFDDF1CF),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(26),
              ),
              boxShadow: [
                BoxShadow(
                  color: rose.withValues(alpha: .15),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),

          title: Row(
            mainAxisSize: MainAxisSize.min,

            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .8),
                  boxShadow: [
                    BoxShadow(
                      color: rose.withValues(alpha: .35),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_florist,
                  color: rose,
                  size: 24,
                ),
              ),

              const SizedBox(width: 10),

              ShaderMask(
                shaderCallback: (bounds) {
                  return const LinearGradient(
                    colors: [rose, Color(0xFFB45FC9), leaf],
                  ).createShader(bounds);
                },
                child: const Text(
                  'Flora',
                  style: TextStyle(
                    fontSize: 32,
                    fontFamily: 'serif',
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(width: 4),

              Text(
                '✦',
                style: TextStyle(
                  fontSize: 16,
                  color: yellow.withValues(alpha: .95),
                ),
              ),
            ],
          ),

          actions: [
            if (wide)
              ...List.generate(labels.length, (index) {
                final selected = store.tab == index;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                  ),

                  child: TextButton.icon(
                    onPressed: () {
                      store.navigate(index);
                    },

                    icon: icon(index),

                    label: Text(
                      index == 4 && store.user == null
                          ? 'Sign in'
                          : labels[index],

                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }),

            IconButton(
              tooltip: 'Toggle theme',

              onPressed: () {
                store.theme(!store.dark);
              },

              icon: Icon(
                store.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
            ),

            const SizedBox(width: 8),
          ],
        ),

        body: SafeArea(
          child: IndexedStack(
            index: store.tab,

            children: List.generate(
              pages.length,
                  (index) {
                return HeroMode(
                  enabled: index == store.tab,

                  child: TickerMode(
                    enabled: index == store.tab,
                    child: pages[index],
                  ),
                );
              },
            ),
          ),
        ),

        bottomNavigationBar: wide
            ? null
            : NavigationBar(
          height: 70,
          selectedIndex: store.tab,

          onDestinationSelected: store.navigate,

          destinations: List.generate(
            labels.length,
                (index) {
              return NavigationDestination(
                icon: icon(index),
                label: labels[index],
              );
            },
          ),
        ),
      ),
    );
  }
}