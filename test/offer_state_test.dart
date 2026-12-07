import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/utils/offer_state.dart';

/// التواريخ في الاختبار مثبتة عند ٧ ديسمبر ٢٠٢٦ الساعة ١٢ بالليل، عشان مايبقاش
/// الاختبار معتمد على الساعة الحقيقية.
void main() {
  final now = DateTime.utc(2026, 12, 7, 12);

  group('offerPhaseOf', () {
    test('منتهي: تاريخ النهاية عدّى', () {
      expect(
        offerPhaseOf(storedActive: true, endsAt: '2026-11-29T23:59:00Z', now: now),
        OfferPhase.ended,
      );
    });

    test('منتهي ومقفول: المنتهي بيكسب على الوقوف', () {
      expect(
        offerPhaseOf(storedActive: false, endsAt: '2026-11-29T00:00:00Z', now: now),
        OfferPhase.ended,
      );
    });

    test('لحظة النهاية نفسها بتتحسب منتهي', () {
      expect(
        offerPhaseOf(storedActive: true, endsAt: '2026-12-07T12:00:00Z', now: now),
        OfferPhase.ended,
      );
    });

    test('لسه مبدأش: تاريخ البداية في المستقبل', () {
      expect(
        offerPhaseOf(storedActive: true, startsAt: '2026-12-20T00:00:00Z', now: now),
        OfferPhase.upcoming,
      );
    });

    test('شغال: مفعّل والتواريخ سامحاه', () {
      expect(
        offerPhaseOf(
          storedActive: true,
          startsAt: '2026-12-01T00:00:00Z',
          endsAt: '2026-12-31T23:59:00Z',
          now: now,
        ),
        OfferPhase.running,
      );
    });

    test('بدون تواريخ: شغال لو مفعّل', () {
      expect(offerPhaseOf(storedActive: true, now: now), OfferPhase.running);
    });

    test('بدون تواريخ ومقفول: واقف', () {
      expect(offerPhaseOf(storedActive: false, now: now), OfferPhase.off);
    });

    test('العلم المخزّن مقفول: واقف حتى لو التواريخ سليمة', () {
      expect(
        offerPhaseOf(storedActive: false, endsAt: '2026-12-31T00:00:00Z', now: now),
        OfferPhase.off,
      );
    });

    test('نص فاضي أو null أو "null": مفيش تاريخ', () {
      expect(
        offerPhaseOf(storedActive: true, startsAt: '', endsAt: 'null', now: now),
        OfferPhase.running,
      );
    });
  });

  group('offerToggleEnabled', () {
    test('شغال أو واقف: التوجل بيتفتح', () {
      expect(offerToggleEnabled(OfferPhase.running), isTrue);
      expect(offerToggleEnabled(OfferPhase.off), isTrue);
    });

    test('منتهي أو لسه مبدأش: التوجل بيتقفل', () {
      expect(offerToggleEnabled(OfferPhase.ended), isFalse);
      expect(offerToggleEnabled(OfferPhase.upcoming), isFalse);
    });
  });
}
