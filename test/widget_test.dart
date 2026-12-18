import 'package:flutter_test/flutter_test.dart';

import 'package:androidproject/models/bouquet.dart';

Bouquet order(DateTime placed, {String type = 'Courier'}) {
  return Bouquet(
    id: '1',
    paper: 'Pink',
    ribbon: 'Green',
    card: 'None',
    message: '',
    flowers: const {'rose': 3},
    total: 5000,
    date: placed,
    deliveryType: type,
    etaMinutes: 10,
  );
}

void main() {
  final placed = DateTime(2026, 12, 18, 12, 0);

  test('courier goes preparing → on the way → delivered', () {
    final o = order(placed);

    expect(o.stageAt(placed), DeliveryStage.preparing);
    expect(
      o.stageAt(placed.add(const Duration(minutes: 5))),
      DeliveryStage.onTheWay,
    );
    expect(
      o.stageAt(placed.add(const Duration(minutes: 10))),
      DeliveryStage.delivered,
    );
  });

  test('client confirmation creates a new received order', () {
    final o = order(placed);
    final received = o.markReceived(
      placed.add(const Duration(minutes: 12)),
    );

    expect(received.stageAt(DateTime.now()), DeliveryStage.received);
    expect(o.receivedAt, isNull);
  });

  test('json round trip keeps delivery fields', () {
    final o = order(placed).markReceived(placed);
    final copy = Bouquet.fromJson(o.toJson());

    expect(copy.etaMinutes, 10);
    expect(copy.receivedAt, placed);
  });
}