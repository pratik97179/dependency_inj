# Service Locator Architecture Module

An internal Flutter/Dart dependency-location module that wraps `GetIt` behind an
application-owned abstraction.

This project is intentionally small and use-case driven. It is not meant to be a
general-purpose replacement for `GetIt` or a package published for public use.
Its purpose is to show how an app can keep dependency access consistent,
testable, and decoupled from a concrete DI container.

## Why This Exists

Using `GetIt.instance` directly across an application is convenient, but it also
spreads infrastructure knowledge through feature code. Over time, that can make
tests harder to isolate and make it more expensive to replace or reshape the
dependency layer.

This module keeps that dependency boundary in one place:

- application code depends on `IServiceLocator`
- `ServiceLocatorImpl` adapts that contract to `GetIt`
- environment behavior is expressed through `ServiceLocatorConfig`
- manual registration and injectable integration are coordinated through
  registrar classes

## What It Demonstrates

- A service locator contract owned by the application
- Singleton, factory, and lazy singleton dependency lifetimes
- Environment-aware configuration for dev, staging, and production
- Controlled reassignment behavior for test and development flows
- Optional lookup through `tryGet<T>()` for unregistered dependencies
- Async reset and reassignment handling for dependency disposal
- A small integration layer for injectable-generated registrations

## Architecture

```text
Application / Feature Code
        |
        v
IServiceLocator
        |
        v
ServiceLocatorImpl
        |
        v
GetIt
```

The important design choice is that feature code does not need to know that
`GetIt` is the backing container.

## Usage

### Initialize

```dart
import 'package:service_locator/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeServiceLocator('dev');

  runApp(const MyApp());
}
```

### Register Dependencies

```dart
await ServiceLocator.instance.registerSingleton<StorageService>(
  storageService,
);

await ServiceLocator.instance.registerFactory<ApiClient>(
  () => ApiClientImpl(),
);

await ServiceLocator.instance.registerLazySingleton<AppRouter>(
  () => AppRouter(
    tokenProvider,
    parameterValidator,
    navigationService,
    routeRequestObserver,
    routeConfiguration,
  ),
);
```

### Resolve Dependencies

```dart
final router = ServiceLocator.instance.get<AppRouter>();

final storage = ServiceLocator.instance.tryGet<StorageService>();
if (storage != null) {
  await storage.initialize();
}

if (ServiceLocator.instance.isRegistered<ApiClient>()) {
  final apiClient = ServiceLocator.instance.get<ApiClient>();
}
```

`tryGet<T>()` returns `null` only when a type is not registered. If a registered
factory throws while creating the object, that exception is allowed to surface so
construction bugs are not hidden.

### Environment Configuration

```dart
await initializeServiceLocator('dev');
await initializeServiceLocator('staging');
await initializeServiceLocator('prod');
```

Or use a custom configuration:

```dart
const config = ServiceLocatorConfig(
  environment: 'qa',
  allowReassignment: true,
  throwOnMissingDependency: true,
);

await initializeServiceLocatorWithConfig(config);
```

By default, development allows reassignment so tests and local flows can replace
dependencies. Staging and production reject duplicate registrations.

## Injectable Integration

The module exposes the underlying `GetIt` instance through
`InjectableRegistrar`, keeping code generation integration explicit while still
keeping regular application code behind `IServiceLocator`.

```dart
final registrar = DependencyRegistrar(
  serviceLocator: ServiceLocator.instance as ServiceLocatorImpl,
);

final getIt = registrar.injectableRegistrar.getIt;
// Pass getIt to injectable-generated configuration.
```

## Testing

The contract is easy to mock because feature code can depend on
`IServiceLocator` instead of `GetIt`.

```dart
class MockServiceLocator implements IServiceLocator {
  final Map<Type, Object> _singletons = {};
  final Map<Type, Object Function()> _factories = {};

  @override
  T get<T extends Object>() {
    if (_singletons.containsKey(T)) {
      return _singletons[T] as T;
    }

    final factory = _factories[T];
    if (factory != null) {
      return factory() as T;
    }

    throw StateError('Type $T is not registered.');
  }

  @override
  T? tryGet<T extends Object>() {
    if (!isRegistered<T>()) {
      return null;
    }
    return get<T>();
  }

  @override
  bool isRegistered<T extends Object>() {
    return _singletons.containsKey(T) || _factories.containsKey(T);
  }

  @override
  Future<void> registerSingleton<T extends Object>(T instance) async {
    _singletons[T] = instance;
    _factories.remove(T);
  }

  @override
  Future<void> registerFactory<T extends Object>(T Function() factory) async {
    _factories[T] = factory;
    _singletons.remove(T);
  }

  @override
  Future<void> registerLazySingleton<T extends Object>(
    T Function() factory,
  ) async {
    _factories[T] = () {
      final instance = factory();
      _singletons[T] = instance;
      _factories.remove(T);
      return instance;
    };
  }

  @override
  Future<void> reset() async {
    _singletons.clear();
    _factories.clear();
  }
}
```

Run checks with:

```sh
dart analyze
flutter test
```

## Scope

This module is designed as an internal architecture component for a Flutter
application. It intentionally avoids broad public-package features such as named
instances, scopes, async factories, and advanced lifecycle hooks unless the
application needs them.

The goal is not to replace a DI framework. The goal is to show how to build a
small, app-specific dependency boundary around one.
