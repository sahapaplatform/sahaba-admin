import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/config/config.dart';

/// 2026-12-09: الافتراضى لازم يفضل مشروع الإنتاج. الستيدج بيتحط من الـworkflow
/// بـ--dart-define وقت بناء قناة الـpreview بس، فلو حد غيّر الافتراضى بالغلط
/// الاختبار ده بيمسكه قبل أى نشر.
void main() {
  test('الافتراضى هو مشروع الإنتاج', () {
    expect(supaUrl, 'https://tarcvpgbkznnpsnyxuth.supabase.co');
    expect(apiBase, 'https://tarcvpgbkznnpsnyxuth.supabase.co/functions/v1/api');
    expect(merchantBase, 'https://tarcvpgbkznnpsnyxuth.supabase.co/functions/v1/merchant');
    expect(tilesBase, 'https://tarcvpgbkznnpsnyxuth.supabase.co/functions/v1/tiles');
    expect(tilesBase.contains('pwwixjkpgworyhprkakh'), isFalse);
    expect(anonKey, isNotEmpty);
    expect(supaUrl.contains('pwwixjkpgoryhprkakh'), isFalse);
  });
}
