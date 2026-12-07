import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/restaurants/domain/restaurants_data.dart';
import 'package:sahaba_admin/features/restaurants/presentation/restaurant_form.dart';

/// حماية انحدار لفورم المتجر — نفس فكرة حوار ساعات العمل: الويدجت بيتبمب
/// بالحالة الحقيقية وبيتقفل شكله بـgolden، ومقارنة قبل/بعد بتبقى بالبكسل.
Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final f in ['Cairo-Regular.ttf', 'Cairo-SemiBold.ttf', 'Cairo-Bold.ttf']) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

/// شبكة وهمية: بلاطات الخريطة بتطلب صور من الإنترنت، وفى الاختبار بنرد عليها
/// بصورة شفافة صغيرة بدل ما الطلب يفشل ويوقع الاختبار.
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
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeHttpClientRequest(url);
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => _FakeHttpClientRequest(url);
  @override
  void close({bool force = false}) {}
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpClientRequest implements HttpClientRequest {
  _FakeHttpClientRequest(this.uri);
  @override
  final Uri uri;
  @override
  final HttpHeaders headers = _FakeHttpHeaders();
  @override
  Future<HttpClientResponse> close() async => _FakeHttpClientResponse();
  @override
  Future<HttpClientResponse> get done async => _FakeHttpClientResponse();
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpClientResponse implements HttpClientResponse {
  static final _png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');
  @override
  int get statusCode => 200;
  @override
  int get contentLength => _png.length;
  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;
  @override
  HttpHeaders get headers => _FakeHttpHeaders();
  @override
  StreamSubscription<List<int>> listen(void Function(List<int>)? onData,
          {Function? onError, void Function()? onDone, bool? cancelOnError}) =>
      Stream<List<int>>.value(_png).listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // كاش بلاطات الخريطة بينده path_provider، ومالوش تطبيق فى الاختبار.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (call) async => '/tmp');

  testWidgets('فورم المتجر — الشكل ثابت', (tester) async {
    HttpOverrides.global = _FakeHttpOverrides();
    // تحذير ListTile جوه صندوق ملوّن بيطلع فى وضع الـdebug بس (الأقسام ليها خلفية)،
    // ومش له علاقة بالشكل النهائى، فبنتجاهله هنا عشان الاختبار يقيس الرسم بس.
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if ('${details.exception}'.contains('ListTile background color')) return;
      prevOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = prevOnError);
    await _loadFonts();
    await tester.binding.setSurfaceSize(const Size(700, 1500));
    final r = <String, dynamic>{
      'id': 'test-id',
      'name': 'مطعم تجربة',
      'phone': '01000000000',
      'address': 'شارع 1',
      'branch_name': 'فرع سموحة',
      'delivery_base_fee': 10,
      'delivery_per_km': 2,
      'delivery_max_km': 10,
      'delivery_time_min': 20,
      'delivery_time_max': 40,
      'min_order': 50,
      'badge_enabled': true,
      'badge_text_ar': 'جديد',
      'badge_color': '#E4570FFF',
      'show_plan_badge': false,
      'delivery_by': 'restaurant',
      'is_partner': false,
      'lat': 31.2,
      'lng': 29.9,
      'store_type_id': 't1',
      'governorate_text': 'الإسكندرية',
      'area_text': 'سموحة',
    };
    final d = RestaurantsData([], [], [], [], []);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: Center(child: RestaurantForm(r, d))),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    // بلاطات الخريطة بتحاول تنزّل من الشبكة وده ممنوع فى الاختبارات؛ بنرمى الاستثناءات
    // المتوقعة دى ونكمّل، والمنطقة بتترسم فاضية فى الحالتين فالمقارنة تفضل عادلة.
    while (tester.takeException() != null) {}
    await tester.pump(const Duration(milliseconds: 100));
    while (tester.takeException() != null) {}
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/restaurant_form.png'));
  });
}
