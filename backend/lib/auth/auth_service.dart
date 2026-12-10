import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

final authService = AuthService();

final class AuthService {
  AuthService() {
    register(
      name: 'Rakoto Test',
      email: 'test@sera.mg',
      phone: '0340000000',
      password: 'secret1',
      acceptedTerms: true,
    );
  }

  final Map<String, _Account> _accounts = {};
  final Map<String, AuthUser> _sessions = {};
  final Map<String, String> _resetCodes = {};
  final Random _secureRandom = Random.secure();
  var _nextUserId = 1;

  AuthUser register({
    required String name,
    required String email,
    required String password,
    required bool acceptedTerms,
    String? phone,
  }) {
    final normalizedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPhone = (phone ?? '').replaceAll(RegExp(r'[\s.-]'), '');

    if (normalizedName.length < 2) {
      throw const AuthException(
        400,
        'invalid_name',
        'Name must have at least 2 characters.',
      );
    }
    if (!_isValidEmail(normalizedEmail)) {
      throw const AuthException(
        400,
        'invalid_email',
        'A valid email is required.',
      );
    }
    if (password.length < 6) {
      throw const AuthException(
        400,
        'invalid_password',
        'Password must have at least 6 characters.',
      );
    }
    if (!acceptedTerms) {
      throw const AuthException(
        400,
        'terms_required',
        'Terms must be accepted.',
      );
    }
    if (normalizedPhone.isNotEmpty &&
        !RegExp(r'^(\+?261|0)?3[2-9][0-9]{7}$').hasMatch(normalizedPhone)) {
      throw const AuthException(
        400,
        'invalid_phone',
        'Phone number is invalid.',
      );
    }
    if (_accounts.containsKey(normalizedEmail)) {
      throw const AuthException(
        409,
        'email_in_use',
        'An account already uses this email.',
      );
    }

    final salt = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    final passwordHash = _hashPassword(password, salt);
    final user = AuthUser(
      id: 'sera-user-${_nextUserId++}',
      name: normalizedName,
      email: normalizedEmail,
      phone: normalizedPhone.isEmpty ? null : normalizedPhone,
    );

    _accounts[normalizedEmail] = _Account(
      user: user,
      salt: salt,
      passwordHash: passwordHash,
    );

    return user;
  }

  AuthSession login({required String email, required String password}) {
    final normalizedEmail = email.trim().toLowerCase();
    final account = _accounts[normalizedEmail];

    if (account == null || !_verifyPassword(password, account)) {
      throw const AuthException(
        401,
        'invalid_credentials',
        'Email or password is incorrect.',
      );
    }

    final token = base64Url
        .encode(List<int>.generate(32, (_) => _secureRandom.nextInt(256)))
        .replaceAll('=', '');

    _sessions[token] = account.user;
    return AuthSession(accessToken: token, user: account.user);
  }

  AuthUser? userFromToken(String? token) {
    if (token == null || token.isEmpty) return null;
    final clean = token.startsWith('Bearer ') ? token.substring(7).trim() : token;
    return _sessions[clean];
  }

  void logout(String? token) {
    if (token == null || token.isEmpty) return;
    final clean = token.startsWith('Bearer ') ? token.substring(7).trim() : token;
    _sessions.remove(clean);
  }

  Map<String, Object?> requestPasswordReset(String email) {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_isValidEmail(normalizedEmail)) {
      throw const AuthException(
        400,
        'invalid_email',
        'A valid email is required.',
      );
    }
    final exists = _accounts.containsKey(normalizedEmail);
    final code = (100000 + _secureRandom.nextInt(900000)).toString();
    if (exists) {
      _resetCodes[normalizedEmail] = code;
    }
    return {
      'sent': true,
      'email': normalizedEmail,
      'message': exists
          ? "Kaody fanavaozana nalefa any amin'ny $normalizedEmail (kaody: $code)."
          : "Raha misy kaonty amin'ny $normalizedEmail dia nalefa ny torolalana.",
      if (exists) 'resetCode': code,
    };
  }

  void confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    if (newPassword.length < 6) {
      throw const AuthException(
        400,
        'invalid_password',
        'Password must have at least 6 characters.',
      );
    }
    final expected = _resetCodes[normalizedEmail];
    final account = _accounts[normalizedEmail];
    if (expected == null || account == null || expected != code.trim()) {
      throw const AuthException(
        400,
        'invalid_reset_code',
        'Reset code is invalid or expired.',
      );
    }
    final salt = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    final passwordHash = _hashPassword(newPassword, salt);
    _accounts[normalizedEmail] = _Account(
      user: account.user,
      salt: salt,
      passwordHash: passwordHash,
    );
    _resetCodes.remove(normalizedEmail);
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

  List<int> _hashPassword(String password, List<int> salt) =>
      sha256.convert([...salt, ...utf8.encode(password)]).bytes;

  bool _verifyPassword(String password, _Account account) {
    final candidate = _hashPassword(password, account.salt);
    var difference = 0;
    for (var index = 0; index < candidate.length; index++) {
      difference |= candidate[index] ^ account.passwordHash[index];
    }
    return difference == 0;
  }
}

final class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
  };
}

final class AuthSession {
  const AuthSession({required this.accessToken, required this.user});

  final String accessToken;
  final AuthUser user;

  Map<String, Object?> toJson() => {
    'accessToken': accessToken,
    'tokenType': 'Bearer',
    'user': user.toJson(),
  };
}

final class AuthException implements Exception {
  const AuthException(this.statusCode, this.code, this.message);

  final int statusCode;
  final String code;
  final String message;
}

final class _Account {
  const _Account({
    required this.user,
    required this.salt,
    required this.passwordHash,
  });

  final AuthUser user;
  final List<int> salt;
  final List<int> passwordHash;
}
