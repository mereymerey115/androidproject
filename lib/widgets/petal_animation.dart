import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class Petals extends StatefulWidget {
  final Widget child;

  const Petals({
    super.key,
    required this.child,
  });

  @override
  State<Petals> createState() => _PetalsState();
}

class _PetalsState extends State<Petals>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,

        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: controller,
              builder: (_, __) {
                return LayoutBuilder(
                  builder: (_, constraints) {
                    return Stack(
                      children: List.generate(14, (i) {
                        const symbols = ['❀', '✦', '🦋', '✿', '✧', '🌸'];
                        const tints = [rose, leaf, yellow, pink, lilac];

                        final width = constraints.maxWidth <= 0
                            ? 1.0
                            : constraints.maxWidth;
                        final height = constraints.maxHeight <= 0
                            ? 1.0
                            : constraints.maxHeight;

                        final sway = math.sin(
                          (controller.value * 2 + i * .37) * math.pi * 2,
                        );

                        return Positioned(
                          left: (
                              i * 83.0 +
                                  sway * 14 +
                                  controller.value * 30
                          ) % width,

                          top: (
                              (controller.value + i * .11) % 1
                          ) * height,

                          child: Transform.rotate(
                            angle: controller.value * 6 + i,
                            child: Text(
                              symbols[i % symbols.length],
                              style: TextStyle(
                                fontSize: i % 4 == 0 ? 20 : 13,
                                color: tints[i % tints.length]
                                    .withValues(alpha: .55),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}