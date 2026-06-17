import 'package:flutter_test/flutter_test.dart';
import 'package:georeminder/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('returns error for empty value', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email(null), 'Email is required');
    });

    test('returns error for malformed email', () {
      expect(Validators.email('not-an-email'), 'Enter a valid email');
      expect(Validators.email('a@b'), 'Enter a valid email');
    });

    test('returns null for valid email', () {
      expect(Validators.email('hello@example.com'), isNull);
      expect(Validators.email('a.b+c@example.co.in'), isNull);
    });
  });

  group('Validators.password', () {
    test('returns error for short password', () {
      expect(Validators.password('123'), 'Password must be at least 6 characters');
    });

    test('returns null for valid password', () {
      expect(Validators.password('secret123'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('flags mismatch', () {
      expect(Validators.confirmPassword('abc', 'xyz'),
          'Passwords do not match');
    });

    test('null when matching', () {
      expect(Validators.confirmPassword('same', 'same'), isNull);
    });
  });

  group('Validators.title', () {
    test('rejects empty and short titles', () {
      expect(Validators.title(''), isNotNull);
      expect(Validators.title('a'), isNotNull);
    });

    test('accepts proper title', () {
      expect(Validators.title('Buy milk'), isNull);
    });
  });

  group('Validators.radius', () {
    test('rejects out-of-bounds radius', () {
      expect(Validators.radius(10), isNotNull);
      expect(Validators.radius(99999), isNotNull);
    });

    test('accepts valid radius', () {
      expect(Validators.radius(500), isNull);
    });
  });
}
