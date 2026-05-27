import '../contracts/i_service_locator.dart';

/// Configuration for service locator initialization.
class ServiceLocatorConfig {
  /// Environment name (e.g., 'dev', 'staging', 'prod').
  final String environment;

  /// Whether to allow overriding existing registrations.
  final bool allowReassignment;

  /// Whether [ServiceLocatorImpl.get] should throw a friendly [StateError] when
  /// a dependency is missing.
  ///
  /// [IServiceLocator.tryGet] always returns `null` for unregistered types.
  final bool throwOnMissingDependency;

  const ServiceLocatorConfig({
    required this.environment,
    this.allowReassignment = false,
    this.throwOnMissingDependency = true,
  });

  /// Creates a config for development environment.
  const ServiceLocatorConfig.dev()
      : environment = 'dev',
        allowReassignment = true,
        throwOnMissingDependency = true;

  /// Creates a config for staging environment.
  const ServiceLocatorConfig.staging()
      : environment = 'staging',
        allowReassignment = false,
        throwOnMissingDependency = true;

  /// Creates a config for production environment.
  const ServiceLocatorConfig.prod()
      : environment = 'prod',
        allowReassignment = false,
        throwOnMissingDependency = true;
}
