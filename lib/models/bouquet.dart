class Bouquet {
  final String id;
  final String paper;
  final String ribbon;
  final String card;
  final String message;
  final Map<String, int> flowers;
  final double total;
  final DateTime date;

  final String deliveryType;
  final String recipient;
  final String address;
  final String phone;
  final String comment;
  final String deliveryDate;
  final String deliveryTime;
  final double deliveryFee;
  final String status;

  final int etaMinutes;

  final DateTime? receivedAt;

  Bouquet({
    required this.id,
    required this.paper,
    required this.ribbon,
    required this.card,
    required this.message,
    required Map<String, int> flowers,
    required this.total,
    required this.date,

    this.deliveryType = 'Pickup',
    this.recipient = '',
    this.address = '',
    this.phone = '',
    this.comment = '',
    this.deliveryDate = '',
    this.deliveryTime = '',
    this.deliveryFee = 0.0,
    this.status = 'Order placed',
    this.etaMinutes = 0,
    this.receivedAt,
  }) : flowers = Map.unmodifiable(flowers);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'paper': paper,
      'ribbon': ribbon,
      'card': card,
      'message': message,
      'flowers': flowers,
      'total': total,
      'date': date.toIso8601String(),
      'deliveryType': deliveryType,
      'recipient': recipient,
      'address': address,
      'phone': phone,
      'comment': comment,
      'deliveryDate': deliveryDate,
      'deliveryTime': deliveryTime,
      'deliveryFee': deliveryFee,
      'status': status,
      'etaMinutes': etaMinutes,
      'receivedAt': receivedAt?.toIso8601String(),
    };
  }

  factory Bouquet.fromJson(Map<String, dynamic> j) {
    return Bouquet(
      id: j['id'] as String,
      paper: j['paper'] as String,
      ribbon: j['ribbon'] as String,
      card: j['card'] as String,
      message: j['message'] as String,

      flowers: Map<String, int>.from(
        j['flowers'] as Map,
      ),

      total: (j['total'] as num).toDouble(),

      date: DateTime.parse(
        j['date'] as String,
      ),

      deliveryType:
      j['deliveryType'] as String? ?? 'Pickup',

      recipient:
      j['recipient'] as String? ?? '',

      address:
      j['address'] as String? ?? '',

      phone:
      j['phone'] as String? ?? '',

      comment:
      j['comment'] as String? ?? '',

      deliveryDate:
      j['deliveryDate'] as String? ?? '',

      deliveryTime:
      j['deliveryTime'] as String? ?? '',

      deliveryFee:
      (j['deliveryFee'] as num?)?.toDouble() ?? 0.0,

      status:
      j['status'] as String? ?? 'Order placed',

      etaMinutes:
      (j['etaMinutes'] as num?)?.toInt() ?? 0,

      receivedAt: j['receivedAt'] == null
          ? null
          : DateTime.parse(j['receivedAt'] as String),
    );
  }

  bool get isCourier => deliveryType == 'Courier';

  DateTime get arrivesAt => date.add(
    Duration(minutes: etaMinutes),
  );

  double progressAt(DateTime now) {
    if (etaMinutes <= 0) return 1;

    final total = etaMinutes * 60 * 1000;
    final passed = now.difference(date).inMilliseconds;

    return (passed / total).clamp(0.0, 1.0).toDouble();
  }

  Duration remainingAt(DateTime now) {
    final left = arrivesAt.difference(now);

    return left.isNegative ? Duration.zero : left;
  }

  DeliveryStage stageAt(DateTime now) {
    if (receivedAt != null) return DeliveryStage.received;

    final progress = progressAt(now);

    if (progress >= 1) return DeliveryStage.delivered;
    if (progress >= .2) {
      return isCourier
          ? DeliveryStage.onTheWay
          : DeliveryStage.preparing;
    }

    return DeliveryStage.preparing;
  }

  String statusAt(DateTime now) {
    switch (stageAt(now)) {
      case DeliveryStage.preparing:
        return 'Preparing bouquet';
      case DeliveryStage.onTheWay:
        return 'Courier on the way';
      case DeliveryStage.delivered:
        return isCourier ? 'Delivered' : 'Ready for pickup';
      case DeliveryStage.received:
        return isCourier ? 'Received ♡' : 'Picked up ♡';
    }
  }

  Bouquet markReceived(DateTime when) {
    return Bouquet.fromJson({
      ...toJson(),
      'status': isCourier ? 'Received' : 'Picked up',
      'receivedAt': when.toIso8601String(),
    });
  }
}

enum DeliveryStage {
  preparing,
  onTheWay,
  delivered,
  received,
}