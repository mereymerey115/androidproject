import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bouquet.dart';
import '../providers/flora_store.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class DeliveryTracker extends StatefulWidget {
  final Bouquet order;

  const DeliveryTracker({
    super.key,
    required this.order,
  });

  @override
  State<DeliveryTracker> createState() => _DeliveryTrackerState();
}

class _DeliveryTrackerState extends State<DeliveryTracker>
    with SingleTickerProviderStateMixin {
  Timer? ticker;
  DateTime now = DateTime.now();

  late final AnimationController bounce;

  @override
  void initState() {
    super.initState();

    bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    ticker = Timer.periodic(
      const Duration(seconds: 1),
          (_) {
        if (!mounted) return;

        setState(() => now = DateTime.now());

        if (widget.order.stageAt(now) == DeliveryStage.received) {
          ticker?.cancel();
        }
      },
    );
  }

  @override
  void didUpdateWidget(covariant DeliveryTracker oldWidget) {
    super.didUpdateWidget(oldWidget);
    now = DateTime.now();
  }

  @override
  void dispose() {
    ticker?.cancel();
    bounce.dispose();
    super.dispose();
  }

  String twoDigits(int value) => value.toString().padLeft(2, '0');

  String clock(DateTime time) =>
      '${twoDigits(time.hour)}:${twoDigits(time.minute)}';

  String countdown(Duration left) {
    final minutes = left.inMinutes;
    final seconds = left.inSeconds % 60;

    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  Widget road(double progress, DeliveryStage stage) {
    final courier = widget.order.isCourier;

    return SizedBox(
      height: 64,
      child: LayoutBuilder(
        builder: (_, constraints) {
          const iconSize = 34.0;
          final width = constraints.maxWidth;
          final travel = (width - iconSize).clamp(0.0, double.infinity);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 10,
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: rose.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              Positioned(
                left: 0,
                bottom: 10,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 900),
                  width: width * progress,
                  height: 10,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [rose, leaf],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const Positioned(
                left: 0,
                top: 0,
                child: Icon(Icons.storefront, color: leaf, size: 22),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Icon(
                  courier ? Icons.home_rounded : Icons.local_florist,
                  color: rose,
                  size: 22,
                ),
              ),

              AnimatedPositioned(
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOut,
                left: travel * progress,
                bottom: 18,
                child: AnimatedBuilder(
                  animation: bounce,
                  builder: (_, child) {
                    final moving = stage == DeliveryStage.onTheWay ||
                        stage == DeliveryStage.preparing;

                    return Transform.translate(
                      offset: Offset(0, moving ? -3 * bounce.value : 0),
                      child: child,
                    );
                  },
                  child: Container(
                    width: iconSize,
                    height: iconSize,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: rose.withValues(alpha: .35),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(
                      courier
                          ? Icons.delivery_dining
                          : Icons.shopping_basket_outlined,
                      color: rose,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget steps(DeliveryStage stage, double progress) {
    final courier = widget.order.isCourier;

    final labels = courier
        ? const ['Preparing', 'On the way', 'Delivered', 'Received']
        : const ['Preparing', 'Packed', 'Ready', 'Picked up'];

    final reached = switch (stage) {
      DeliveryStage.preparing => 0,
      DeliveryStage.onTheWay => 1,
      DeliveryStage.delivered => 2,
      DeliveryStage.received => 3,
    };

    final level = !courier &&
        stage == DeliveryStage.preparing &&
        progress >= .5
        ? 1
        : reached;

    return Row(
      children: List.generate(labels.length, (index) {
        final done = index <= level;

        return Expanded(
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? leaf : Colors.transparent,
                  border: Border.all(
                    color: done ? leaf : rose.withValues(alpha: .4),
                    width: 2,
                  ),
                ),
                child: done
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 5),
              Text(
                labels[index],
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: plum,
                  fontWeight: done ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final stage = order.stageAt(now);
    final progress = order.progressAt(now);
    final courier = order.isCourier;

    late final IconData icon;
    late final String title;
    late final String subtitle;

    switch (stage) {
      case DeliveryStage.preparing:
        icon = Icons.local_florist;
        title = 'Florist is preparing your bouquet';
        subtitle = courier
            ? 'Courier arrives in ${countdown(order.remainingAt(now))}'
            : 'Ready in ${countdown(order.remainingAt(now))}';
      case DeliveryStage.onTheWay:
        icon = Icons.delivery_dining;
        title = 'Courier is on the way';
        subtitle =
        'Arrives in ${countdown(order.remainingAt(now))} '
            '· ~${clock(order.arrivesAt)}';
      case DeliveryStage.delivered:
        icon = courier ? Icons.where_to_vote : Icons.storefront;
        title = courier
            ? 'Delivered! Your bouquet has arrived ✨'
            : 'Your bouquet is ready for pickup ✨';
        subtitle = courier
            ? 'Courier arrived at ${clock(order.arrivesAt)}. '
            'Please confirm you received it.'
            : 'Waiting in the shop since ${clock(order.arrivesAt)}.';
      case DeliveryStage.received:
        icon = Icons.favorite;
        title = courier ? 'Received by client ♡' : 'Picked up ♡';
        subtitle =
        'Confirmed at ${clock(order.receivedAt ?? order.arrivesAt)}. '
            'Thank you for choosing Flora!';
    }

    final finished = stage == DeliveryStage.received;
    final arrived = stage == DeliveryStage.delivered;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: arrived || finished
              ? [
            leaf.withValues(alpha: .18),
            mint.withValues(alpha: .35),
          ]
              : [
            blush.withValues(alpha: .9),
            mint.withValues(alpha: .5),
          ],
        ),
        border: Border.all(
          color: (arrived ? leaf : rose).withValues(alpha: .35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .85),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: arrived || finished ? leaf : rose,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: plum,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: plum.withValues(alpha: .75),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          road(progress, stage),

          const SizedBox(height: 10),

          steps(stage, progress),

          if (arrived) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: leaf,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  final store = context.read<FloraStore>();

                  guard(context, () async {
                    await store.confirmReceived(order);

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order marked as received ♡'),
                        ),
                      );
                    }
                  });
                },
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  courier ? 'I received my bouquet' : 'I picked it up',
                ),
              ),
            ),
          ],

          if (!finished && !arrived) ...[
            const SizedBox(height: 8),
            Text(
              courier
                  ? 'Courier delivery takes about '
                  '${order.etaMinutes} min'
                  : 'Pickup is ready in about ${order.etaMinutes} min',
              style: TextStyle(
                fontSize: 11,
                color: plum.withValues(alpha: .6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}