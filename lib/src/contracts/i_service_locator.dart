/// Abstract interface for service locator pattern.
///
/// This interface decouples the application from the concrete implementation,
/// allowing for easy testing and potential swapping of DI containers.
abstract class IServiceLocator {
  /// Resolves and returns an instance of type [T].
  ///
  /// Throws an exception if the type is not registered or if the registered
  /// dependency cannot be created.
  ///
  /// Example:
  /// ```dart
  /// final router = serviceLocator.get<AppRouter>();
  /// ```
  T get<T extends Object>();

  /// Safely resolves and returns an instance of type [T].
  ///
  /// Returns `null` if the type is not registered instead of throwing.
  /// Exceptions from registered factories are still allowed to surface.
  ///
  /// Example:
  /// ```dart
  /// final router = serviceLocator.tryGet<AppRouter>();
  /// if (router != null) {
  ///   // Use router
  /// }
  /// ```
  T? tryGet<T extends Object>();

  /// Checks if a type [T] is registered in the service locator.
  ///
  /// Returns `true` if registered, `false` otherwise.
  ///
  /// Example:
  /// ```dart
  /// if (serviceLocator.isRegistered<AppRouter>()) {
  ///   final router = serviceLocator.get<AppRouter>();
  /// }
  /// ```
  bool isRegistered<T extends Object>();

  /// Registers a singleton instance of type [T].
  ///
  /// The same instance will be returned on every call to [get].
  ///
  /// Example:
  /// ```dart
  /// await serviceLocator.registerSingleton<StorageService>(storageService);
  /// ```
  Future<void> registerSingleton<T extends Object>(T instance);

  /// Registers a factory function for type [T].
  ///
  /// A new instance will be created on every call to [get].
  ///
  /// Example:
  /// ```dart
  /// await serviceLocator.registerFactory<ApiClient>(() => ApiClientImpl());
  /// ```
  Future<void> registerFactory<T extends Object>(T Function() factory);

  /// Registers a lazy singleton factory for type [T].
  ///
  /// The factory will be called once on first access, then the same
  /// instance will be returned on subsequent calls.
  ///
  /// Example:
  /// ```dart
  /// await serviceLocator.registerLazySingleton<AppRouter>(
  ///   () => AppRouter(tokenProvider, parameterValidator, navigationService, routeRequestObserver, routeConfiguration),
  /// );
  /// ```
  Future<void> registerLazySingleton<T extends Object>(T Function() factory);

  /// Resets the service locator, clearing all registrations.
  ///
  /// Use with caution - this will remove all registered dependencies.
  Future<void> reset();
}
