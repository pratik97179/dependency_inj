/// Internal service locator architecture module.
///
/// Provides an app-owned dependency boundary around GetIt with:
/// - Abstract interface layer for testability
/// - Environment-aware configuration (dev/staging/prod)
/// - Integration with injectable code generation
/// - Type-safe dependency resolution
/// - Support for singleton, factory, and lazy singleton patterns
///
/// This module is intended for internal application architecture, not as a
/// general-purpose public replacement for GetIt.
///
/// ## Basic Usage
///
/// ```dart
/// import 'package:service_locator/service_locator.dart';
///
/// void main() async {
///   // Initialize service locator
///   await initializeServiceLocator('dev');
///
///   // Use throughout app
///   final router = ServiceLocator.instance.get<AppRouter>();
///   final storage = ServiceLocator.instance.get<StorageService>();
/// }
/// ```
///
/// ## Advanced Usage
///
/// ```dart
/// // Custom configuration
/// final config = ServiceLocatorConfig(
///   environment: 'dev',
///   allowReassignment: true,
/// );
///
/// await initializeServiceLocatorWithConfig(config);
///
/// // Register dependencies manually
/// await ServiceLocator.instance.registerSingleton<StorageService>(storageService);
///
/// // Safe resolution
/// final router = ServiceLocator.instance.tryGet<AppRouter>();
/// if (router != null) {
///   // Use router
/// }
/// ```
library;

export 'src/contracts/i_service_locator.dart';
export 'src/implementations/service_locator_config.dart';
export 'src/implementations/service_locator_impl.dart';
export 'src/registration/dependency_registrar.dart';
export 'src/registration/injectable_registrar.dart';
export 'src/service_locator_singleton.dart';
