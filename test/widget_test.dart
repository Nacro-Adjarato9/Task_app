import 'package:flutter_test/flutter_test.dart';
import 'package:task_app/core/utils/input_validator.dart';

void main() {
  group('InputValidator', () {
    test('validateTaskTitle returns error for empty title', () {
      expect(InputValidator.validateTaskTitle(''), isNotNull);
      expect(InputValidator.validateTaskTitle('   '), isNotNull);
    });

    test('validateTaskTitle returns null for valid title', () {
      expect(InputValidator.validateTaskTitle('Acheter du lait'), isNull);
    });
  });
}
