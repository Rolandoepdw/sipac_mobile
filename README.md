# SIPAC Mobile 4

![CI](https://github.com/Rolandoepdw/sipac_mobile/actions/workflows/ci.yml/badge.svg)
![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart)
![Tests](https://img.shields.io/badge/tests-passing-brightgreen)

App móvil Android del módulo de tareas de **SIPAC 4.0**, el Sistema de Planificación de Actividades de la Universidad de las Ciencias Informáticas (UCI). Nació como **trabajo de diploma** y hoy se mantiene como proyecto de portafolio.

La app permite consultar y gestionar actividades desde el móvil: calendario diario, semanal y mensual, detalle, creación, edición, eliminación y persistencia local con SQLite.

## Demo sin servidor

La app incluye un **modo demo local** para que cualquier persona pueda probarla sin credenciales ni acceso al servidor SIPAC:

1. Ejecuta la app.
2. En la pantalla de login, pulsa **Probar demo**.
3. Se cargan actividades de ejemplo en SQLite y se abre el calendario.

La demo no sincroniza con SIPAC; solo muestra el flujo y la interfaz con datos locales.

## Portada

![SIPAC Mobile](docs/cover.jpg)

## Funcionalidades

- Autenticación contra SIPAC (requiere servidor y credenciales).
- Dashboard con calendario mensual y eventos del día.
- Calendario en tres vistas: **diaria**, **semanal** y **mensual**.
- Modo demo local con datos de ejemplo, sin servidor.
- Listado de actividades con búsqueda y filtro por fechas.
- Detalle de actividades.
- Creación, edición y eliminación de actividades.
- Campos de actividad: color, denominación, fechas, lugar, estrategia, líder interno/externo, objetivos, procesos, participantes y participantes externos.
- Persistencia local con **SQLite** para consultar sin conexión.
- Cliente REST para el módulo de actividades de SIPAC 4.0 (Django REST).
- Pantalla **Sincronizar** que actualiza las actividades por su ID de SIPAC y conserva los datos locales que el servidor no envía. Requiere sesión real.
- Animaciones con **Rive** y visualizaciones con **fl_chart**.
- Selector de color con **flex_color_picker**.
- **Modo demo** con datos de ejemplo.

## Stack

- **Flutter 3.47 / Dart 3.13**
- **Cubit / BLoC** para estado
- **SQLite** (`sqflite`) para persistencia local
- **HTTP** para el consumo de la API REST
- **Clean Architecture** (data / domain / presentation)
- **Rive** para animaciones
- **fl_chart** para gráficos
- **table_calendar** y **calendar_view** para el calendario
- **elegant_notification** para feedback visual
- **dropdown_search**, **flex_color_picker**, **shared_preferences**

## Arquitectura

```text
lib/
├── core/
│   ├── data/
│   │   ├── data_source/      # SQLite, HTTP, overrides de desarrollo
│   │   ├── entities/         # Activity, Strategy, Participant, ...
│   │   └── repositories/     # Acceso a SQLite
│   ├── demo/                 # Datos de ejemplo para el modo demo
│   ├── domain/
│   │   ├── activity_cubit/   # Estado de actividades
│   │   ├── ...               # Cubits por entidad
│   │   └── use_case.dart     # Login, logout, actividades REST
│   ├── presentation/
│   │   ├── pages/            # Login, dashboard, actividades, formularios
│   │   └── components/       # Calendario, dropdowns, drawer, inputs
│   ├── styles/               # Tema, colores, tipografía
│   └── utils/                # Fechas, validadores, Rive, helpers
└── main.dart                 # Bootstrap, DI, rutas
```

## Empezar

Requisitos:

- Flutter **3.47.7** o superior
- Android SDK y un dispositivo/emulador Android

```bash
flutter pub get
flutter run
```

Para compilar el APK de depuración:

```bash
flutter build apk --debug
```

## Tests

```bash
flutter test
```

El test de integración requiere un dispositivo y un servidor SIPAC accesible:

```bash
flutter test integration_test/login_test.dart
```

## Limitaciones

- El login y la sincronización reales requieren el servidor **SIPAC 4.0** y credenciales válidas. Por eso existe el modo demo.
- La demo es local: no refleja cambios en el servidor.
- El proyecto está enfocado en Android; no se mantiene una versión iOS.
- Quedan tareas de deuda técnica: interfaces de repositorio, casos de uso más estrictos, más tests de widget/integración y firma de release.

## Roadmap

- [ ] Extraer interfaces de repositorio y casos de uso.
- [ ] Completar la cola de sincronización offline y la resolución de conflictos.
- [ ] Ampliar la cobertura de tests y el CI.
- [ ] Revisar accesibilidad y localización.
- [ ] Configurar firma de release y publicación interna.

## Contexto académico

Trabajo de diploma para optar por el título de **Ingeniero en Ciencias Informáticas** en la Universidad de las Ciencias Informáticas (La Habana, 2023). El sistema SIPAC y sus servicios pertenecen a la UCI.

## Autor

**Rolando Emmanuel Pérez Domínguez**

- GitHub: [@Rolandoepdw](https://github.com/Rolandoepdw)

## Licencia

Código compartido como muestra de portafolio. **SIPAC** y la **Universidad de las Ciencias Informáticas** conservan los derechos sobre el sistema, sus servicios y sus marcas.
