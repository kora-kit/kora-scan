import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/features/lock/data/lock_providers.dart';
import 'package:brick_scan/features/lock/data/memory_lock.dart';
import 'package:brick_scan/features/lock/domain/app_lock.dart';
import 'package:brick_scan/features/lock/presentation/lock_controller.dart';
import 'package:brick_scan/features/lock/presentation/lock_gate.dart';
import 'package:brick_scan/features/lock/presentation/lock_settings.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();
const _secret = 'Lease 2026';

class _Fixture {
  new({bool on = false, LockDelay delay = LockDelay.atOnce, bool set = true})
    : store = MemoryLockStore((on: on, delay: delay)),
      auth = MemoryDeviceAuth(set: set);

  final MemoryLockStore store;
  final MemoryDeviceAuth auth;
  final shield = MemoryScreenShield();
  final shortcut = MemoryScanShortcut();
  DateTime now = DateTime.utc(2026, 12, 9, 10);

  Future<void> pump(
    WidgetTester tester, {
    Widget home = const BrickScaffold(body: Text(_secret)),
    bool stressed = false,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lockStoreProvider.overrideWithValue(store),
          deviceAuthProvider.overrideWithValue(auth),
          screenShieldProvider.overrideWithValue(shield),
          scanShortcutProvider.overrideWithValue(shortcut),
          clockProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp(
          theme: stressed ? BrickTheme.dark() : BrickTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) {
            final gate = LockGate(child: child!);
            if (!stressed) return gate;
            return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: gate,
              ),
            );
          },
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> _leaveFor(
  WidgetTester tester,
  _Fixture fixture,
  Duration away,
) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  await tester.pump();
  expect(find.text(_secret), findsNothing);
  fixture.now = fixture.now.add(away);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('with the lock off, documents show at launch', (tester) async {
    final fixture = _Fixture();
    await fixture.pump(tester);
    expect(find.text(_secret), findsOneWidget);
    expect(fixture.auth.asked, isEmpty);
    expect(fixture.shield.hidden, isFalse);
    expect(fixture.shortcut.title, _l10n.captureScan);
  });

  testWidgets('with the lock on, nothing shows until the device agrees', (
    tester,
  ) async {
    final fixture = _Fixture(on: true)..auth.accepts = false;
    await fixture.pump(tester, stressed: true);
    expect(tester.takeException(), isNull);
    expect(find.text(_secret), findsNothing);
    expect(find.text(_l10n.lockRefused), findsOneWidget);
    expect(fixture.shield.hidden, isTrue);
    expect(fixture.store.choice.on, isTrue);

    fixture.auth.accepts = true;
    await tester.tap(find.text(_l10n.lockUnlock));
    await tester.pumpAndSettle();
    expect(find.text(_secret), findsOneWidget);
    expect(fixture.auth.asked, hasLength(2));
  });

  testWidgets('coming back locks again only after the chosen delay', (
    tester,
  ) async {
    final fixture = _Fixture(on: true, delay: LockDelay.oneMinute);
    await fixture.pump(tester);
    expect(find.text(_secret), findsOneWidget);

    await _leaveFor(tester, fixture, const Duration(seconds: 30));
    expect(find.text(_secret), findsOneWidget);
    expect(fixture.auth.asked, hasLength(1));

    fixture.auth.accepts = false;
    await _leaveFor(tester, fixture, const Duration(seconds: 61));
    expect(find.text(_secret), findsNothing);
    expect(find.text(_l10n.lockTitle), findsOneWidget);
  });

  testWidgets('turning the lock on asks the device first and is remembered', (
    tester,
  ) async {
    final fixture = _Fixture()..auth.accepts = false;
    await fixture.pump(tester, home: const BrickScaffold(body: LockSettings()));
    await tester.tap(find.text(_l10n.lockSetting));
    await tester.pumpAndSettle();
    expect(fixture.store.choice.on, isFalse);
    expect(find.text(_l10n.lockDelayAtOnce), findsNothing);

    fixture.auth.accepts = true;
    await tester.tap(find.text(_l10n.lockSetting));
    await tester.pumpAndSettle();
    expect(fixture.store.choice.on, isTrue);
    expect(fixture.shield.hidden, isTrue);
    await tester.tap(find.text(_l10n.lockDelayMinutes(5)));
    await tester.pumpAndSettle();
    expect(fixture.store.choice.delay, LockDelay.fiveMinutes);
  });

  testWidgets('a device without a passcode cannot turn the lock on', (
    tester,
  ) async {
    final fixture = _Fixture(on: true, set: false);
    await fixture.pump(tester, home: const BrickScaffold(body: LockSettings()));
    expect(find.text(_l10n.lockSettingUnavailable), findsOneWidget);
    await tester.tap(find.text(_l10n.lockSetting));
    await tester.pumpAndSettle();
    expect(fixture.auth.asked, isEmpty);
    expect(
      ProviderScope.containerOf(tester.element(find.byType(LockSettings)))
          .read(lockControllerProvider)
          .on,
      isFalse,
    );
  });
}
