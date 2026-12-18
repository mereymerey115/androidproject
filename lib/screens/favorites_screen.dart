import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/flora_store.dart';
import '../widgets/flower_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();

    final items = store.flowers.where((flower) {
      return store.favorites.contains(flower.id);
    }).toList();

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(
                Icons.favorite_border,
                size: 75,
                color: Color(0xFFDE9BB6),
              ),

              const SizedBox(height: 18),

              Text(
                store.user == null
                    ? 'Sign in to save your favourite flowers'
                    : 'Your garden of favourites is empty',

                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 22,
                  fontFamily: 'serif',
                ),
              ),

              const SizedBox(height: 16),

              FilledButton(
                onPressed: () {
                  store.navigate(
                    store.user == null ? 4 : 0,
                  );
                },

                child: Text(
                  store.user == null
                      ? 'Sign in'
                      : 'Explore flowers',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Padding(
          padding: EdgeInsets.all(18),

          child: Text(
            'My favourite blooms ♡',

            style: TextStyle(
              fontSize: 28,
              fontFamily: 'serif',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(18),

            gridDelegate:
            const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 290,
              mainAxisExtent: 275,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),

            itemCount: items.length,

            itemBuilder: (_, index) {
              return FlowerCard(
                items[index],
                prefix: 'saved',
              );
            },
          ),
        ),
      ],
    );
  }
}