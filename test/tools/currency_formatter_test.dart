import 'package:flutter_test/flutter_test.dart';
import 'package:serum_business/serum_business.dart';
import 'package:serum_mobile/src/tools/formatters/currency_formatter.dart';

void main() {
  setUp(() {
    NumberFormatter.configureCurrencyResolver(() => AppCurrency.nio);
  });

  tearDown(() {
    NumberFormatter.configureCurrencyResolver(null);
  });

  group('CurrencyFormatter Tests', () {
    test('formatCentsToCurrency formatea enteros positivos a divisa con centavos', () {
      expect(formatCentsToCurrency(15050), 'C\$150.50');
      expect(formatCentsToCurrency(100), 'C\$1.00');
      expect(formatCentsToCurrency(50), 'C\$0.50');
      expect(formatCentsToCurrency(245000), 'C\$2,450.00');
    });

    test('formatCentsToCurrency formatea 0 correctamente', () {
      expect(formatCentsToCurrency(0), 'C\$0.00');
    });

    test('formatCentsToCurrency formatea valores negativos correctamente', () {
      expect(formatCentsToCurrency(-2500), '-C\$25.00');
      expect(formatCentsToCurrency(-150000), '-C\$1,500.00');
    });

    test('formatCentsSigned agrega prefijo "+" a valores positivos y conserva "-"', () {
      expect(formatCentsSigned(15000), '+C\$150.00');
      expect(formatCentsSigned(-15000), '-C\$150.00');
      expect(formatCentsSigned(0), 'C\$0.00');
    });

    test('formatCentsToCompact formatea valores grandes en formato abreviado', () {
      expect(formatCentsToCompact(150000), 'C\$1.5K');
    });

    test('refleja la moneda vigente sin reiniciar el formatter', () {
      var current = AppCurrency.nio;
      NumberFormatter.configureCurrencyResolver(() => current);

      expect(formatCentsToCurrency(15050), 'C\$150.50');

      current = AppCurrency.usd;
      expect(formatCentsToCurrency(15050), 'US\$150.50');

      current = AppCurrency.eur;
      expect(formatCentsToCurrency(15050), '€150.50');
    });
  });
}
