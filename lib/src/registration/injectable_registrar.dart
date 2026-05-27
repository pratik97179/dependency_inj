import 'package:get_it/get_it.dart';

import '../implementations/service_locator_impl.dart';

/// Handles registration of dependencies using injectable code generation.
class InjectableRegistrar {
  final ServiceLocatorImpl _serviceLocator;

  InjectableRegistrar(this._serviceLocator);

  /// Gets the GetIt instance for injectable integration.
  /// This is used internally by the injectable code generation.
  GetIt get getIt => _serviceLocator.getIt;
}
