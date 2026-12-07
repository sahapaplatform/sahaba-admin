import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/merchant_money/domain/merchant_money.dart';

void main() {
  test('المبلغ لازم أكبر من صفر', () {
    expect(validatePaymentDraft(amount: '', reference: 'X1', paidAt: ''), contains('amount'));
    expect(validatePaymentDraft(amount: '0', reference: 'X1', paidAt: ''), contains('amount'));
    expect(validatePaymentDraft(amount: '-5', reference: 'X1', paidAt: ''), contains('amount'));
    expect(validatePaymentDraft(amount: '12.5', reference: 'X1', paidAt: ''), isEmpty);
  });

  test('المرجع إلزامي — مفيش حفظ من غير مرجع', () {
    expect(validatePaymentDraft(amount: '10', reference: '', paidAt: '')['reference'],
        kMoneyReferenceRequired);
    expect(validatePaymentDraft(amount: '10', reference: '   ', paidAt: '')['reference'],
        kMoneyReferenceRequired);
    expect(validatePaymentDraft(amount: '10', reference: 'a' * 121, paidAt: '')['reference'],
        kMoneyReferenceTooLong);
    expect(validatePaymentDraft(amount: '10', reference: 'TRX-1', paidAt: ''), isEmpty);
  });

  test('التاريخ لو اتكتب لازم يكون مفهوم', () {
    expect(validatePaymentDraft(amount: '10', reference: 'X', paidAt: 'كلام')['paidAt'],
        kMoneyDateInvalid);
    expect(validatePaymentDraft(amount: '10', reference: 'X', paidAt: '2026-12-07'), isEmpty);
  });

  test('الترحيل: مبلغ موجب + شهر بصيغة سنة-شهر', () {
    expect(validateCarryDraft(amount: '0', period: '2027-01'), contains('amount'));
    expect(validateCarryDraft(amount: '50', period: '2027-13'), contains('period'));
    expect(validateCarryDraft(amount: '50', period: '2027-1'), contains('period'));
    expect(validateCarryDraft(amount: '50', period: '2027-01'), isEmpty);
  });

  test('الاتجاه جاي من الزرار مش من خانة، وليه سهم واسم', () {
    expect(moneyDirectionLabel(kMoneyDirMerchantToSahaba), kMoneyDirToSahabaLabel);
    expect(moneyDirectionLabel(kMoneyDirSahabaToMerchant), kMoneyDirToMerchantLabel);
    expect(moneyDirectionArrow(kMoneyDirMerchantToSahaba), '←');
    expect(moneyDirectionArrow(kMoneyDirSahabaToMerchant), '→');
  });

  test('أكواد الـAPI بتتحول لرسايل عربية مفهومة', () {
    expect(moneyErrText(Exception('PAYMENT_REFERENCE_DUPLICATE')), kMoneyDuplicateReference);
    expect(moneyErrText(Exception('CARRY_ALREADY_EXISTS')), kMoneyCarryExists);
    expect(moneyErrText(Exception('PAYMENT_DIRECTION_REQUIRED')), kMoneyDirectionRequired);
  });

  test('طرق السداد هي نفس قايمة الـAPI بالظبط', () {
    expect(moneyMethods.keys.toList()..sort(),
        ['bank_transfer', 'cash_office', 'other', 'vodafone_cash']);
  });
}
