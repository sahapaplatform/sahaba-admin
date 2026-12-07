import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/zones/state/zone_form_cubit.dart';

import 'zones_fakes.dart';

const _p1 = LatLng(31.20, 29.92);
const _p2 = LatLng(31.26, 29.99);
const _p3 = LatLng(31.15, 30.02);

void main() {
  test('منطقة جديدة: مفيش كورنرز ومفيش شكل مقفول', () {
    final c = ZoneFormCubit(repo: FakeZonesRepo());
    expect(c.state.points, isEmpty);
    expect(c.state.open, isTrue);
    expect(c.state.canClose, isFalse);
  });

  test('الضغط على الخريطة بيضيف كورنر، والتراجع بيمسح الأخير', () {
    final c = ZoneFormCubit(repo: FakeZonesRepo());
    c.addPoint(_p1);
    c.addPoint(_p2);
    expect(c.state.points, [_p1, _p2]);

    c.undo();
    expect(c.state.points, [_p1]);

    c.undo();
    expect(c.state.points, isEmpty);

    // تراجع على فاضى مابيعملش حاجة ومابيرميش
    c.undo();
    expect(c.state.points, isEmpty);
  });

  test('الشكل بيقفل عند 3 كورنرز، و«امسح الكل» بيرجّعه فاضى', () {
    final c = ZoneFormCubit(repo: FakeZonesRepo());
    c.addPoint(_p1);
    c.addPoint(_p2);
    expect(c.state.canClose, isFalse);

    c.addPoint(_p3);
    expect(c.state.canClose, isTrue);
    expect(c.state.points.length, 3);

    c.clear();
    expect(c.state.points, isEmpty);
    expect(c.state.canClose, isFalse);
  });

  test('السحب بيحرّك الكورنر نفسه من غير ما يغيّر الترتيب', () {
    final c = ZoneFormCubit(repo: FakeZonesRepo());
    c.addPoint(_p1);
    c.addPoint(_p2);
    c.addPoint(_p3);

    const moved = LatLng(31.30, 30.10);
    c.movePoint(1, moved);

    expect(c.state.points, [_p1, moved, _p3]);
    expect(c.state.canClose, isTrue);

    // فهرس بره المدى مابيعملش حاجة ومابيرميش
    c.movePoint(9, moved);
    c.movePoint(-1, moved);
    expect(c.state.points, [_p1, moved, _p3]);
  });

  test('الحفظ بيرفض اسم فاضى', () async {
    final repo = FakeZonesRepo();
    final c = ZoneFormCubit(repo: repo);
    c.addPoint(_p1);
    c.addPoint(_p2);
    c.addPoint(_p3);

    final res = await c.save('   ');

    expect(res, (kZoneNameRequired, true));
    expect(repo.calls.where((x) => x.startsWith('save')), isEmpty);
  });

  test('الحفظ بيرفض أقل من 3 كورنرز', () async {
    final repo = FakeZonesRepo();
    final c = ZoneFormCubit(repo: repo);
    c.addPoint(_p1);
    c.addPoint(_p2);

    final res = await c.save('منطقة ناقصة');

    expect(res, (kZoneNeed3, true));
    expect(repo.calls.where((x) => x.startsWith('save')), isEmpty);
  });

  test('الحفظ بيبعت المضلع بترتيب الكورنرز و is_open', () async {
    final repo = FakeZonesRepo();
    final c = ZoneFormCubit(repo: repo);
    c.addPoint(_p1);
    c.addPoint(_p2);
    c.addPoint(_p3);
    c.setOpen(false);

    final res = await c.save('  الإسكندرية  ');

    expect(res, (kSaved, false));
    expect(c.body('الإسكندرية'), {
      'name_ar': 'الإسكندرية',
      'polygon': [
        [31.20, 29.92],
        [31.26, 29.99],
        [31.15, 30.02],
      ],
      'is_open': false,
    });
    final save = repo.calls.firstWhere((x) => x.startsWith('save'));
    expect(save, startsWith('save new'));
    expect(save, contains('[31.2, 29.92]'));
    expect(save, contains('is_open: false'));
    expect(repo.calls, contains('clear'));
    expect(c.state.busy, isFalse);
  });

  test('تعديل منطقة موجودة: بيقرا المضلع منها وبيبعت الـid', () async {
    final repo = FakeZonesRepo();
    final c = ZoneFormCubit(zoneId: 'z1', zone: kZonesSample[0], repo: repo);

    expect(c.state.points.length, 3);
    expect(c.state.points.first, const LatLng(31.20, 29.92));
    expect(c.state.open, isTrue);

    final res = await c.save('الإسكندرية');

    expect(res, (kSaved, false));
    expect(repo.calls.firstWhere((x) => x.startsWith('save')), startsWith('save z1'));
  });

  test('فشل الحفظ بيرجّع رسالة خطأ ومابيقفلش الفورم', () async {
    final repo = FakeZonesRepo()..failWith = Exception('الخادم رفض');
    final c = ZoneFormCubit(repo: repo);
    c.addPoint(_p1);
    c.addPoint(_p2);
    c.addPoint(_p3);

    final res = await c.save('منطقة');

    expect(res?.$2, isTrue);
    expect(res?.$1.isNotEmpty, isTrue);
    expect(c.state.busy, isFalse);
  });
}
