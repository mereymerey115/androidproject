class Flower {
  final String id;
  final String name;
  final String category;
  final String scientific;
  final String meaning;
  final String care;
  final String description;
  final String image;
  final String emoji;
  final double price;
  final int days;

  const Flower({
    required this.id,
    required this.name,
    required this.category,
    required this.scientific,
    required this.meaning,
    required this.care,
    required this.description,
    required this.image,
    required this.emoji,
    required this.price,
    required this.days,
  });

  factory Flower.fromJson(Map<String, dynamic> j) {
    return Flower(
      id: j['id'] as String,
      name: j['name'] as String,
      category: j['category'] as String,
      scientific: j['scientific'] as String,
      meaning: j['meaning'] as String,
      care: j['care'] as String,
      description: j['description'] as String,
      image: j['image'] as String? ?? '',
      emoji: j['emoji'] as String,
      price: (j['price'] as num).toDouble(),
      days: (j['days'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'scientific': scientific,
    'meaning': meaning,
    'care': care,
    'description': description,
    'image': image,
    'emoji': emoji,
    'price': price,
    'days': days,
  };

  Flower withImage(String url) {
    return Flower.fromJson({
      ...toJson(),
      'image': url,
    });
  }
}