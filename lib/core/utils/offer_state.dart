/// حالة العرض الفعلية (كوبون أو خصم): العلم المخزّن + التواريخ.
///
/// التوجل في القوايم كان بيقرا العلم المخزّن بس، فالعرض اللي تاريخه خلص كان
/// بيبان شغال. هنا بنحسب الحالة الحقيقية: شغال بس لو العلم مفعّل والتاريخ بدأ
/// ولسه مخلصش. العلم المخزّن نفسه ما بنلمسوش — التاجر هو اللي بيحدده.
enum OfferPhase { running, off, ended, upcoming }

DateTime? _at(String? iso) {
  final t = (iso ?? '').trim();
  if (t.isEmpty || t == 'null') return null;
  return DateTime.tryParse(t);
}

/// خلص؟ (فيه تاريخ نهاية وعدّى، أو إحنا في نفس لحظته)
bool offerEnded(String? endsAt, {DateTime? now}) {
  final e = _at(endsAt);
  if (e == null) return false;
  return !(now ?? DateTime.now()).isBefore(e);
}

/// لسه مبدأش؟ (فيه تاريخ بداية في المستقبل)
bool offerUpcoming(String? startsAt, {DateTime? now}) {
  final s = _at(startsAt);
  if (s == null) return false;
  return (now ?? DateTime.now()).isBefore(s);
}

/// الحالة الفعلية للعرض.
OfferPhase offerPhaseOf({
  required bool storedActive,
  String? startsAt,
  String? endsAt,
  DateTime? now,
}) {
  final n = now ?? DateTime.now();
  if (offerEnded(endsAt, now: n)) return OfferPhase.ended;
  if (offerUpcoming(startsAt, now: n)) return OfferPhase.upcoming;
  return storedActive ? OfferPhase.running : OfferPhase.off;
}

/// التوجل بيتفتح بس لما التبديل يبقى له معنى: شغال (يقدر يوقفه) أو واقف
/// بتواريخ سليمة (يقدر يشغّله). لو منتهي أو لسه مبدأش بيتقفل، والعلم المخزّن
/// يفضل زي ما التاجر سابه.
bool offerToggleEnabled(OfferPhase phase) =>
    phase == OfferPhase.running || phase == OfferPhase.off;
