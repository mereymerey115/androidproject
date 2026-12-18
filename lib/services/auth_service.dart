import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

import '../models/user.dart';

export '../models/user.dart';

class AuthService {
  final SharedPreferences prefs;

  final secure = const FlutterSecureStorage();

  AuthService(this.prefs);

  Map<String, dynamic> get accounts =>
      Map<String, dynamic>.from(
        jsonDecode(
          prefs.getString('flora_accounts') ?? '{}',
        ) as Map,
      );

  Future<String> hash(
      String password,
      List<int> salt,
      ) async {
    final key = await Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 210000,
      bits: 256,
    ).deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    return base64Encode(await key.extractBytes());
  }

  Future<String?> session() async {
    if (kIsWeb) {
      return prefs.getString('flora_session');
    }

    return secure.read(key: 'flora_session');
  }

  Future<void> setSession(String? email) async {
    if (kIsWeb) {
      if (email == null) {
        await prefs.remove('flora_session');
      } else {
        await prefs.setString(
          'flora_session',
          email,
        );
      }
    } else {
      if (email == null) {
        await secure.delete(key: 'flora_session');
      } else {
        await secure.write(
          key: 'flora_session',
          value: email,
        );
      }
    }
  }

  Future<FloraUser?> restore() async {
    final email = await session();
    final row = accounts[email];

    return row is Map<String, dynamic>
        ? FloraUser.fromJson(row)
        : null;
  }

  Future<FloraUser> authenticate(
      String email,
      String password, {
        String? name,
      }) async {
    email = email.trim().toLowerCase();

    if (!RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    ).hasMatch(email)) {
      throw Exception('Enter a valid email.');
    }

    if (password.length < 6) {
      throw Exception(
        'Password must contain at least 6 characters.',
      );
    }

    final data = accounts;

    if (name != null) {
      if (name.trim().isEmpty) {
        throw Exception('Enter your name.');
      }

      if (data.containsKey(email)) {
        throw Exception('Email already registered.');
      }

      final random = Random.secure();

      final salt = List<int>.generate(
        16,
            (_) => random.nextInt(256),
      );

      data[email] = {
        'id': base64UrlEncode(
          List<int>.generate(
            18,
                (_) => random.nextInt(256),
          ),
        ),
        'name': name.trim(),
        'email': email,
        'salt': base64Encode(salt),
        'hash': await hash(password, salt),
      };

      if (!await prefs.setString(
        'flora_accounts',
        jsonEncode(data),
      )) {
        throw Exception('Could not save account.');
      }
    } else {
      final row = data[email];

      if (row is! Map<String, dynamic> ||
          await hash(
            password,
            base64Decode(row['salt']),
          ) !=
              row['hash']) {
        throw Exception('Invalid email or password.');
      }
    }

    await setSession(email);

    return FloraUser.fromJson(
      data[email] as Map<String, dynamic>,
    );
  }
}