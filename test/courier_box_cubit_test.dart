import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/orders/state/courier_box_cubit.dart';

/// الويدجت نفسه بيجيب بياناته من الـAPI (مش من الكونستركتور)، فمينفعش له golden
/// من غير شبكة. بنغطى منطق الحالة هنا بدل كده.
CourierBoxCubit _build() {
  final c = CourierBoxCubit('order-1');
  // طلب البيانات الأول بيروح للشبكة؛ فى الاختبار بنمسك الخطأ عشان ميبقاش unhandled.
  c.state.future.catchError((Object _) => null);
  return c;
}

void main() {
  blocTest<CourierBoxCubit, CourierBoxState>('فتح وقفل خريطة المندوب',
      build: _build,
      act: (c) => c.toggleMap(),
      expect: () => [isA<CourierBoxState>().having((s) => s.showMap, 'showMap', true)]);

  blocTest<CourierBoxCubit, CourierBoxState>('تأكيد السحب وتراجعه',
      build: _build,
      act: (c) async {
        c.startRemove();
        c.cancelRemove();
      },
      expect: () => [
        isA<CourierBoxState>().having((s) => s.confirmRemove, 'confirmRemove', true),
        isA<CourierBoxState>().having((s) => s.confirmRemove, 'confirmRemove', false),
      ]);

  blocTest<CourierBoxCubit, CourierBoxState>('تأكيد إعادة الأكواد وتراجعه',
      build: _build,
      act: (c) async {
        c.startCodes();
        c.cancelCodes();
      },
      expect: () => [
        isA<CourierBoxState>().having((s) => s.confirmCodes, 'confirmCodes', true),
        isA<CourierBoxState>().having((s) => s.confirmCodes, 'confirmCodes', false),
      ]);

  blocTest<CourierBoxCubit, CourierBoxState>('اختيار مندوب من القائمة',
      build: _build,
      act: (c) => c.setPick('c-9'),
      expect: () => [isA<CourierBoxState>().having((s) => s.pick, 'pick', 'c-9')]);
}
