import '../contracts/i_service_locator.dart';
import '../implementations/service_locator_impl.dart';
import 'injectable_registrar.dart';

/// Orchestrates the registration of all dependencies.
///
/// This class coordinates between manual registrations and injectable
/// code-generated registrations.
class DependencyRegistrar {
  final ServiceLocatorImpl _serviceLocator;
  late final InjectableRegistrar _injectableRegistrar;

  DependencyRegistrar({required ServiceLocatorImpl serviceLocator})
      : _serviceLocator = serviceLocator,
        _injectableRegistrar = InjectableRegistrar(serviceLocator);

  /// Gets the service locator instance.
  IServiceLocator get serviceLocator => _serviceLocator;

  /// Gets the injectable registrar for code generation integration.
  InjectableRegistrar get injectableRegistrar => _injectableRegistrar;

  /// Registers a singleton instance.
  Future<void> registerSingleton<T extends Object>(T instance) async {
    await _serviceLocator.registerSingleton<T>(instance);
  }

  /// Registers a factory function.
  Future<void> registerFactory<T extends Object>(T Function() factory) async {
    await _serviceLocator.registerFactory<T>(factory);
  }

  /// Registers a lazy singleton factory.
  Future<void> registerLazySingleton<T extends Object>(T Function() factory) async {
    await _serviceLocator.registerLazySingleton<T>(factory);
  }
}
