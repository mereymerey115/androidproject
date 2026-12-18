import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/flower.dart';
import '../models/bouquet.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class FloraStore extends ChangeNotifier {
  final SharedPreferences prefs;
  final AuthService auth;

  final api = ApiService();

  FloraUser? user;

  bool dark = false;
  bool loading = false;
  bool busy = false;
  bool disposed = false;

  String? error;

  List<Flower> flowers = List.of(ApiService.catalog);

  Set<String> favorites = {};
  List<Bouquet> orders = [];

  Map<String, int> selection = {};

  String paper = 'Pink';
  String ribbon = 'Green';
  String card = 'With Love';
  String message = '';

  String query = '';
  String category = 'All';

  int tab = 0;

  Timer? debounce;

  static const double courierFee = 1500;

  static const int courierMinutes = 3;

  static const int pickupMinutes = 2;

  Timer? tracker;
  String trackerSnapshot = '';

  FloraStore(
      this.prefs,
      this.auth,
      this.user,
      ) {
    dark = prefs.getBool('flora_dark') ?? false;
    _load();
    _startTracker();
  }

  void _startTracker() {
    trackerSnapshot = _stages();

    tracker = Timer.periodic(
      const Duration(seconds: 3),
          (_) {
        final next = _stages();

        if (next != trackerSnapshot) {
          trackerSnapshot = next;
          emit();
        }
      },
    );
  }

  String _stages() {
    final now = DateTime.now();

    return orders
        .map((order) => order.stageAt(now).name)
        .join(',');
  }

  int get activeOrders {
    final now = DateTime.now();

    return orders.where((order) {
      return order.stageAt(now) != DeliveryStage.received;
    }).length;
  }

  Future<void> confirmReceived(Bouquet order) async {
    if (busy) return;

    busy = true;
    emit();

    try {
      final updated = orders.map((item) {
        return item.id == order.id
            ? item.markReceived(DateTime.now())
            : item;
      }).toList();

      final success = await prefs.setString(
        'orders_$scope',
        jsonEncode(
          updated.map((item) => item.toJson()).toList(),
        ),
      );

      if (!success) {
        throw Exception('Could not update the order.');
      }

      orders = updated;
      trackerSnapshot = _stages();
    } finally {
      busy = false;
      emit();
    }
  }

  String get scope => user?.id ?? 'guest';

  void emit() {
    if (!disposed) notifyListeners();
  }

  void _load() {
    favorites = {};
    orders = [];

    resetBouquet(notify: false);

    if (user == null) return;

    try {
      favorites = (
          jsonDecode(
            prefs.getString(
              'favorites_$scope',
            ) ??
                '[]',
          ) as List
      ).cast<String>().toSet();
    } catch (e) {
      debugPrint('Favorites storage error: $e');
    }

    try {
      orders = (
          jsonDecode(
            prefs.getString(
              'orders_$scope',
            ) ??
                '[]',
          ) as List
      ).map((e) {
        return Bouquet.fromJson(
          Map<String, dynamic>.from(e),
        );
      }).toList();
    } catch (e) {
      debugPrint('Orders storage error: $e');
    }
  }

  void resetBouquet({
    bool notify = true,
  }) {
    selection = {};
    paper = 'Pink';
    ribbon = 'Green';
    card = 'With Love';
    message = '';

    if (notify) emit();
  }

  Future<void> refresh() async {
    if (loading) return;

    loading = true;
    error = null;

    emit();

    try {
      final updated = await api.fetch();

      final previous = {
        for (final flower in flowers)
          flower.id: flower,
      };

      flowers = updated.map((flower) {
        if (flower.image.isEmpty &&
            previous[flower.id]?.image.isNotEmpty ==
                true) {
          return flower.withImage(
            previous[flower.id]!.image,
          );
        }

        return flower;
      }).toList();

      final missing = flowers.where(
            (flower) => flower.image.isEmpty,
      ).length;

      if (missing > 0) {
        error =
        '$missing flower photos unavailable. '
            'Please try again.';
      }
    } catch (e) {
      error = 'Could not load flower photos.';

      debugPrint('API ERROR: $e');
    } finally {
      loading = false;
      emit();
    }
  }

  List<String> get categories => [
    'All',
    ...flowers.map(
          (flower) => flower.category,
    ).toSet(),
  ];

  List<Flower> get visible {
    return flowers.where((flower) {
      final categoryMatches =
          category == 'All' ||
              flower.category == category;

      final queryMatches =
      '${flower.name} '
          '${flower.category} '
          '${flower.meaning}'
          .toLowerCase()
          .contains(query);

      return categoryMatches && queryMatches;
    }).toList();
  }

  void search(String value) {
    debounce?.cancel();

    debounce = Timer(
      const Duration(milliseconds: 350),
          () {
        query = value.trim().toLowerCase();
        emit();
      },
    );
  }

  void filter(String value) {
    category = value;
    emit();
  }

  void navigate(int value) {
    if (value < 0 || value > 4) return;

    tab = value;
    emit();
  }

  Future<void> theme(bool value) async {
    dark = value;
    emit();

    await prefs.setBool('flora_dark', value);
  }

  int get count => selection.values.fold<int>(
    0,
        (sum, number) => sum + number,
  );

  double get total {
    if (count == 0) return 0;

    return flowers.fold<double>(
      500,
          (sum, flower) {
        return sum +
            flower.price *
                (selection[flower.id] ?? 0);
      },
    );
  }

  void change(Flower flower, int delta) {
    if (busy) return;

    final old = selection[flower.id] ?? 0;
    final next = old + delta;

    if (delta > 0 && count + delta > 35) {
      return;
    }

    if (next <= 0) {
      selection.remove(flower.id);
    } else {
      selection[flower.id] = next;
    }

    emit();
  }

  void customize({
    String? newPaper,
    String? newRibbon,
    String? newCard,
    String? newMessage,
  }) {
    if (busy) return;

    paper = newPaper ?? paper;
    ribbon = newRibbon ?? ribbon;
    card = newCard ?? card;
    message = newMessage ?? message;

    emit();
  }

  Future<void> toggle(Flower flower) async {
    if (user == null) {
      throw Exception(
        'Sign in to save flowers.',
      );
    }

    if (busy) return;

    busy = true;
    emit();

    try {
      final key = 'favorites_$scope';

      final updated = Set<String>.of(
        favorites,
      );

      if (!updated.add(flower.id)) {
        updated.remove(flower.id);
      }

      final success = await prefs.setString(
        key,
        jsonEncode(updated.toList()),
      );

      if (!success) {
        throw Exception(
          'Could not save flower.',
        );
      }

      favorites = updated;
    } finally {
      busy = false;
      emit();
    }
  }

  Future<void> login(
      String email,
      String password, {
        String? name,
      }) async {
    if (busy) return;

    busy = true;
    emit();

    try {
      final draft = Map<String, int>.of(
        selection,
      );

      final draftPaper = paper;
      final draftRibbon = ribbon;
      final draftCard = card;
      final draftMessage = message;

      user = await auth.authenticate(
        email,
        password,
        name: name,
      );

      _load();

      selection = draft;
      paper = draftPaper;
      ribbon = draftRibbon;
      card = draftCard;
      message = draftMessage;
    } finally {
      busy = false;
      emit();
    }
  }

  Future<void> logout() async {
    if (busy) return;

    busy = true;
    emit();

    try {
      await auth.setSession(null);

      user = null;

      _load();
    } finally {
      busy = false;
      emit();
    }
  }

  Future<void> checkout({
    required String deliveryType,
    required String recipient,
    required String address,
    required String phone,
    required String comment,
    required String deliveryDate,
    required String deliveryTime,
  }) async {
    if (busy) {
      throw Exception('Please wait.');
    }

    if (user == null) {
      throw Exception(
        'Sign in to place your order.',
      );
    }

    if (count == 0) {
      throw Exception(
        'Choose at least one flower.',
      );
    }

    if (recipient.trim().isEmpty) {
      throw Exception(
        'Enter recipient name.',
      );
    }

    final digits = phone.replaceAll(
      RegExp(r'\D'),
      '',
    );

    if (digits.length < 10 ||
        digits.length > 15) {
      throw Exception(
        'Enter a valid phone number.',
      );
    }

    if (deliveryType != 'Courier' &&
        deliveryType != 'Pickup') {
      throw Exception(
        'Invalid delivery method.',
      );
    }

    if (deliveryType == 'Courier' &&
        address.trim().isEmpty) {
      throw Exception(
        'Enter delivery address.',
      );
    }

    if (deliveryDate.isEmpty ||
        deliveryTime.isEmpty) {
      throw Exception(
        'Choose delivery date and time.',
      );
    }

    busy = true;
    emit();

    try {
      final fee = deliveryType == 'Courier'
          ? courierFee
          : 0.0;

      final order = Bouquet(
        id: DateTime.now()
            .microsecondsSinceEpoch
            .toString(),
        paper: paper,
        ribbon: ribbon,
        card: card,
        message: card == 'None' ? '' : message,
        flowers: selection,
        total: total + fee,
        date: DateTime.now(),
        deliveryType: deliveryType,
        recipient: recipient.trim(),
        address: deliveryType == 'Courier'
            ? address.trim()
            : '',
        phone: phone.trim(),
        comment: comment.trim(),
        deliveryDate: deliveryDate,
        deliveryTime: deliveryTime,
        deliveryFee: fee,
        status: 'Order placed',
        etaMinutes: deliveryType == 'Courier'
            ? courierMinutes
            : pickupMinutes,
      );

      final updated = [order, ...orders];

      final success = await prefs.setString(
        'orders_$scope',
        jsonEncode(
          updated.map(
                (item) => item.toJson(),
          ).toList(),
        ),
      );

      if (!success) {
        throw Exception(
          'Could not save your order.',
        );
      }

      orders = updated;

      resetBouquet(notify: false);
    } finally {
      busy = false;
      emit();
    }
  }

  @override
  void dispose() {
    disposed = true;

    debounce?.cancel();
    tracker?.cancel();

    super.dispose();
  }
}