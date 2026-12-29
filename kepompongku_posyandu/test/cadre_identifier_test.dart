import 'package:flutter_test/flutter_test.dart';
import 'package:kepompongku_posyandu/core/utils/validators.dart';

void main() {
  group('normalizeCadreIdentifier', () {
    test('menerima berbagai cara penulisan ID Kader', () {
      for (final input in [
        'KDR-3204-0012',
        'kdr-3204-0012',
        'kdr 3204 0012',
        'KDR32040012',
        '3204-0012',
        '32040012',
        '  3204 0012 ',
      ]) {
        expect(AppValidators.normalizeCadreIdentifier(input), 'KDR-3204-0012');
      }
    });

    test('NIK 16 digit dikembalikan apa adanya', () {
      expect(
        AppValidators.normalizeCadreIdentifier('3204 1255 0890 0012'),
        '3204125508900012',
      );
    });

    test('menolak format yang salah', () {
      for (final input in ['', 'KDR-123', '1234567', '123456789', 'ABC12345']) {
        expect(AppValidators.normalizeCadreIdentifier(input), isNull);
        expect(AppValidators.cadreIdentifier(input), isNotNull);
      }
      expect(AppValidators.cadreIdentifier('32040012'), isNull);
    });
  });
}
