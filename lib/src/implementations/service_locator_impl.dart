import 'package:get_it/get_it.dart';
import 'package:meta/meta.dart';

import '../contracts/i_service_locator.dart';
import 'service_locator_config.dart';

/// GetIt-based implementation of [IServiceLocator].
///
/// This implementation wraps GetIt to provide the service locator interface
/// while maintaining compatibility with the injectable package.
class ServiceLocatorImpl implements IServiceLocator {
  final GetIt _getIt;
  final ServiceLocatorConfig _config;

  /// Creates a new [ServiceLocatorImpl] instance.
  ///
  /// [getIt] is the GetIt instance to wrap.
  /// [config] provides configuration options.
  ServiceLocatorImpl({required GetIt getIt, required ServiceLocatorConfig config})
      : _getIt = getIt,
        _config = config;

  @override
  T get<T extends Object>() {
    if (_config.throwOnMissingDependency && !_getIt.isRegistered<T>()) {
      throw StateError(
        'ServiceLocator: Type ${T.toString()} is not registered. '
        'Make sure to register it before accessing.',
      );
    }

    return _getIt.get<T>();
  }

  @override
  T? tryGet<T extends Object>() {
    if (!_getIt.isRegistered<T>()) {
      return null;
    }
    return _getIt.get<T>();
  }

  @override
  bool isRegistered<T extends Object>() {
    return _getIt.isRegistered<T>();
  }

  @override
  Future<void> registerSingleton<T extends Object>(T instance) async {
    await _unregisterExistingIfAllowed<T>();
    _getIt.registerSingleton<T>(instance);
  }

  @override
  Future<void> registerFactory<T extends Object>(T Function() factory) async {
    await _unregisterExistingIfAllowed<T>();
    _getIt.registerFactory<T>(factory);
  }

  @override
  Future<void> registerLazySingleton<T extends Object>(T Function() factory) async {
    await _unregisterExistingIfAllowed<T>();
    _getIt.registerLazySingleton<T>(factory);
  }

  @override
  Future<void> reset() async {
    await _getIt.reset();
  }

  Future<void> _unregisterExistingIfAllowed<T extends Object>() async {
    if (!_getIt.isRegistered<T>()) {
      return;
    }

    if (!_config.allowReassignment) {
      throw StateError(
        'ServiceLocator: Type ${T.toString()} is already registered. '
        'Set allowReassignment to true in config to override.',
      );
    }

    await _getIt.unregister<T>();
  }

  /// Gets the underlying GetIt instance.
  ///
  /// This is exposed for integration with injectable code generation.
  @internal
  GetIt get getIt => _getIt;

  /// Gets the current configuration.
  ServiceLocatorConfig get config => _config;
}
