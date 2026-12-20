import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/validators.dart';

void main() {
  group('Validators.requiredText', () {
    test('rejects empty text', () {
      expect(Validators.requiredText('   ', fieldName: 'name'), isNotNull);
    });

    test('rejects text that is too short', () {
      expect(
        Validators.requiredText('A', fieldName: 'name', minLength: 2),
        isNotNull,
      );
    });

    test('accepts a real name', () {
      expect(Validators.requiredText('Abd', fieldName: 'name'), isNull);
    });
  });

  group('Validators.cityName', () {
    test('rejects an empty city', () {
      expect(Validators.cityName(''), isNotNull);
    });

    test('rejects numbers', () {
      expect(Validators.cityName('Cairo1'), isNotNull);
    });

    test('accepts an English city name', () {
      expect(Validators.cityName('Cairo'), isNull);
    });

    test('accepts an Arabic city name', () {
      expect(Validators.cityName('القاهرة'), isNull);
    });
  });
}
