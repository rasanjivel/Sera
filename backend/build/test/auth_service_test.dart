import 'package:sera_api/auth/auth_service.dart';
import 'package:test/test.dart';

void main() {
  late AuthService service;

  setUp(() => service = AuthService());

  group('register', () {
    test('creates an in-memory account that can log in', () {
      final user = service.register(
        name: 'Rakoto Jean',
        email: 'Jean@sera.mg',
        phone: '034 00 000 00',
        password: 'secret1',
        acceptedTerms: true,
      );

      final session = service.login(email: 'jean@sera.mg', password: 'secret1');

      expect(user.email, 'jean@sera.mg');
      expect(user.phone, '0340000000');
      expect(session.user.id, user.id);
      expect(session.accessToken, isNotEmpty);
    });

    test('rejects duplicate email addresses case-insensitively', () {
      service.register(
        name: 'Rakoto Jean',
        email: 'jean@sera.mg',
        password: 'secret1',
        acceptedTerms: true,
      );

      expect(
        () => service.register(
          name: 'Rakoto Jean',
          email: 'JEAN@SERA.MG',
          password: 'secret2',
          acceptedTerms: true,
        ),
        throwsA(
          isA<AuthException>().having(
            (error) => error.statusCode,
            'statusCode',
            409,
          ),
        ),
      );
    });

    test('requires acceptance of the terms', () {
      expect(
        () => service.register(
          name: 'Rakoto Jean',
          email: 'jean@sera.mg',
          password: 'secret1',
          acceptedTerms: false,
        ),
        throwsA(
          isA<AuthException>().having(
            (error) => error.code,
            'code',
            'terms_required',
          ),
        ),
      );
    });

    test('rejects invalid credentials at login', () {
      expect(
        () => service.login(email: 'unknown@sera.mg', password: 'secret1'),
        throwsA(
          isA<AuthException>().having(
            (error) => error.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
    });
  });
}
