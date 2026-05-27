import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:service_locator/service_locator.dart';

class TestService {
  TestService(this.value);

  final String value;
}

ServiceLocatorImpl createLocator({
  ServiceLocatorConfig config = const ServiceLocatorConfig.dev(),
}) {
  return ServiceLocatorImpl(
    getIt: GetIt.asNewInstance(),
    config: config,
  );
}

void main() {
  group('ServiceLocatorImpl', () {
    test('resolves registered singleton instances', () async {
      final locator = createLocator();
      final service = TestService('singleton');

      await locator.registerSingleton<TestService>(service);

      expect(locator.get<TestService>(), same(service));
      expect(locator.tryGet<TestService>(), same(service));
      expect(locator.isRegistered<TestService>(), isTrue);
    });

    test('resolves a new factory instance on every request', () async {
      final locator = createLocator();

      await locator.registerFactory<TestService>(
        () => TestService('factory'),
      );

      final first = locator.get<TestService>();
      final second = locator.get<TestService>();

      expect(first, isNot(same(second)));
    });

    test('resolves the same lazy singleton after first creation', () async {
      final locator = createLocator();

      await locator.registerLazySingleton<TestService>(
        () => TestService('lazy'),
      );

      expect(locator.get<TestService>(), same(locator.get<TestService>()));
    });

    test('returns null from tryGet when type is not registered', () {
      final locator = createLocator();

      expect(locator.tryGet<TestService>(), isNull);
    });

    test('does not hide factory exceptions behind tryGet nulls', () async {
      final locator = createLocator();

      await locator.registerFactory<TestService>(
        () => throw StateError('factory failed'),
      );

      expect(() => locator.tryGet<TestService>(), throwsStateError);
    });

    test('does not wrap registered factory exceptions from get', () async {
      final locator = createLocator();

      await locator.registerFactory<TestService>(
        () => throw StateError('factory failed'),
      );

      expect(() => locator.get<TestService>(), throwsStateError);
    });

    test('throws a friendly error when get resolves an unregistered type', () {
      final locator = createLocator();

      expect(
        () => locator.get<TestService>(),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('Type TestService is not registered'),
          ),
        ),
      );
    });

    test('prevents duplicate registrations when reassignment is disabled', () async {
      final locator = createLocator(
        config: const ServiceLocatorConfig.prod(),
      );

      await locator.registerSingleton<TestService>(TestService('first'));

      expect(
        () => locator.registerSingleton<TestService>(TestService('second')),
        throwsStateError,
      );
    });

    test('allows duplicate registrations when reassignment is enabled', () async {
      final locator = createLocator();

      await locator.registerSingleton<TestService>(TestService('first'));
      await locator.registerSingleton<TestService>(TestService('second'));

      expect(locator.get<TestService>().value, 'second');
    });

    test('reset clears all registrations', () async {
      final locator = createLocator();

      await locator.registerSingleton<TestService>(TestService('service'));
      await locator.reset();

      expect(locator.isRegistered<TestService>(), isFalse);
    });
  });
}
