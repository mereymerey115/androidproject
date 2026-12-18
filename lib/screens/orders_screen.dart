import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bouquet.dart';
import '../providers/flora_store.dart';
import '../widgets/common.dart';
import '../widgets/bouquet_preview.dart';
import '../widgets/delivery_tracker.dart';
import '../theme/app_theme.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  static const green = Color(0xFF79966B);
  static const pink = Color(0xFFDE9BB6);

  Widget info(
      IconData icon,
      String title,
      String value,
      ) {
    return ListTile(
      dense: true,
      leading: Icon(
        icon,
        color: green,
      ),
      title: Text(title),
      subtitle: Text(
        value.isEmpty
            ? 'Not specified'
            : value,
      ),
    );
  }

  Widget emptyPage(FloraStore store) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 180,
              width: 180,
              child: Petals(
                child: FloraArt(),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              store.user == null
                  ? 'Sign in to see your orders'
                  : 'Your orders will bloom here',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontFamily: 'serif',
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Create something beautiful today. ♡',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                store.navigate(
                  store.user == null ? 4 : 1,
                );
              },
              child: Text(
                store.user == null
                    ? 'Sign in'
                    : 'Create a bouquet',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String shortId(String id) {
    if (id.length <= 6) return id;

    return id.substring(id.length - 6);
  }

  Widget orderCard(
      BuildContext context,
      FloraStore store,
      Bouquet order,
      ) {
    final colors = Theme.of(context).colorScheme;

    final courier =
        order.deliveryType == 'Courier';

    final count = order.flowers.values.fold<int>(
      0,
          (sum, number) => sum + number,
    );

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: pink.withValues(alpha: .45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #${shortId(order.id)}',
                    style: const TextStyle(
                      fontSize: 21,
                      fontFamily: 'serif',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: order.stageAt(DateTime.now()) ==
                        DeliveryStage.preparing ||
                        order.stageAt(DateTime.now()) ==
                            DeliveryStage.onTheWay
                        ? colors.primaryContainer
                        : colors.secondaryContainer,
                    borderRadius:
                    BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.statusAt(DateTime.now()),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 115,
                  child: BouquetPreview(
                    flowers: store.flowers,
                    selection: order.flowers,
                    paper: order.paper,
                    ribbon: order.ribbon,
                    card: order.card,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Magical bouquet',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('$count flower stems'),
                      const SizedBox(height: 5),
                      Text(
                        '${order.date.day}/'
                            '${order.date.month}/'
                            '${order.date.year}',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        money(order.total),
                        style: TextStyle(
                          fontSize: 25,
                          color: colors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius:
                BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Icon(
                    courier
                        ? Icons.local_shipping_outlined
                        : Icons.storefront_outlined,
                    color: green,
                    size: 34,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          courier
                              ? 'Courier delivery'
                              : 'Self pickup',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          order.deliveryDate.isEmpty
                              ? 'Schedule not specified'
                              : '${order.deliveryDate} · '
                              '${order.deliveryTime}',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            DeliveryTracker(
              key: ValueKey('track-${order.id}'),
              order: order,
            ),

            const Divider(height: 28),

            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.receipt_long_outlined,
                color: green,
              ),
              title: const Text(
                'View order details',
              ),
              children: [
                ...store.flowers.where((flower) {
                  return order.flowers.containsKey(
                    flower.id,
                  );
                }).map((flower) {
                  return ListTile(
                    dense: true,
                    leading: ClipRRect(
                      borderRadius:
                      BorderRadius.circular(9),
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: FlowerPhoto(flower),
                      ),
                    ),
                    title: Text(flower.name),
                    trailing: Text(
                      '× ${order.flowers[flower.id]}',
                    ),
                  );
                }),

                const Divider(),

                info(
                  Icons.palette_outlined,
                  'Wrapping and ribbon',
                  '${order.paper} paper · '
                      '${order.ribbon} ribbon',
                ),

                info(
                  Icons.mail_outline,
                  'Greeting card',
                  order.card == 'None'
                      ? 'Without a card'
                      : order.card,
                ),

                if (order.card != 'None' &&
                    order.message.isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(10),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6DFEA),
                      borderRadius:
                      BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          '❀  ♡  ❀',
                          style: TextStyle(
                            fontSize: 25,
                            color: Color(0xFFB77793),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          order.message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF755B69),
                            fontStyle: FontStyle.italic,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                const Divider(),

                info(
                  Icons.person_outline,
                  'Recipient',
                  order.recipient,
                ),

                info(
                  Icons.phone_outlined,
                  'Phone number',
                  order.phone,
                ),

                if (courier)
                  info(
                    Icons.location_on_outlined,
                    'Delivery address',
                    order.address,
                  ),

                info(
                  Icons.calendar_month,
                  'Scheduled date',
                  order.deliveryDate,
                ),

                info(
                  Icons.access_time,
                  'Scheduled time',
                  order.deliveryTime,
                ),

                if (order.comment.isNotEmpty)
                  info(
                    Icons.message_outlined,
                    'Additional note',
                    order.comment,
                  ),

                const Divider(),

                info(
                  Icons.local_florist_outlined,
                  'Bouquet price',
                  money(
                    order.total - order.deliveryFee,
                  ),
                ),

                info(
                  Icons.local_shipping_outlined,
                  'Delivery fee',
                  money(order.deliveryFee),
                ),

                info(
                  Icons.payments_outlined,
                  'Total',
                  money(order.total),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();
    final colors = Theme.of(context).colorScheme;

    if (store.orders.isEmpty) {
      return emptyPage(store);
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 850,
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(28),
                    gradient: fairyGradient,
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              'My magical orders',
                              style: TextStyle(
                                fontSize: 30,
                                fontFamily: 'serif',
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF567649),
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Little moments of happiness.',
                              style: TextStyle(
                                color: Color(0xFF755B69),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      SizedBox(
                        width: 100,
                        height: 130,
                        child: FloraArt(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  '${store.orders.length} orders',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),

                const SizedBox(height: 16),

                ...store.orders.map(
                      (order) => orderCard(
                    context,
                    store,
                    order,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}