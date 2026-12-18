import 'package:flutter/material.dart';

import '../models/flower.dart';

export 'petal_animation.dart';

String money(num value) {
  return '${value.toStringAsFixed(0)} ₸';
}

Future<void> guard(
    BuildContext context,
    Future<void> Function() run,
    ) async {
  try {
    await run();
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst(
              'Exception: ',
              '',
            ),
          ),
        ),
      );
    }
  }
}

class FlowerPhoto extends StatelessWidget {
  final Flower flower;

  const FlowerPhoto(
      this.flower, {
        super.key,
      });

  Widget placeholder() {
    return Container(
      width: double.infinity,
      height: double.infinity,

      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF8E5ED),
            Color(0xFFE4EED9),
          ],
        ),
      ),

      child: const Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: EdgeInsets.all(4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_florist_outlined,
                  color: Color(0xFF79966B),
                  size: 45,
                ),

                SizedBox(height: 8),

                Text(
                  'Photo unavailable',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF567649),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget localPhoto() {
    return Image.asset(
      'assets/images/flowers/${flower.id}.jpg',

      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,

      errorBuilder: (_, __, ___) {
        return placeholder();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (flower.image.trim().isEmpty) {
      return localPhoto();
    }

    return Image.network(
      flower.image,

      width: double.infinity,
      height: double.infinity,

      fit: BoxFit.cover,

      webHtmlElementStrategy:
      WebHtmlElementStrategy.prefer,

      errorBuilder: (
          context,
          error,
          stackTrace,
          ) {
        debugPrint(
          'IMAGE ERROR: ${flower.name}',
        );

        debugPrint(
          error.toString(),
        );

        return localPhoto();
      },
    );
  }
}

class FloraArt extends StatelessWidget {
  const FloraArt({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),

      child: Image.asset(
        'assets/images/flora.png',

        width: double.infinity,
        height: double.infinity,

        fit: BoxFit.contain,

        filterQuality: FilterQuality.high,

        errorBuilder: (
            context,
            error,
            stackTrace,
            ) {
          return Image.asset(
            'assets/images/garden.png',

            fit: BoxFit.contain,

            errorBuilder: (_, __, ___) {
              return const Center(
                child: Icon(
                  Icons.local_florist,
                  color: Color(0xFF79966B),
                  size: 90,
                ),
              );
            },
          );
        },
      ),
    );
  }
}