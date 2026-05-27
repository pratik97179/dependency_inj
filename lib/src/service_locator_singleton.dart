import 'package:get_it/get_it.dart';
import 'package:meta/meta.dart';

import 'contracts/i_service_locator.dart';
import 'implementations/service_locator_config.dart';
import 'implementations/service_locator_impl.dart';

/// Global service locator singleton instance.
///
/// This provides a convenient way to access the service locator throughout
/// the application without passing it as a parameter.
class ServiceLocator {
  static IServiceLocator? _instance;

  /// Gets the singleton instance of the service locator.
  ///
  /// Throws [StateError] if the service locator has not been initialized.
  ///
  /// Example:
  /// ```dart
  /// final router = ServiceLocator.instance.get<AppRouter>();
  /// ```
  static IServiceLocator get instance {
    if (_instance == null) {
      throw StateError(
        'ServiceLocator has not been initialized. '
        'Call initializeServiceLocator() before accessing ServiceLocator.instance.',
      );
    }
    return _instance!;
  }

  /// Internal method to set the instance.
  /// This is called by the initialization functions.
  @internal
  static void setInstance(IServiceLocator instance) {
    _instance = instance;
  }

  /// Checks if the service locator has been initialized.
  static bool get isInitialized => _instance != null;

  /// Resets the service locator instance.
  /// Use with caution - this will clear all registrations.
  static Future<void> reset() async {
    await _instance?.reset();
    _instance = null;
  }
}

/// Initializes the service locator with the specified environment.
///
/// [environment] should be one of: 'dev', 'staging', or 'prod'.
///
/// This function:
/// 1. Creates a GetIt instance
/// 2. Configures the service locator based on environment
/// 3. Sets up the singleton instance
///
/// Example:
/// ```dart
/// void main() async {
///   await initializeServiceLocator('dev');
///   // Now you can use ServiceLocator.instance
/// }
/// ```
Future<void> initializeServiceLocator(String environment) async {
  final config = _getConfigForEnvironment(environment);
  final getIt = GetIt.instance;
  final serviceLocator = ServiceLocatorImpl(getIt: getIt, config: config);
  ServiceLocator.setInstance(serviceLocator);
}

/// Initializes the service locator with a custom configuration.
///
/// [config] provides full control over the service locator configuration.
///
/// Example:
/// ```dart
/// final config = ServiceLocatorConfig(
///   environment: 'dev',
///   allowReassignment: true,
/// );
/// await initializeServiceLocatorWithConfig(config);
/// ```
Future<void> initializeServiceLocatorWithConfig(ServiceLocatorConfig config) async {
  final getIt = GetIt.instance;
  final serviceLocator = ServiceLocatorImpl(getIt: getIt, config: config);
  ServiceLocator.setInstance(serviceLocator);
}

/// Gets the appropriate configuration for an environment.
ServiceLocatorConfig _getConfigForEnvironment(String environment) {
  switch (environment.toLowerCase()) {
    case 'dev':
    case 'development':
      return const ServiceLocatorConfig.dev();
    case 'staging':
      return const ServiceLocatorConfig.staging();
    case 'prod':
    case 'production':
      return const ServiceLocatorConfig.prod();
    default:
      return ServiceLocatorConfig(environment: environment);
  }
}
