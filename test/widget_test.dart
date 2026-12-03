import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:doomscroll_blocker/main.dart';
import 'package:doomscroll_blocker/src/models/block_settings.dart';
import 'package:doomscroll_blocker/src/models/service_status.dart';
import 'package:doomscroll_blocker/src/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const controlChannel = MethodChannel('com.doomscroll.blocker/control');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(controlChannel, (MethodCall call) async {
      switch (call.method) {
        case 'getStatus':
          return <String, dynamic>{
            'serviceEnabled': false,
            'settings': const BlockSettings().toMap(),
            'accessibilityEnabled': false,
            'overlayEnabled': false,
            'usageStatsEnabled': false,
            'notificationsEnabled': false,
          };
        case 'updateSettings':
        case 'enableService':
        case 'disableService':
          return true;
        default:
          return false;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(controlChannel, null);
  });

  test('BlockSettings equality and serialization include maxReelsBeforeBlock', () {
    const a = BlockSettings(maxReelsBeforeBlock: 5);
    const b = BlockSettings(maxReelsBeforeBlock: 15);
    expect(a == b, isFalse);
    expect(BlockSettings.fromMap(a.toMap()), equals(a));
  });

  test('ServiceStatus.fromMap parses nested settings and notificationsEnabled', () {
    final status = ServiceStatus.fromMap({
      'serviceEnabled': true,
      'settings': {
        'blockReels': true,
        'blockForYou': false,
        'blockChatReels': true,
        'blockYouTube': false,
        'maxReelsBeforeBlock': 7,
      },
      'accessibilityEnabled': true,
      'overlayEnabled': true,
      'usageStatsEnabled': true,
      'notificationsEnabled': true,
    });

    expect(status.serviceEnabled, isTrue);
    expect(status.allPermissionsGranted, isTrue);
    expect(status.settings.blockForYou, isFalse);
    expect(status.settings.blockYouTube, isFalse);
    expect(status.settings.maxReelsBeforeBlock, equals(7));
  });

  testWidgets('DoomscrollBlockerApp renders all tabs cleanly at 360x760 without overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const DoomscrollBlockerApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Shield'), findsWidgets);
    expect(find.text('Apps'), findsOneWidget);
    expect(find.text('Setup'), findsOneWidget);

    await tester.tap(find.text('Apps'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Instagram'), findsOneWidget);

    await tester.tap(find.text('Setup'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Verify All Permissions'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
