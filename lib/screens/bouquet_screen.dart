import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/flora_store.dart';
import '../widgets/common.dart';
import '../widgets/bouquet_preview.dart';

import 'greeting_card_screen.dart';
import 'checkout_screen.dart';
import '../theme/app_theme.dart';

class BouquetScreen extends StatelessWidget {
  const BouquetScreen({super.key});

  static const green = Color(0xFF79966B);
  static const pink = Color(0xFFDE9BB6);

  Widget heading(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 12,
        bottom: 14,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontFamily: 'serif',
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget palette(
      BuildContext context,
      Map<String, Color> items,
      String selected,
      ValueChanged<String> change,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: items.entries.map((item) {
        final active = selected == item.key;

        return InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => change(item.key),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(
                  milliseconds: 250,
                ),
                width: 53,
                height: 53,
                decoration: BoxDecoration(
                  color: item.value,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active
                        ? colors.primary
                        : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: active
                    ? const Icon(
                  Icons.check,
                  color: Color(0xFF45633C),
                )
                    : null,
              ),
              const SizedBox(height: 7),
              Text(item.key),
            ],
          ),
        );
      }).toList(),
    );
  }

  Future<void> checkout(
      BuildContext context,
      FloraStore store,
      ) async {
    if (store.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sign in to place your order.',
          ),
        ),
      );

      store.navigate(4);

      return;
    }

    if (store.count == 0 || store.busy) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CheckoutScreen(),
      ),
    );
  }

  Widget preview(
      BuildContext context,
      FloraStore store,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: colors.surfaceContainerLow,
            border: Border.all(
              color: colors.outlineVariant,
            ),
          ),
          child: Column(
            children: [
              const Text(
                'YOUR MAGICAL BOUQUET',
                style: TextStyle(
                  color: green,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 14),
              BouquetPreview(
                flowers: store.flowers,
                selection: store.selection,
                paper: store.paper,
                ribbon: store.ribbon,
                card: store.card,
              ),
              const SizedBox(height: 16),
              Text(
                '${store.count} flowers',
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                money(store.total),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Live bouquet preview',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        if (store.count > 0)
          OutlinedButton.icon(
            onPressed: store.busy
                ? null
                : () async {
              final clear = await showDialog<bool>(
                context: context,
                builder: (dialogContext) {
                  return AlertDialog(
                    title: const Text(
                      'Start a new bouquet?',
                    ),
                    content: const Text(
                      'Your current bouquet '
                          'will be cleared.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(
                            dialogContext,
                            false,
                          );
                        },
                        child: const Text(
                          'Cancel',
                        ),
                      ),
                      FilledButton(
                        onPressed: () {
                          Navigator.pop(
                            dialogContext,
                            true,
                          );
                        },
                        child: const Text(
                          'Reset',
                        ),
                      ),
                    ],
                  );
                },
              );

              if (clear == true &&
                  context.mounted) {
                store.resetBouquet();
              }
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Reset bouquet'),
          ),

        const SizedBox(height: 18),

        const Card(
          child: ListTile(
            leading: SizedBox(
              width: 65,
              height: 80,
              child: FloraArt(),
            ),
            title: Text("Flora's little tip"),
            subtitle: Text(
              'Mix different flowers and pastel colours '
                  'to create something magical. ♡',
            ),
          ),
        ),

        if (store.card != 'None' &&
            store.message.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8E4EC),
              borderRadius:
              BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text(
                  '❀  ♡  ❀',
                  style: TextStyle(
                    color: Color(0xFFB77793),
                    fontSize: 23,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  store.card,
                  style: const TextStyle(
                    color: Color(0xFF8E506F),
                    fontSize: 22,
                    fontFamily: 'serif',
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  store.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF755B69),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget flowerSelector(
      BuildContext context,
      FloraStore store,
      ) {
    return Column(
      children: store.flowers.map((flower) {
        final quantity =
            store.selection[flower.id] ?? 0;

        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius:
                  BorderRadius.circular(12),
                  child: SizedBox(
                    width: 55,
                    height: 62,
                    child: FlowerPhoto(flower),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        flower.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${money(flower.price)} / stem',
                        style: const TextStyle(
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  onPressed: quantity == 0 ||
                      store.busy
                      ? null
                      : () => store.change(
                    flower,
                    -1,
                  ),
                  icon: const Icon(
                    Icons.remove_circle_outline,
                  ),
                  visualDensity:
                  VisualDensity.compact,
                ),

                Text(
                  '$quantity',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                IconButton(
                  onPressed: store.count >= 35 ||
                      store.busy
                      ? null
                      : () => store.change(
                    flower,
                    1,
                  ),
                  icon: const Icon(
                    Icons.add_circle,
                    color: green,
                  ),
                  visualDensity:
                  VisualDensity.compact,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget customization(
      BuildContext context,
      FloraStore store,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        heading('1. Choose your flowers'),

        flowerSelector(context, store),

        const SizedBox(height: 14),

        const Divider(),

        heading('2. Wrapping paper'),

        palette(
          context,
          paperColors,
          store.paper,
              (value) {
            store.customize(
              newPaper: value,
            );
          },
        ),

        const SizedBox(height: 18),

        const Divider(),

        heading('3. Choose your ribbon'),

        palette(
          context,
          ribbonColors,
          store.ribbon,
              (value) {
            store.customize(
              newRibbon: value,
            );
          },
        ),

        const SizedBox(height: 18),

        const Divider(),

        heading('4. Add a greeting card'),

        Card(
          elevation: 0,
          child: ListTile(
            leading: const Icon(
              Icons.mail_outline,
              color: pink,
            ),
            title: Text(
              store.card == 'None'
                  ? 'Without a card'
                  : store.card,
            ),
            subtitle: Text(
              store.message.isEmpty ||
                  store.card == 'None'
                  ? 'Choose a card and write a message'
                  : store.message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(
              Icons.chevron_right,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                  const GreetingCardScreen(),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 18),

        const Divider(),

        heading('5. Delivery options'),

        const Card(
          elevation: 0,
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.local_shipping_outlined,
                  color: green,
                ),
                title: Text('Courier delivery'),
                subtitle: Text(
                  'Choose your address, date and time',
                ),
                trailing: Text('1 500 ₸'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.storefront_outlined,
                  color: green,
                ),
                title: Text('Self pickup'),
                subtitle: Text(
                  'Pick up your beautiful bouquet',
                ),
                trailing: Text('Free'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                priceRow(
                  'Flowers',
                  store.count == 0
                      ? 0
                      : store.total - 500,
                ),
                priceRow(
                  'Wrapping & ribbon',
                  store.count == 0 ? 0 : 500,
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Subtotal',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      money(store.total),
                      style: const TextStyle(
                        fontSize: 24,
                        color: green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Delivery fee is calculated at checkout.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),

        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: store.count == 0 ||
                store.busy
                ? null
                : () => checkout(
              context,
              store,
            ),
            icon: const Icon(
              Icons.shopping_bag_outlined,
            ),
            label: const Text(
              'Continue to Checkout',
            ),
          ),
        ),

        const SizedBox(height: 10),

        const Center(
          child: Text(
            'Demo order · No payment required',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget priceRow(String title, num value) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 7,
      ),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          Text(
            money(value),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget header(ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius:
            BorderRadius.circular(28),
            gradient: fairyGradient,
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bloom your own magic',
                      style: TextStyle(
                        fontSize: 32,
                        fontFamily: 'serif',
                        fontStyle: FontStyle.italic,
                        fontWeight:
                        FontWeight.bold,
                        color: Color(0xFF567649),
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'A bouquet as unique as you. ♡',
                      style: TextStyle(
                        color: Color(0xFF755B69),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              const SizedBox(
                width: 90,
                height: 130,
                child: FloraArt(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        Text(
          'Create your bouquet',
          style: TextStyle(
            fontSize: 25,
            color: colors.primary,
            fontWeight: FontWeight.bold,
            fontFamily: 'serif',
          ),
        ),

      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (_, constraints) {
        if (constraints.maxWidth >= 900) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1100,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        18, 18, 14, 18,
                      ),
                      child: preview(context, store),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        14, 18, 18, 24,
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          header(colors),
                          const SizedBox(height: 20),
                          customization(context, store),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1050,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  header(colors),
                  const SizedBox(height: 20),
                  preview(context, store),
                  const SizedBox(height: 24),
                  customization(context, store),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
