import 'package:flutter_test/flutter_test.dart';
import 'package:blood_donation_app/core/utils.dart';

void main() {
  group('Validation Tests', () {
    test('Email validation works correctly', () {
      expect(AppUtils.validateEmail('test@example.com'), isNull);
      expect(AppUtils.validateEmail('invalid-email'), isNotNull);
      expect(AppUtils.validateEmail(''), isNotNull);
    });

    test('Phone validation works correctly', () {
      expect(AppUtils.validatePhone('+1234567890'), isNull);
      expect(AppUtils.validatePhone('1234567890'), isNull);
      expect(AppUtils.validatePhone('invalid-phone'), isNotNull);
      expect(AppUtils.validatePhone(''), isNotNull);
    });

    test('Password validation works correctly', () {
      expect(AppUtils.validatePassword('password123'), isNull);
      expect(AppUtils.validatePassword('12345'), isNotNull);
      expect(AppUtils.validatePassword(''), isNotNull);
    });

    test('Password confirmation validation works correctly', () {
      expect(AppUtils.validateConfirmPassword('password123', 'password123'), isNull);
      expect(AppUtils.validateConfirmPassword('password123', 'different'), isNotNull);
      expect(AppUtils.validateConfirmPassword('', 'password123'), isNotNull);
    });

    test('Name validation works correctly', () {
      expect(AppUtils.validateName('John Doe'), isNull);
      expect(AppUtils.validateName('A'), isNotNull);
      expect(AppUtils.validateName(''), isNotNull);
    });

    test('Password strength calculation works correctly', () {
      expect(AppUtils.getPasswordStrength('weak'), lessThan(0.5));
      expect(AppUtils.getPasswordStrength('StrongPass123!'), equals(1.0));
      expect(AppUtils.getPasswordStrength(''), equals(0.0));
    });
  });
}
