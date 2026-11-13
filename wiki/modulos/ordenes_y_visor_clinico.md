---
type: module
title: Módulo — Órdenes Clínicas y Visor de Resultados
description: Especificación de la búsqueda reactiva de órdenes médicas, expediente del paciente y visor clínico de parámetros analíticos con badges de flags de laboratorio.
tags: [orders, clinical_results, medical_flags, lab_tests, visor, patient]
timestamp: 2026-11-12T12:00:00Z
---

# 🩺 Órdenes Clínicas y Visor de Resultados

Este módulo permite a los directores y supervisores médicos consultar el histórico de órdenes, buscar estudios por paciente o folio en tiempo real y **revisar de forma inmediata los resultados analíticos** capturados por el laboratorio.

---

## 🎯 1. Objetivos del Módulo

1. **Búsqueda Instantánea:** Filtrar órdenes por nombre de paciente, folio clínico o rango de fechas con debounce de 300ms.
2. **Supervisión Médica:** Consultar el estado clínico (`PENDING`, `IN_REVIEW`, `COMPLETED`, `CANCELLED`). El filtro **En revisión** agrupa las órdenes con resultados completos que esperan la finalización explícita desde la terminal principal.
3. **Visor Clínico Ergonómico:** Presentar los valores analíticos obtenidos comparados contra los rangos de referencia, destacando inmediatamente cualquier anomalía médica.

---

## 🗂️ 2. Estructura de Archivos

```
serum_mobile/lib/
├── src/
│   ├── cubits/
│   │   └── order_cubit/
│   │       ├── order_mobile_cubit.dart
│   │       └── order_mobile_state.dart
│   └── modules/
│       └── order/
│           ├── view/
│           │   ├── order_screen.dart           # Lista con buscador en vivo
│           │   └── order_detail_screen.dart    # Vista extendida de orden
│           └── widgets/
│               ├── order_card.dart             # Tarjeta resumen de orden
│               ├── order_results_modal.dart    # Visor de resultados analíticos
│               └── order_analytic_result_item.dart # Fila con valor, unidad, rango y badge
```

---

## 🧬 3. Visor Clínico y Sistema de Flags Médicos

Cada parámetro de una prueba clínica procesada se visualiza con su valor reportado, unidad de medida y rango de referencia según la edad y género del paciente.

`OrderAnalyticResultItem` (`src/modules/order/widgets/order_analytic_result_item.dart`) consume el pipeline `ClinicalEvaluationService` de `serum_business`, que compone `ReferenceValueResolver` y `ClinicalAlertEvaluator` para resolver la demografía, el rango aplicable y la alerta clínica. El `alertFlag` persistido en la orden se ignora: la evaluación se recalcula con el valor actual y el rango resuelto, y no se calculan `H`/`L` cuando no hay rango aplicable. Los resultados de texto libre, los numéricos no parseables **con rango resuelto** y los cualitativos sin valor esperado se reportan como `SIN EVALUAR`.

El widget mapea los estados semánticos del pipeline a los badges del visor:

| Estado semántico (`ClinicalEvaluationStatus`) | Representación en el visor |
| :--- | :--- |
| `pending` | Pendiente |
| `normal` | Normal |
| `high` | Alto |
| `low` | Bajo |
| `abnormal` | Anormal |
| `noReference` | Sin rango |
| `noDemographics` | Sin datos |
| `notEvaluable` | Sin evaluar |

El widget `MedicalFlagBadge` (`src/widgets/common/medical_flag_badge.dart`) renderiza los badges con el color e icono correspondientes a cada estado.

### Ejemplo Visual en la Fila del Visor:
```
Glucosa en Suero
Valor: 142 mg/dL       Rango: 70 - 100 mg/dL       [ ▲ ALTO ]
```

---

## 🚫 4. Límite Operativo en Móvil

> ⚠️ **REGLA ESTRICTA DE SOLO LECTURA:**
> Serum Mobile **NO permite capturar ni editar resultados clínicos**. La captura y validación analítica es responsabilidad del personal bioanalista en la terminal de laboratorio (`serum_app_front`). En el móvil, el supervisor únicamente audita y consulta la información.
