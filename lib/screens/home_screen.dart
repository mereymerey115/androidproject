import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/flora_store.dart';
import '../widgets/flower_card.dart';
import '../widgets/common.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget banner(
      BuildContext context,
      FloraStore store,
      ) {
    return Petals(
      child: Container(
        clipBehavior: Clip.antiAlias,

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),

          gradient: fairyGradient,
        ),

        padding: const EdgeInsets.all(24),

        child: LayoutBuilder(
          builder: (_, constraints) {
            final wide = constraints.maxWidth > 620;

            final copy = Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                const Text(
                  'WELCOME TO THE MAGIC GARDEN',

                  style: TextStyle(
                    color: leaf,
                    fontSize: 11,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 14),

                Text(
                  'Let your love\nbloom.',

                  style: TextStyle(
                    color: leaf,
                    fontFamily: 'serif',
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                    fontSize: wide ? 54 : 35,
                    height: 1.08,
                  ),
                ),

                const SizedBox(height: 14),

                const Text(
                  'A little magic in every flower. ♡',
                  style: TextStyle(
                    color: Color(0xFF755B69),
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 20),

                FilledButton.icon(
                  onPressed: () => store.navigate(1),

                  icon: const Icon(
                    Icons.local_florist,
                  ),

                  label: const Text(
                    'Create your bouquet',
                  ),
                ),
              ],
            );

            final art = SizedBox(
              height: wide ? 320 : 240,
              width: double.infinity,
              child: const FloraArt(),
            );

            if (wide) {
              return Row(
                children: [
                  Expanded(child: copy),
                  Expanded(child: art),
                ],
              );
            }

            return Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                art,
                const SizedBox(height: 12),
                copy,
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();
    final colors = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: store.refresh,

      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  banner(context, store),

                  const SizedBox(height: 24),

                  TextField(
                    onChanged: store.search,

                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText:
                      'Find your favourite bloom...',
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Discover the garden',

                    style: TextStyle(
                      fontSize: 28,
                      fontFamily: 'serif',
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Find a flower for every feeling.',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 16),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,

                    child: Row(
                      children: store.categories.map(
                            (category) {
                          return Padding(
                            padding:
                            const EdgeInsets.only(
                              right: 8,
                            ),

                            child: ChoiceChip(
                              label: Text(category),

                              selected:
                              store.category ==
                                  category,

                              onSelected: (_) {
                                store.filter(category);
                              },
                            ),
                          );
                        },
                      ).toList(),
                    ),
                  ),

                  if (store.loading)
                    const Padding(
                      padding: EdgeInsets.all(10),
                      child: LinearProgressIndicator(),
                    ),

                  if (store.error != null)
                    Card(
                      child: ListTile(
                        title: Text(store.error!),

                        trailing: TextButton(
                          onPressed: store.refresh,
                          child: const Text('Retry'),
                        ),
                      ),
                    ),

                  const SizedBox(height: 10),

                  Text(
                    '${store.visible.length} beautiful blooms',

                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (store.visible.isEmpty)
            const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Text('No matching flowers'),
                ),
              ),
            ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              14, 0, 14, 24,
            ),

            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                    (_, index) {
                  return FlowerCard(
                    store.visible[index],
                  );
                },
                childCount: store.visible.length,
              ),

              gridDelegate:
              const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 290,
                mainAxisExtent: 275,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),

              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Row(
                    children: [
                      const SizedBox(
                        width: 90,
                        height: 120,
                        child: FloraArt(),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [
                            Text(
                              "Flora's little tip",

                              style: TextStyle(
                                color: colors.primary,
                                fontSize: 21,
                                fontFamily: 'serif',
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Pink roses are a beautiful '
                                  'way to express admiration. '
                                  'Create a bouquet from your heart! ♡',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}