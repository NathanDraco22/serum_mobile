import 'package:serum_business/serum_business.dart';

/// Formatea una cantidad en centavos enteros (`int`) a formato de moneda con símbolo.
///
/// El símbolo se toma del resolver global registrado por `AppSettingsCubit`.
/// Si no hay configuración cargada, `NumberFormatter` usa NIO (`C$`).
///
/// Ejemplo:
/// - `formatCentsToCurrency(15050)` -> `"C$150.50"`
/// - `formatCentsToCurrency(0)` -> `"C$0.00"`
/// - `formatCentsToCurrency(-2500)` -> `"-C$25.00"`
String formatCentsToCurrency(int cents, {String? currencySymbol}) {
  return NumberFormatter.convertToMoneyLike(cents, symbol: currencySymbol);
}

/// Formatea una cantidad en centavos enteros (`int`) con signo explícito (`+` o `-`).
String formatCentsSigned(int cents, {String? currencySymbol}) {
  return NumberFormatter.convertToMoneyLikeSigned(cents, symbol: currencySymbol);
}

/// Formatea una cantidad en centavos a formato compacto para gráficos o badges.
String formatCentsToCompact(int cents, {String? currencySymbol}) {
  return NumberFormatter.convertToMoneyLikeCompact(cents, symbol: currencySymbol);
}
