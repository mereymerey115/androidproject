import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/flower.dart';

class ApiService {
  static const List<Flower> catalog = [
    Flower(
      id: 'rose',
      name: 'Sweet Rose',
      category: 'Roses',
      scientific: 'Rosa chinensis',
      meaning: 'Love & admiration',
      care: 'Change water daily and trim stems diagonally.',
      description:
      'A romantic rose with delicate layered petals. '
          'Perfect for expressing love and admiration.',
      image: '',
      emoji: '🌹',
      price: 1200,
      days: 7,
    ),
    Flower(
      id: 'tulip',
      name: 'Sunshine Tulip',
      category: 'Tulips',
      scientific: 'Tulipa gesneriana',
      meaning: 'Joy & warmth',
      care: 'Keep cool in a vase with fresh water.',
      description:
      'An elegant spring flower with a graceful shape.',
      image: '',
      emoji: '🌷',
      price: 800,
      days: 5,
    ),
    Flower(
      id: 'peony',
      name: 'Fairy Peony',
      category: 'Peonies',
      scientific: 'Paeonia lactiflora',
      meaning: 'Beauty & happiness',
      care: 'Remove submerged leaves and refresh water.',
      description:
      'Soft, abundant petals for a dreamy bouquet.',
      image: '',
      emoji: '🌸',
      price: 1800,
      days: 7,
    ),
    Flower(
      id: 'daisy',
      name: 'Little Daisy',
      category: 'Daisies',
      scientific: 'Bellis perennis',
      meaning: 'Innocence & joy',
      care: 'Use clean water and avoid direct heat.',
      description:
      'A cheerful white flower with a sunny center.',
      image: '',
      emoji: '🌼',
      price: 500,
      days: 7,
    ),
    Flower(
      id: 'lavender',
      name: 'Dreamy Lavender',
      category: 'Lavender',
      scientific: 'Lavandula angustifolia',
      meaning: 'Calm & devotion',
      care: 'Keep stems cool. Can also be dried.',
      description:
      'Fragrant purple flowers for a gentle accent.',
      image: '',
      emoji: '🪻',
      price: 900,
      days: 7,
    ),
    Flower(
      id: 'lily',
      name: 'Moonlight Lily',
      category: 'Lilies',
      scientific: 'Lilium',
      meaning: 'Grace & renewal',
      care: 'Remove pollen carefully. Keep away from cats.',
      description:
      'Elegant star-shaped blooms with soft petals.',
      image: '',
      emoji: '💮',
      price: 1500,
      days: 8,
    ),
    Flower(
      id: 'sunflower',
      name: 'Golden Sunflower',
      category: 'Sunflowers',
      scientific: 'Helianthus annuus',
      meaning: 'Warmth & loyalty',
      care: 'Use a tall vase and fresh water.',
      description:
      'Bright golden petals bring sunshine to any bouquet.',
      image: '',
      emoji: '🌻',
      price: 1100,
      days: 7,
    ),
    Flower(
      id: 'orchid',
      name: 'Magic Orchid',
      category: 'Orchids',
      scientific: 'Phalaenopsis',
      meaning: 'Elegance & affection',
      care: 'Keep away from cold drafts and direct sunlight.',
      description:
      'A delicate exotic bloom with a graceful shape.',
      image: '',
      emoji: '🪷',
      price: 2200,
      days: 10,
    ),
  ];

  Future<String?> findPhoto(String query) async {
    final uri = Uri.https(
      'api.inaturalist.org',
      '/v1/taxa/autocomplete',
      {
        'q': query,
        'per_page': '5',
      },
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception(
        'HTTP ${response.statusCode}',
      );
    }

    final data =
    jsonDecode(response.body) as Map<String, dynamic>;

    final rows =
        data['results'] as List<dynamic>? ?? [];

    final exact = rows.where((row) {
      return row is Map &&
          row['name']?.toString().toLowerCase() ==
              query.toLowerCase();
    });

    final matches = [...exact, ...rows];

    for (final row in matches) {
      if (row is! Map) continue;

      final photo = row['default_photo'];

      if (photo is! Map) continue;

      final value = photo['medium_url'] ??
          photo['url'];

      if (value is! String ||
          value.trim().isEmpty) {
        continue;
      }

      final url = value.replaceFirst(
        'http://',
        'https://',
      );

      debugPrint(
        'Photo attribution: ${photo['attribution']}',
      );

      return url;
    }

    return null;
  }

  Future<Flower> fetchFlower(Flower flower) async {
    final queries = flower.id == 'rose'
        ? [
      'Rosa chinensis',
      'Rosa gallica',
      'Rosa',
    ]
        : [flower.scientific];

    for (final query in queries) {
      try {
        final image = await findPhoto(query);

        if (image != null) {
          debugPrint('${flower.name}: $image');

          return flower.withImage(image);
        }
      } catch (e) {
        debugPrint(
          'API ERROR ${flower.name}: $e',
        );
      }
    }

    return flower;
  }

  Future<List<Flower>> fetch() async {
    final result = await Future.wait(
      catalog.map(fetchFlower),
    );

    final loaded = result.where(
          (flower) => flower.image.isNotEmpty,
    ).length;

    debugPrint(
      'Loaded $loaded/${catalog.length} flower photos',
    );

    if (loaded == 0) {
      throw Exception(
        'Could not load flower photos.',
      );
    }

    return result;
  }
}