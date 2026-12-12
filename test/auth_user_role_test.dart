import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/features/auth/data/models/auth_user.dart';

void main() {
  test('parses the three server-defined account roles', () {
    for (final role in UserRole.values) {
      final user = AuthUser.fromJson({
        'id': 7,
        'email': 'person@example.com',
        'nickname': 'Pilot',
        'providers': ['password'],
        'role': role.name,
      });
      expect(user.role, role);
      expect(user.toJson()['role'], role.name);
    }
  });

  test('missing or unknown roles fail closed to regular', () {
    final missing = AuthUser.fromJson({'id': 1, 'email': 'a@b.co', 'nickname': 'A'});
    final unknown = AuthUser.fromJson({'id': 2, 'email': 'b@b.co', 'nickname': 'B', 'role': 'superuser'});
    expect(missing.role, UserRole.regular);
    expect(unknown.role, UserRole.regular);
    expect(missing.isAdmin, isFalse);
    expect(missing.isPro, isFalse);
  });
}
