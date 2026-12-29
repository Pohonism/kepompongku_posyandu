import 'package:flutter_test/flutter_test.dart';
import 'package:kepompongku_posyandu/core/utils/validators.dart';

void main() {
  group('NIK petugas (PETUGAS.nik_petugas)', () {
    test('menormalkan NIK 16 digit dengan spasi/pemisah', () {
      expect(
        AppValidators.normalizeCadreIdentifier('3204 1255 0890 0012'),
        '3204125508900012',
      );
      expect(
        AppValidators.normalizeCadreIdentifier('3204125508900012'),
        '3204125508900012',
      );
      expect(AppValidators.cadreIdentifier('3204125508900012'), isNull);
    });

    test('menolak selain 16 digit angka (termasuk format ID Kader lama)', () {
      for (final input in [
        '',
        'KDR-3204-0012',
        '32040012',
        '320412550890001',
        '32041255089000123',
        'ABCD125508900012',
      ]) {
        expect(AppValidators.normalizeCadreIdentifier(input), isNull);
        expect(AppValidators.cadreIdentifier(input), isNotNull);
      }
    });
  });
}
