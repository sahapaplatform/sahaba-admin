/// اللي بيحصل لما تدوس على عنوان قسم في القائمة الجانبية.
enum NavGroupTap { openAndGo, collapse }

/// قسم فيه شاشة واحدة: عنوانه بيروح للشاشة على طول (مش قسم أصلًا).
/// قسم مقفول: الضغطة تفتحه **وتنقل** لأول شاشة جواه — قبل كده كانت بتفتح بس،
/// فالعنوان كان بيبان زرار ميت (وكيل المراجعة ضغط «المالية» ٥ مرات والـURL
/// فضل /restaurants وسجّل إن العنصر مش بيفتح حاجة).
/// قسم مفتوح وانت جوّاه: مينفعش يتقفل وانت جواه (شاشات الفلوس كانت بتختفي)،
/// فالضغطة بتنقلك لأول شاشة فيه.
/// قسم مفتوح ومش هو اللي انت جوّاه: الضغطة بتقفله زي الأول.
NavGroupTap navGroupTap({
  required int routeCount,
  required bool collapsed,
  required bool activeInside,
}) {
  if (routeCount == 1 || collapsed || activeInside) return NavGroupTap.openAndGo;
  return NavGroupTap.collapse;
}
