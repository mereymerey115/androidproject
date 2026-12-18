import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flower.dart';
import '../providers/flora_store.dart';
import '../widgets/common.dart';

class FlowerDetailScreen extends StatelessWidget {
  final Flower flower;
  final String tag;

  const FlowerDetailScreen({
    super.key,
    required this.flower,
    required this.tag,
  });

  Widget infoCard(
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Card(
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFF79966B),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();
    final colors = Theme.of(context).colorScheme;

    final quantity =
        store.selection[flower.id] ?? 0;

    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(28),

      child: AspectRatio(
        aspectRatio: 1,

        child: Hero(
          tag: tag,
          child: FlowerPhoto(flower),
        ),
      ),
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Chip(label: Text(flower.category)),

        const SizedBox(height: 8),

        Text(
          flower.name,

          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.bold,
            fontFamily: 'serif',
          ),
        ),

        Text(
          flower.scientific,
          style: const TextStyle(
            fontStyle: FontStyle.italic,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          flower.description,
          style: const TextStyle(
            fontSize: 17,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 20),

        infoCard(
          Icons.favorite_border,
          'Flower meaning',
          flower.meaning,
        ),

        infoCard(
          Icons.water_drop_outlined,
          'Care guide',
          flower.care,
        ),

        infoCard(
          Icons.calendar_today,
          'Typical vase life',
          'Around ${flower.days} days, depending on care',
        ),

        const SizedBox(height: 18),

        Text(
          '${money(flower.price)} / stem',

          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: colors.primary,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            IconButton(
              onPressed: quantity == 0
                  ? null
                  : () => store.change(flower, -1),

              icon: const Icon(
                Icons.remove_circle_outline,
              ),
            ),

            Text(
              '$quantity',
              style: const TextStyle(fontSize: 18),
            ),

            IconButton(
              onPressed: store.count >= 35
                  ? null
                  : () => store.change(flower, 1),

              icon: const Icon(
                Icons.add_circle_outline,
              ),
            ),

            const Spacer(),

            IconButton(
              onPressed: () {
                guard(
                  context,
                      () => store.toggle(flower),
                );
              },

              icon: Icon(
                store.favorites.contains(flower.id)
                    ? Icons.favorite
                    : Icons.favorite_border,

                color: const Color(0xFFCA7196),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        SizedBox(
          width: double.infinity,

          child: FilledButton.icon(
            onPressed:
            quantity == 0 && store.count >= 35
                ? null
                : () {
              if (quantity == 0) {
                store.change(flower, 1);
              }

              store.navigate(1);
              Navigator.pop(context);
            },

            icon: const Icon(Icons.local_florist),

            label: const Text('Add to Bouquet'),
          ),
        ),

        const SizedBox(height: 18),

        const Card(
          child: ListTile(
            leading: SizedBox(
              width: 55,
              height: 70,
              child: FloraArt(),
            ),

            title: Text('A little magic from Flora'),

            subtitle: Text(
              'Every flower tells a story. '
                  'Choose the ones that feel like you!',
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flower details'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1000,
            ),

            child: LayoutBuilder(
              builder: (_, constraints) {
                if (constraints.maxWidth > 700) {
                  return Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      Expanded(child: photo),

                      const SizedBox(width: 32),

                      Expanded(child: details),
                    ],
                  );
                }

                return Column(
                  children: [
                    photo,

                    const SizedBox(height: 20),

                    details,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}