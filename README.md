# Demo App - Gestión de Usuarios

📱 **Descarga APK para Android e instalación:**  
[Descargar aquí](https://drive.google.com/file/d/1aCjrlhzc7hFICvY_PSkxeQxOYy8v965t/view?usp=sharing)

---

Aplicación Flutter que consume una API pública de usuarios, permite guardarlos localmente y realizar operaciones CRUD sobre los datos guardados.

## Descripción

Esta aplicación demuestra el uso de:
- **BLoC/Cubit** para gestión de estado
- **Hive** para persistencia local
- **go_router** para navegación con rutas nombradas
- **http** para consumo de API REST
- Arquitectura limpia y código modular

## Características

- ✅ Consulta y muestra usuarios desde la API de JSONPlaceholder
- ✅ Búsqueda en tiempo real de usuarios
- ✅ Guardado local de usuarios con nombre personalizado
- ✅ Operaciones CRUD completas sobre usuarios guardados
- ✅ Interfaz responsive y moderna
- ✅ Manejo de estados (loading, success, error)
- ✅ Navegación con rutas nombradas

## Requisitos

- Flutter SDK >= 3.6.1
- Dart SDK >= 3.6.1

## Instalación

1. Clona el repositorio o navega al directorio del proyecto:
```bash
cd demo_app
```

2. Instala las dependencias:
```bash
flutter pub get
```

3. Ejecuta la aplicación:
```bash
flutter run
```

## Estructura del Proyecto

```
lib/
├── cubits/              # Gestión de estado con Cubit
│   ├── api_cubit.dart   # Cubit para operaciones de API
│   └── preference_cubit.dart  # Cubit para CRUD local
├── models/              # Modelos de datos
│   ├── user_model.dart  # Modelo de usuario de la API
│   └── saved_user_model.dart  # Modelo de usuario guardado
├── routes/              # Configuración de rutas
│   └── app_router.dart  # Definición de rutas con go_router
├── screens/             # Pantallas de la aplicación
│   ├── api_list_screen.dart      # Lista de usuarios de la API
│   ├── prefs_list_screen.dart    # Lista de usuarios guardados
│   ├── prefs_new_screen.dart     # Crear nuevo usuario guardado
│   └── prefs_detail_screen.dart  # Detalle de usuario guardado
├── services/            # Servicios
│   ├── api_service.dart  # Servicio para consumo de API
│   └── hive_service.dart  # Servicio para persistencia local
├── widgets/             # Widgets reutilizables
│   ├── error_widget.dart
│   ├── loading_widget.dart
│   └── user_list_item.dart
└── main.dart            # Punto de entrada de la aplicación
```

## Rutas de Navegación

- `/api-list` - Listado de usuarios desde la API
- `/prefs` - Listado de usuarios guardados localmente
- `/prefs/new` - Crear nuevo usuario guardado
- `/prefs/:id` - Detalle de un usuario guardado específico

## Funcionalidades

### 1. Listado de Usuarios de la API (`/api-list`)
- Muestra todos los usuarios obtenidos de la API
- Búsqueda en tiempo real por nombre, username o email
- Indicador de carga mientras se obtienen los datos
- Manejo de errores con opción de reintentar

### 2. Crear Nuevo Usuario (`/prefs/new`)
- Selector para elegir un usuario de la API
- Campo de texto para nombre personalizado
- Botones "Guardar" y "Cancelar"

### 3. Lista de Usuarios Guardados (`/prefs`)
- Lista todos los usuarios guardados localmente
- Muestra nombre personalizado y email
- Opción de eliminar cada usuario
- Navegación al detalle al tocar un elemento

### 4. Detalle de Usuario (`/prefs/:id`)
- Muestra toda la información del usuario
- Botones "Eliminar" y "Volver"
- Diseño responsive con tarjetas informativas

## Tecnologías Utilizadas

- **flutter_bloc**: Gestión de estado con patrón BLoC/Cubit
- **hive**: Base de datos local NoSQL
- **go_router**: Navegación declarativa con rutas nombradas
- **http**: Cliente HTTP para consumo de API
- **equatable**: Comparación de estados

## API Utilizada

La aplicación consume la API pública de [JSONPlaceholder](https://jsonplaceholder.typicode.com/users) para obtener datos de usuarios de ejemplo.

## Buenas Prácticas Implementadas

- ✅ Código limpio y modular
- ✅ Funciones cortas y descriptivas
- ✅ Null Safety en todo el proyecto
- ✅ Separación de responsabilidades
- ✅ Manejo adecuado de errores
- ✅ Estados bien definidos (loading, success, error)
- ✅ UI responsive y adaptable

## Autor

Desarrollado como demostración de arquitectura Flutter con BLoC, persistencia local y consumo de API.
