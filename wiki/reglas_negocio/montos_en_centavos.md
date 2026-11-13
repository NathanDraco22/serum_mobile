---
type: concept
title: Regla de Negocio — Montos Monetarios en Centavos
description: Política estricta de cálculo y persistencia monetaria utilizando enteros (int) en centavos para eliminar errores de redondeo de punto flotante.
tags: [currency, cents, int, formatting, finance, precision]
timestamp: 2026-10-21T16:29:00Z
---

# 🪙 Montos Monetarios en Centavos (`int`)

En todo el ecosistema **Serum LIS**, incluyendo la aplicación móvil **Serum Mobile**, el cálculo, almacenamiento y transmisión de valores monetarios sigue una **política de tolerancia cero a errores de redondeo**.

---

## 🚫 1. Prohibición de Punto Flotante (`double`)

- **Bajo ninguna circunstancia** se debe utilizar el tipo primitivo `double` para representar precios, costos, subtotales, impuestos, abonos o balances de arqueo en variables de estado o lógica de negocio.
- **Problema conocido de `double`:** Operaciones como `0.1 + 0.2` producen `0.30000000000000004`, lo que en transacciones contables genera descuadres acumulados en turnos de caja y discrepancias de auditoría.

---

## 🎯 2. Estándar de Representación en Centavos

- Todas las cantidades de dinero se expresan en **centavos enteros (`int`)**:
  - \$1.00 MXN se representa como `100`.
  - \$150.50 MXN se representa como `15050`.
  - \$2,400.00 MXN se representa como `240000`.

---

## 🛠️ 3. Formateo y Visualización en UI

La transformación a formato decimal con signo de moneda se realiza **únicamente en la capa de presentación**, empleando el formatter centralizado de `serum_business`:

```dart
// El símbolo lo resuelve el AppSettingsCubit global.
String formatCentsToCurrency(int cents, {String? currencySymbol}) {
  return NumberFormatter.convertToMoneyLike(cents, symbol: currencySymbol);
}
```

La moneda vigente se carga desde `GET /api/v1/app-settings/current` en
`AppSettingsCubit` y se registra con
`NumberFormatter.configureCurrencyResolver(() => currency)`. Si todavía no
hay configuración cargada, el fallback es `NIO` (`C$`).

### Ejemplos de Salida (con moneda NIO):
- `145000` ➔ `"C$1,450.00"`
- `50` ➔ `"C$0.50"`
- `-25000` ➔ `"-C$250.00"`

> **Semántica:** la moneda es solo de presentación. Cambiarla en la app de
> escritorio no convierte los montos históricos. Ver
> [Formatter Global con Resolver Inyectado](/wiki/convenciones/global-formatter-resolver.md).

---

## 🧮 4. Cálculos y Agregaciones en el Móvil

Todas las sumatorias de tarjetas KPI (ingresos del día, balances esperados de turnos, descuentos otorgados) se realizan sumando enteros:

```dart
final int totalRevenueCents = orders.fold(0, (sum, order) => sum + order.totalCents);
```
