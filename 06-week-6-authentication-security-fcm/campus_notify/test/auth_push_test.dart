import 'package:campus_notify/core/app_config.dart';
import 'package:campus_notify/data/token_store.dart';
import 'package:campus_notify/providers/auth_provider.dart';
import 'package:campus_notify/routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class InMemoryTokenStore implements TokenStore {
  String? access;
  String? refresh;

  @override
  Future<void> save({required String access, required String refresh}) async {
    this.access = access;
    this.refresh = refresh;
  }

  @override
  Future<String?> readAccess() async => access;

  @override
  Future<String?> readRefresh() async => refresh;

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
  }
}

ProviderContainer makeContainer(InMemoryTokenStore store) {
  final container = ProviderContainer(
    overrides: [tokenStoreProvider.overrideWithValue(store)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('routeFromMessage', () {
    test('handles empty and slash-less routes', () {
      expect(routeFromMessage({}), '/');
      expect(routeFromMessage({'route': 'announcement/3'}), '/announcement/3');
      expect(routeFromMessage({'route': '/announcement/3'}), '/announcement/3');
    });

    test('rejects routes outside the allowed list (SEC-004)', () {
      const rejected = [
        '/login',
        '//evil.example.com',
        '/announcement/abc',
        '/announcement/3/extra',
        '/announcement/3?x=1',
        '/announcement/',
        '/announcement/1234567890',
        'https://evil.example.com',
      ];
      for (final route in rejected) {
        expect(routeFromMessage({'route': route}), '/', reason: route);
      }
    });
  });

  group('auth session', () {
    test('no stored token -> logged out', () async {
      final container = makeContainer(InMemoryTokenStore());
      expect(await container.read(authStateProvider.future), isFalse);
    });

    test('stored token -> logged in', () async {
      final store = InMemoryTokenStore()..access = 'mock-access';
      final container = makeContainer(store);
      expect(await container.read(authStateProvider.future), isTrue);
    });

    test('successful login stores both tokens', () async {
      final store = InMemoryTokenStore();
      final container = makeContainer(store);
      await container.read(authStateProvider.future);

      await container
          .read(authStateProvider.notifier)
          .login('tester@example.com', '123456');

      expect(container.read(authStateProvider).value, isTrue);
      expect(store.access, isNotNull);
      expect(store.refresh, isNotNull);
    });

    test('failed login stores nothing', () async {
      final store = InMemoryTokenStore();
      final container = makeContainer(store);
      await container.read(authStateProvider.future);

      await container
          .read(authStateProvider.notifier)
          .login('not-an-email', '1');

      expect(container.read(authStateProvider).hasError, isTrue);
      expect(store.access, isNull);
      expect(store.refresh, isNull);
    });

    test('logout clears tokens and ends the session', () async {
      final store = InMemoryTokenStore()
        ..access = 'mock-access'
        ..refresh = 'mock-refresh';
      final container = makeContainer(store);
      expect(await container.read(authStateProvider.future), isTrue);

      await container.read(authStateProvider.notifier).logout();

      expect(store.access, isNull);
      expect(store.refresh, isNull);
      expect(await container.read(authStateProvider.future), isFalse);
    });
  });

  test('default API base URL uses HTTPS (SEC-003)', () {
    expect(apiBaseUrl, startsWith('https://'));
  });
}
