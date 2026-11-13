---
type: module
title: Módulo — Administración, Edición y Ciclo de Vida de Usuarios
description: Especificación del directorio de colaboradores, alta y edición de usuarios, asignación de roles/sucursales y activación/desactivación desde Serum Mobile.
tags: [users, administration, roles, branches, crud, modal, edit, deactivate]
timestamp: 2026-11-12T12:00:00Z
---

# 👥 Administración y Ciclo de Vida de Usuarios

El módulo de **Administración de Usuarios** permite a los socios y directores gestionar el personal del laboratorio clínico directamente desde el dispositivo móvil: consultar el directorio institucional, **dar de alta colaboradores**, **editar sus datos y accesos** y **activarlos o desactivarlos** sin eliminar el registro.

---

## 🎯 1. Objetivos del Módulo

1. **Directorio Móvil:** Listar colaboradores activos e inactivos, filtrando por rol o búsqueda por nombre/correo/teléfono.
2. **Alta Rápida de Usuarios:** Formulario modal ergonómico para registrar nuevos técnicos, recepcionistas, flebotomistas o químicos sin requerir estar en una computadora de escritorio.
3. **Edición y Ciclo de Vida:** Corregir datos, cambiar rol, reasignar sucursales, resetear contraseña y activar/desactivar cuentas.
4. **Asignación Segura de Permisos:** Selección de rol del sistema (`RolesRepository`) y sedes permitidas (`BranchesRepository`).

---

## 🗂️ 2. Estructura de Archivos

```
serum_mobile/lib/
├── src/
│   ├── cubits/
│   │   └── user_cubit/
│   │       ├── user_mobile_cubit.dart
│   │       └── user_mobile_state.dart
│   └── modules/
│       └── user/
│           ├── view/
│           │   └── user_screen.dart            # Directorio con FAB '+' y acciones
│           └── widgets/
│               ├── user_card.dart              # Tarjeta con menú Editar/Desactivar
│               ├── user_form_modal.dart        # Formulario modal de alta y edición
│               ├── user_role_dropdown.dart     # Selector de rol con nivel de acceso
│               └── user_branch_selector.dart   # Multi-selección de sucursales
```

---

## 📝 3. Formulario Modal de Alta y Edición (`UserFormModal`)

El formulario se despliega como un `showModalBottomSheet` amplio con validaciones reactivas. En modo edición precarga los datos del colaborador y la contraseña es opcional (si se deja vacía, se conserva la actual).

| Campo | Tipo | Validaciones |
| :--- | :--- | :--- |
| **Nombre Completo** | `TextFormField` | Requerido, mínimo 3 caracteres. |
| **Nombre de Usuario** | `TextFormField` | Requerido, sin espacios, solo letras/números/punto/guion/guion bajo. |
| **Correo Electrónico** | `TextFormField` | Opcional, formato de correo válido si se captura. |
| **Teléfono** | `TextFormField` | Opcional. |
| **Contraseña** | `TextFormField` (obscure) | Requerida en alta (mínimo 6). En edición, opcional; vacía conserva la actual. |
| **Rol del Sistema** | `DropdownButtonFormField` | Lista dinámica de `RolesRepository`; el `accessLevel` se deriva del rol. Deshabilitado en autoedición. |
| **Sucursales Autorizadas** | `FilterChip` / Multi-select | Precargadas desde `user.branches`; se exige al menos una si el catálogo no está vacío. Se muestran con `BranchInDb.displayName` (`Nombre - Ciudad`). |
| **Usuario Activo** | `SwitchListTile` | Activo por defecto. Deshabilitado en autoedición. |

---

## 🔄 4. Flujo de Edición y Activación/Desactivación

1. El administrador abre **Administración Central → Usuarios** o navega a `/users`.
2. En la tarjeta del colaborador, el menú `⋮` ofrece:
   - **Editar:** abre `UserFormModal` en modo edición.
   - **Desactivar/Reactivar:** cambia `isActive` mediante `PATCH /api/v1/users/{id}`.
3. La desactivación solicita confirmación con `ConfirmActionDialog` y advierte que el colaborador no podrá iniciar sesión.
4. Al guardar, `UsersRepository.updateUserById` actualiza el backend, el repositorio emite un evento reactivo, el listado se refresca y se muestra un snackbar.
5. Si el administrador edita su propia cuenta, se invoca `AppSessionCubit.refreshCurrentUser()` para actualizar nombre, sucursales y permisos de la sesión activa.

> **No hay acción de eliminar en móvil.** El borrado lógico queda reservado para herramientas administrativas de escritorio.

---

## 🛡️ 5. Reglas de Negocio y Seguridad

- **Restricción Exclusiva para Administradores:** En **Serum Mobile**, el acceso a la pantalla de usuarios (`/users`), el alta, la edición y la activación/desactivación están reservados **exclusivamente para usuarios Administradores** (`isAdmin == true`: Root, `accessLevel >= 5`, o rol `'Admin'`/`'Administrador'`). Los supervisores operativos no tienen visible esta pestaña ni acceso a su ruta.
- **Protección del Backend:** `GET /users` exige JWT autenticado; `POST`, `PATCH` y `DELETE` exigen `require_admin_user`. Las API Keys no pueden administrar usuarios.
- **Usuario Root/Interno:** no puede modificarse ni eliminarse desde la API.
- **Autoedición:** un administrador puede editar su nombre, usuario, contacto, contraseña y sucursales, pero **no puede cambiar su propio rol ni desactivar su cuenta**.
- **Último Administrador:** el backend impide dejar el sistema sin al menos un administrador activo.
- **Turno de Caja Abierto:** no se puede desactivar a un colaborador que tenga un turno de caja en estado `OPEN`.
- **Duplicados:** al editar se validan username, email y teléfono contra los demás usuarios.
- **Normalización:** email y teléfono vacíos se persisten como `null`; el username se guarda en minúsculas desde el formulario móvil.
- **Sucursales:** si el catálogo tiene sedes, se exige al menos una. Un usuario legado con `branches: []` se interpreta como acceso global y el formulario preselecciona todas.

---

## ⚠️ 6. Límites de la Versión Móvil

- No se capturan datos extendidos de RH (CURP, dirección, fecha de nacimiento, número de empleado, foto, horario).
- No se elimina físicamente ni lógicamente desde la app.
- No hay auditoría de quién editó a quién; solo se actualiza `updatedAt`.
- La edición de sucursales de otro usuario no invalida su sesión activa hasta el siguiente refresco o inicio de sesión.
