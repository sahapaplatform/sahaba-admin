import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/reports/presentation/reports_page.dart';

/// حماية انحدار لصفحة التقارير (صفحة الهبوط) — نفس فكرة باقى الـgoldens.
class _FakeHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeHttpClient();
}

class _FakeHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
  @override
  Duration? connectionTimeout;
  @override
  int? maxConnectionsPerHost;
  @override
  String? userAgent;
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => throw const SocketException('offline');
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => throw const SocketException('offline');
  @override
  void close({bool force = false}) {}
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final f in ['Cairo-Regular.ttf', 'Cairo-SemiBold.ttf', 'Cairo-Bold.ttf']) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('صفحة التقارير — الشكل ثابت', (tester) async {
    HttpOverrides.global = _FakeHttpOverrides();
    await _loadFonts();
    await tester.binding.setSurfaceSize(const Size(900, 1400));
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: ReportsPage()),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    while (tester.takeException() != null) {}
    await tester.pump(const Duration(milliseconds: 300));
    while (tester.takeException() != null) {}
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reports_page.png'));
  });
}
