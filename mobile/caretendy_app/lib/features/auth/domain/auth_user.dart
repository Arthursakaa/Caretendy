import 'package:flutter/foundation.dart';

/// Authenticated Caretendy account profile.
@immutable
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.defaultCurrency = 'IDR',
  });

  final String id;
  final String name;
  final String email;
  final String defaultCurrency;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'C';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
