# MuéveteUIO

Navegación en transporte público para Quito: Metro, Trolebús, Ecovía, Metrobus-Q,
alimentadores y buses urbanos en una sola app, sin cuenta y con datos guardados solo en el teléfono.

Hecha en **Flutter + Dart** (Material Design 3), con Riverpod, go_router, MapLibre
y un `MethodChannel` hacia **Kotlin** para el Toast nativo de Android.

## Proyecto 01 — Interfaces (T.05 Mock-CRUD)

**Objetivo:** que un estudiante o trabajador de Quito sepa qué bus, trole o metro tomar,
a qué hora salir y cuánto pagará, y que pueda guardar sus lugares y viajes frecuentes.

🎬 **Video demo:** [`docs/proyecto01/MueveteUIO_demo.mp4`](docs/proyecto01/MueveteUIO_demo.mp4)

![Pantallas de MuéveteUIO](docs/proyecto01/collage.png)

### Cómo cumple la T.05

| Requisito | Dónde está en la app |
|---|---|
| **Read**: lista con imagen, título y subtítulo | *Líneas* (`ListView.builder`, ícono + nombre + horario), *Planificar* (lugares y viajes frecuentes), resultados de búsqueda |
| **Create**: FAB | *Planificar* → botón flotante **Nuevo viaje** y chips *Añadir universidad / trabajo / otro lugar* |
| **Update**: tocar el ítem | Tocar un viaje o el lápiz de un lugar abre el formulario en modo edición |
| Formulario con `TextField`, `TimePicker`, `Switch`, chips | *Nuevo lugar* y *Nuevo viaje frecuente* (hora de llegada, días, preferencia, aviso) |
| **Delete**: long press / botón destructivo → `showDialog` → Toast | Mantener presionado un viaje o lugar, o el ícono de basurero en *Editar viaje* |
| Toast nativo vía `MethodChannel` | [`MainActivity.kt`](android/app/src/main/kotlin/ec/edu/epn/movilidad_uio/MainActivity.kt) + [`native_toast.dart`](lib/core/platform/native_toast.dart) |

### Pantallas

| | | | |
|---|---|---|---|
| ![](docs/proyecto01/capturas/01_mapa.png) Mapa | ![](docs/proyecto01/capturas/02_buscar.png) Buscar | ![](docs/proyecto01/capturas/03_resultados.png) Resultados | ![](docs/proyecto01/capturas/04_itinerario.png) Itinerario |
| ![](docs/proyecto01/capturas/05_lineas_lista.png) Líneas | ![](docs/proyecto01/capturas/06_detalle_linea.png) Detalle de línea | ![](docs/proyecto01/capturas/07_planificar_lista.png) Planificar (Read) | ![](docs/proyecto01/capturas/08_form_lugar.png) Nuevo lugar (Create) |
| ![](docs/proyecto01/capturas/09_form_viaje.png) Nuevo viaje | ![](docs/proyecto01/capturas/10_time_picker.png) TimePicker | ![](docs/proyecto01/capturas/11_editar_viaje.png) Editar (Update) | ![](docs/proyecto01/capturas/12_dialogo_eliminar.png) Diálogo (Delete) |
| ![](docs/proyecto01/capturas/13_toast_nativo.png) Toast nativo | ![](docs/proyecto01/capturas/14_perfil.png) Perfil | | |

## Ejecutar

```bash
flutter pub get
flutter run            # o: flutter build apk --release
flutter test
```

`lib/firebase_options.dart` no se sube al repositorio (contiene la configuración de Firebase).
Para compilar, genéralo con `flutterfire configure`.

## Más documentación

- [Arquitectura](docs/ARCHITECTURE.md) · [Investigación](docs/RESEARCH.md) · [Diseño](DESIGN.md) · [Producto](PRODUCT.md)
