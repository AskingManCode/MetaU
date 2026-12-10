# Aplicación Móvil – MetaU

Cliente móvil multiplataforma para estudiantes del sistema académico y financiero **MetaU**, desarrollado con **Flutter** (Fases 18 a 21, Historias de Usuario **MOB0 a MOB6**). La aplicación se comunica exclusivamente con el **API Gateway** para autenticar al estudiante y operar los flujos académicos asignados.

---

## Tecnologías

- **Flutter** y **Dart** (SDK `^3.13.7`)
- **Material Design** (`uses-material-design: true`)
- **http (`^1.6.0`):** Cliente HTTP para peticiones REST hacia el API Gateway
- **flutter_secure_storage (`^11.2.0`):** Almacenamiento cifrado de tokens y sesión en el dispositivo
- **cupertino_icons (`^1.0.8`):** Iconografía complementaria
- **flutter_lints (`^6.0.0`):** Análisis estático y reglas de calidad de código

---

## Módulos y Funcionalidades (MOB0–MOB6)

### 1. MOB0 — Plantilla Base y Navegación (`MobileLayout`)
- Encabezado institucional reutilizable (`MetaULogo`) y barra de navegación inferior (`NavigationBar`) con las pestañas **Inicio**, **Mis cursos**, **Matrícula**, **Pagos** y **Perfil**.
- Tema institucional centralizado (`AppTheme`) y componentes transversales reutilizables (`PageHeader`, `SummaryCard`, `MessageCard`, `AppConfirmDialog`, `AppFeedback`).

### 2. MOB1 — Autenticación y Sesión Segura (`AuthGate`, `LoginScreen`)
- Inicio de sesión estudiantil con soporte para dominio configurable (`STUDENT_EMAIL_DOMAIN`, por defecto `cuc.cr`).
- Almacenamiento seguro de `access_token`, `refresh_token` y metadatos mínimos de sesión en `flutter_secure_storage`.
- Opción **Recordarme** (si está desactivada, no restaura la sesión al reiniciar la app), renovación automática de tokens en `GatewayClient` y cierre de sesión con eliminación de credenciales.

### 3. MOB2 — Inicio y Resumen (`HomeScreen`)
- Vista de bienvenida con accesos rápidos a **Prematrícula**, **Matrícula**, **Mis cursos** y **Pagos**.
- Tarjetas de resumen de estado (`SummaryCard`) con conteo de prematrículas activas, matrícula del período, cursos actuales y facturas/pagos pendientes.

### 4. MOB3 — Mi Expediente (`ProfileScreen`, `ExpedienteScreen`, `ExpedienteFormScreen`)
- Acceso desde la pestaña **Perfil** a **Mi expediente**, donde el estudiante consulta su ficha personal y actualiza teléfonos y dirección geográfica (provincia, cantón, distrito y señas).

### 5. MOB4 — Prematrícula (`EnrollmentScreen`, `PrematriculaScreen`)
- Carga de catálogo académico (periodos, carreras y cursos disponibles), selección de materias, observaciones y opción de notificación por correo electrónico.

### 6. MOB5 — Matrícula (`EnrollmentScreen`, `MatriculaScreen`)
- Consulta de cursos y grupos disponibles con horarios y cupos, y formalización de matrícula en el período correspondiente.

### 7. MOB6 — Mis Cursos y Detalle (`CoursesScreen`, `CourseDetailScreen`)
- Listado con buscador de cursos matriculados en el período actual, vista de detalle (código, nombre, grupo, profesor y horario) y registro de consulta en bitácora.

> **Nota sobre vistas base de plantilla:** La pestaña **Pagos** (`PaymentsScreen`) y los accesos de **Notas** e **Historial** dentro del detalle de curso utilizan actualmente vistas base de plantilla (`PlaceholderScreen` y `EnConstruccionScreen`).

---

## Estructura del Proyecto

```text
Frontend/AppMovil/
├── assets/
│   └── images/
│       └── logo.png                  # Logotipo institucional MetaU
├── lib/
│   ├── core/
│   │   ├── config/app_config.dart    # Resolución de API_BASE_URL y STUDENT_EMAIL_DOMAIN
│   │   ├── theme/app_theme.dart      # Paleta y estilos Material
│   │   └── widgets/                  # Diálogos, feedback y logotipo
│   ├── layout/mobile_layout.dart     # Plantilla principal con barra de navegación (MOB0)
│   ├── models/                       # Modelos de sesión, dashboard, cursos, matrícula y expediente
│   ├── screens/                      # Pantallas MOB1–MOB6 y vistas base
│   ├── services/                     # GatewayClient, AuthService y servicios por dominio
│   ├── widgets/                      # Tarjetas de resumen, encabezados y mensajes
│   └── main.dart                     # Punto de entrada de la aplicación
├── test/
│   └── widget_test.dart              # Pruebas base de la aplicación
└── pubspec.yaml                      # Dependencias y configuración de Flutter
```

---

## Configuración, Ejecución y Desarrollo

### 1. Requisitos previos
- **Flutter SDK** compatible con Dart `^3.13.7`.

### 2. Parámetros de compilación (`--dart-define`)
Proporcione la URL base del **API Gateway** como parámetro de compilación; no la almacene en el código:

```powershell
flutter run --dart-define="API_BASE_URL=https://<host>/<base-del-Gateway>"
```

El dominio estudiantil puede configurarse con `STUDENT_EMAIL_DOMAIN` (si se omite, utiliza `cuc.cr`):

```powershell
flutter run --dart-define="API_BASE_URL=https://<host>/<base-del-Gateway>" --dart-define=STUDENT_EMAIL_DOMAIN=cuc.cr
```

> **Reglas de configuración:** `API_BASE_URL` debe usar esquema `https`, no debe incluir rutas de endpoint ni parámetros/fragmentos, y la aplicación agrega automáticamente las rutas públicas del Gateway. No contiene URLs privadas ni credenciales en el código fuente.

### 3. Comandos de desarrollo

```powershell
flutter pub get
flutter analyze
flutter test
```

---

## Sesión y Seguridad

Los tokens y datos mínimos de sesión se guardan mediante `flutter_secure_storage`. Con **Recordarme** desactivado, la sesión no se restaura al iniciar nuevamente la aplicación; al cerrar sesión se eliminan siempre los datos guardados y se registra la auditoría correspondiente cuando aplica.

---

## Documentación Relacionada

| Recurso | Ubicación |
|---------|-----------|
| Documentación de la capa Frontend | [../README.md](../README.md) |
| Sitio Web Administrativo | [../SitioWeb/README.md](../SitioWeb/README.md) |
| Documentación general del proyecto | [../../README.md](../../README.md) |
| Documentación del API Gateway | [../../Backend/ApiGateway/README.md](../../Backend/ApiGateway/README.md) |
| Microservicios del Backend | [../../Backend/README.md](../../Backend/README.md) |
| Análisis, diseño y diagramas del sistema | [../../Documentacion/README.md](../../Documentacion/README.md) |
| Diagrama de Clases de la App Móvil | [../../Documentacion/Diagramas Generales/Clases/App Movil/DiagramaClases_AppMovil.drawio.png](../../Documentacion/Diagramas%20Generales/Clases/App%20Movil/DiagramaClases_AppMovil.drawio.png) |
| Diagrama de Casos de Uso de la App Móvil | [../../Documentacion/Diagramas Generales/Casos de Uso/Diagrama_Casos_Uso_AppMovil.drawio.png](../../Documentacion/Diagramas%20Generales/Casos%20de%20Uso/Diagrama_Casos_Uso_AppMovil.drawio.png) |
| Evidencias de pruebas técnicas | [../../Pruebas Tecnicas/README.md](../../Pruebas%20Tecnicas/README.md) |
