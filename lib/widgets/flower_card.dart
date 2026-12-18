import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flower.dart';
import '../providers/flora_store.dart';
import '../screens/flower_detail_screen.dart';
import 'common.dart';

class FlowerCard extends StatelessWidget {
  final Flower flower;
  final String prefix;

  const FlowerCard(
      this.flower, {
        super.key,
        this.prefix = 'home',
      });

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();
    final colors = Theme.of(context).colorScheme;

    final liked = store.favorites.contains(
      flower.id,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),

      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FlowerDetailScreen(
                flower: flower,
                tag: '$prefix-${flower.id}',
              ),
            ),
          );
        },

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: '$prefix-${flower.id}',
                    child: FlowerPhoto(flower),
                  ),

                  Positioned(
                    top: 8,
                    right: 8,

                    child: IconButton.filledTonal(
                      onPressed: () {
                        guard(
                          context,
                              () => store.toggle(flower),
                        );
                      },

                      icon: AnimatedSwitcher(
                        duration: const Duration(
                          milliseconds: 250,
                        ),

                        transitionBuilder: (c, a) {
                          return ScaleTransition(
                            scale: a,
                            child: c,
                          );
                        },

                        child: Icon(
                          liked
                              ? Icons.favorite
                              : Icons.favorite_border,

                          key: ValueKey(liked),
                          color: const Color(0xFFCA7196),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                12, 10, 8, 8,
              ),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  Text(
                    flower.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),

                  Text(
                    flower.meaning,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          money(flower.price),

                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      IconButton(
                        tooltip: 'Add to bouquet',

                        onPressed: () {
                          if (store.count >= 35) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Maximum 35 flowers',
                                ),
                              ),
                            );
                            return;
                          }

                          store.change(flower, 1);

                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            SnackBar(
                              content: Text(
                                '${flower.name} added',
                              ),
                              duration: const Duration(
                                seconds: 1,
                              ),
                            ),
                          );
                        },

                        icon: const Icon(
                          Icons.add_circle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}