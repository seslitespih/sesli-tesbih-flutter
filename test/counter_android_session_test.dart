import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sesli_tesbih/screens/counter_screen.dart';
import 'package:sesli_tesbih/services/stt_locale.dart';

const _channel = 'plugin.csdcorp.com/speech_to_text';

/// A stand-in for the speech_to_text ANDROID plugin, modelled on
/// SpeechToTextPlugin.kt (7.4.0), so the counter screen can be driven through
/// the exact message sequence a phone produces:
///
///  • listen → "listening"; stop / cancel → "notListening" + "done…"
///  • a FINAL result does not end the plugin's "listening" state — the plugin
///    only reports that pauseFor (8 s) after the end of speech, while the real
///    recogniser is already finished;
///  • on Android 13+ without on-device recognition `locales` never answers;
///  • the plugin object is a process-wide singleton, so every counter screen
///    after the first one talks to the same instance.
class FakeAndroidSpeech {
  final List<Map<Object?, Object?>> listens = [];
  bool listening = false;
  bool hangLocales = false;
  List<String> locales = ['tr_TR:Türkçe', 'en_US:English'];

  Future<void> send(String method, Object? args) async {
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
      _channel,
      const StandardMethodCodec().encodeMethodCall(MethodCall(method, args)),
      (_) {},
    );
  }

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(_channel), (call) async {
      switch (call.method) {
        case 'initialize':
        case 'has_permission':
          return true;
        case 'locales':
          if (hangLocales) return Completer<List<String>>().future;
          return locales;
        case 'listen':
          if (listening) return false;
          listens.add(Map.of(call.arguments as Map));
          listening = true;
          scheduleMicrotask(() => send('notifyStatus', 'listening'));
          return true;
        case 'stop':
        case 'cancel':
          if (!listening) return false;
          listening = false;
          scheduleMicrotask(() async {
            await send('notifyStatus', 'notListening');
            await send('notifyStatus', 'doneNoResult');
          });
          return true;
      }
      return null;
    });
  }

  Future<void> result(String words, {bool isFinal = true, List<String> alts = const []}) =>
      send(
        'textRecognition',
        jsonEncode({
          'alternates': [
            {'recognizedWords': words, 'confidence': 0.9},
            for (final a in alts) {'recognizedWords': a, 'confidence': 0.5},
          ],
          'resultType': isFinal ? 2 : 0,
        }),
      );

  /// The recogniser gave up on its own (e.g. silence) — what the plugin sends.
  Future<void> sessionEnds() async {
    listening = false;
    await send('notifyStatus', 'notListening');
    await send('notifyStatus', 'done');
  }

  Future<void> error(String msg) async {
    await send('notifyError', jsonEncode({'errorMsg': msg, 'permanent': true}));
    if (listening) {
      listening = false;
      await send('notifyStatus', 'notListening');
      await send('notifyStatus', 'doneNoResult');
    }
  }

  String? lastLocale() => listens.isEmpty ? null : listens.last['localeId'] as String?;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fake = FakeAndroidSpeech();
  final nav = GlobalKey<NavigatorState>();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SttLocaleCache.reset();
    fake
      ..listens.clear()
      ..listening = false
      ..hangLocales = false
      ..install();
  });

  /// Pumps in small steps: the mic ring animates forever, so pumpAndSettle
  /// never returns.
  Future<void> wait(WidgetTester tester, int ms) async {
    for (var t = 0; t < ms; t += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openCounter(WidgetTester tester, {int dhikrId = 1}) async {
    nav.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => CounterScreen(dhikrId: dhikrId)));
    await wait(tester, 1500);
  }

  Future<void> closeCounter(WidgetTester tester) async {
    nav.currentState!.pop();
    // Let the plugin's own timers run out: its pauseFor timer (8 s; listen()
    // re-arms it without cancelling the previous one) and the final-result
    // timer (2 s) that stop() starts.
    await wait(tester, 12000);
  }

  Future<void> boot(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        navigatorKey: nav, home: const Scaffold(body: Text('home'))));
  }

  testWidgets('a counter opened a second time still renews the mic',
      (tester) async {
    await boot(tester);
    await openCounter(tester);
    expect(fake.listens, hasLength(1));
    await closeCounter(tester);

    // Second visit in the same app process — the usual way people use the
    // app (back to the list, pick a dhikr). The plugin is a singleton whose
    // initialize() kept the FIRST screen's status callbacks.
    await openCounter(tester);
    expect(find.text('Listening...'), findsOneWidget,
        reason: 'status line stuck on "Starting..."');
    final before = fake.listens.length;
    await fake.sessionEnds();
    await wait(tester, 1500);
    expect(fake.listens.length, greaterThan(before),
        reason: 'mic never re-opened after the session ended');
    await closeCounter(tester);
  });

  testWidgets('Android: mic re-opens right after a final result',
      (tester) async {
    await boot(tester);
    await openCounter(tester);
    final before = fake.listens.length;
    await fake.result('sübhanallah');
    await wait(tester, 800);
    expect(find.text('1'), findsOneWidget);
    expect(fake.listens.length, greaterThan(before),
        reason: 'recogniser is finished after its final result; waiting for '
            'the plugin\'s 8 s pause timer left the mic deaf');
    // …and the next rep is heard
    await fake.result('sübhanallah');
    await wait(tester, 800);
    expect(find.text('2'), findsOneWidget);
    await closeCounter(tester);
  });

  testWidgets('a locales() call that never answers does not block listening',
      (tester) async {
    fake.hangLocales = true;
    await boot(tester);
    await openCounter(tester);
    await wait(tester, 3000);
    expect(fake.listens, isNotEmpty,
        reason: 'counter hung on "Starting..." waiting for locales()');
    expect(fake.lastLocale(), 'tr-TR');
    await closeCounter(tester);
  });

  testWidgets('a recogniser that rejects the language gets another one',
      (tester) async {
    await boot(tester);
    await openCounter(tester);
    final first = fake.lastLocale();
    await fake.error('error_language_not_supported');
    await wait(tester, 1500);
    expect(fake.lastLocale(), isNot(first));
    await closeCounter(tester);
  });

  testWidgets('Android final: a lower-ranked alternate can carry the dhikr',
      (tester) async {
    await boot(tester);
    await openCounter(tester);
    await fake.result('so behind', alts: ['subhan allah']);
    await wait(tester, 800);
    expect(find.text('1'), findsOneWidget);
    await closeCounter(tester);
  });
}
