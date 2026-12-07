import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/discounts/domain/discounts_repo.dart';
import 'package:sahaba_admin/features/discounts/state/discount_form_cubit.dart';

class _FakeRepo implements DiscountsRepo {
  int itemCalls = 0;
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => [];
  @override
  Future<List<Map<String, dynamic>>> list() async => [];
  @override
  Future<List<Map<String, dynamic>>> items(String restaurantId) async {
    itemCalls++;
    return [
      {'id': 'i1', 'name': 'برجر'},
      {'id': 'i2', 'name': 'بيتزا'},
    ];
  }

  @override
  Future<void> create(Map<String, dynamic> body) async {}
  @override
  Future<void> update(String id, Map<String, dynamic> body) async {}
  @override
  Future<void> remove(String id) async {}
  @override
  void clearCache() {}
}

DiscountFormInputs _in({
  String title = 'خصم',
  String value = '15',
  String labelAr = '',
  String labelEn = '',
  String bgHex = '',
  String fgHex = '',
  String minOrder = '',
  String maxDisc = '',
}) =>
    DiscountFormInputs(
      title: title,
      value: value,
      labelAr: labelAr,
      labelEn: labelEn,
      bgHex: bgHex,
      fgHex: fgHex,
      minOrder: minOrder,
      maxDisc: maxDisc,
    );

void main() {
  test('خصم جديد صحيح ⇒ مفيش خطأ والـbody مظبوط', () {
    final c = DiscountFormCubit(repo: _FakeRepo());
    expect(c.validate(_in()), isNull);
    final b = c.body(_in(title: ' خصم ', value: '15'));
    expect(b['discount_type'], 'percentage');
    expect(b['discount_value'], 15);
    expect(b['title'], 'خصم');
    expect(b['menu_item_ids'], isNull);
    expect(b['funded_by'], 'restaurant');
  });

  test('قيمة فاضية أو صفر ⇒ رسالة القيمة', () {
    final c = DiscountFormCubit(repo: _FakeRepo());
    expect(c.validate(_in(value: '')), kDiscountValueEmpty);
    expect(c.validate(_in(value: '0')), kDiscountValueEmpty);
  });

  test('نسبة أكبر من ٩٩ ⇒ رسالة النسبة', () {
    final c = DiscountFormCubit(repo: _FakeRepo());
    expect(c.validate(_in(value: '120')), kPercentRangeInvalid);
    c.setType('fixed_amount');
    expect(c.validate(_in(value: '120')), isNull);
  });

  test('نهاية قبل البداية ⇒ رسالة الترتيب', () {
    final c = DiscountFormCubit(repo: _FakeRepo());
    c.setStarts(DateTime(2026, 12, 10));
    c.setEnds(DateTime(2026, 12, 1));
    expect(c.validate(_in()), kEndAfterStart);
  });

  test('متجر بدون منتجات مختارة ⇒ رسالة المنتجات', () async {
    final c = DiscountFormCubit(repo: _FakeRepo());
    c.setRid('r1');
    c.setWholeMenu(false);
    expect(c.validate(_in()), kDiscountProductsRequired);
    c.toggleItem('i1');
    expect(c.validate(_in()), isNull);
    expect(c.body(_in())['menu_item_ids'], 'i1');
  });

  test('لون البادج الغلط ⇒ رسالة اللون', () {
    final c = DiscountFormCubit(repo: _FakeRepo());
    expect(c.validate(_in(bgHex: 'red')), isNotNull);
  });

  test('اختيار متجر + منتجات مختارة ⇒ تحميل منتجات المتجر مرة واحدة', () async {
    final repo = _FakeRepo();
    final c = DiscountFormCubit(repo: repo, restaurantId: 'r1');
    c.setWholeMenu(false);
    await Future<void>.delayed(Duration.zero);
    expect(c.state.items.length, 2);
    expect(c.state.itemsFor, 'r1');
    c.setWholeMenu(false);
    await Future<void>.delayed(Duration.zero);
    expect(repo.itemCalls, 1);
    expect(c.state.shownItems.length, 2);
  });
}
