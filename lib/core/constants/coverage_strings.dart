// نصوص شاشة مناطق التشغيل بعد ما بقت مفتاحين (2026-12-09):
// المحافظة مفتاح كبير، وكل حي جواها مفتاح لوحده.

const kCoverageTip = 'المحافظة هي المفتاح الكبير: لو مقفولة، مفيش توصيل في أي حي جواها. والحي ليه مفتاح لوحده جوه المحافظة المفتوحة. القفل بيمنع التوصيل بس — الاستلام من الفرع بيفضل شغال، والمتجر بيظهر للعميل مكتوب عليه «استلام بس».';
const kCoverageGovClosedHint = 'المحافظة مقفولة — كل أحيائها بلا توصيل لحد ما تفتحها، والاستلام شغال زي ما هو.';
const kCoverageGovOpened = 'المحافظة اتفتحت';
const kCoverageGovClosedMsg = 'المحافظة اتقفلت — التوصيل واقف في كل أحيائها';
const kCoverageAreaOpened = 'الحي اتفتح';
const kCoverageAreaClosedMsg = 'الحي اتقفل — التوصيل واقف فيه، والاستلام شغال';
const kCoverageAreaGovClosed = 'مقفولة مع المحافظة';
const kCoveragePickupOnly = 'استلام بس';

/// تحذير الحي اللي من غير مضلع: التوصيل جواه مقفول بصمت لأن التغطية بتدور على
/// أحياء ليها polygon بس — فبنقولها صريح بدل ما «0 كورنر» تعدي كأنها معلومة عادية.
const kCoverageNoPolygon = 'بدون مضلع — التوصيل مقفول جوه الحي ده لحد ما ترسمه على الخريطة';

/// نفس التحذير جوه فورم الحي، جنب الخريطة.
const kZoneNoPolygonWarn = 'مفيش مضلع على الخريطة — الحي ده مش هيتحسب في التغطية والتوصيل جواه هيبقى مقفول.';
const kCoverageNoGovernorates = 'مفيش محافظات';
const kCoverageNoAreas = 'مفيش أحياء على المحافظة دي لسه.';
const kCoverageStores = 'متجر ظاهر';

// ملخص المحافظة (٩ ديسمبر ٢٠٢٦): الـAPI لسه مش بيرجّع ملخص، فالشاشة بتحسبه من
// الأحياء اللي معاها. لو الحقول وصلت من السيرفر، هي اللي تتحسب — هي المرجع.
const kCoverageAreasNoPolygon = 'أحياء من غير مضلع';
const kCoverageAreasClosed = 'أحياء مقفولة';
const kCoverageReadyYes = 'جاهزة للتوصيل';
const kCoverageReadyNo = 'مش جاهزة للتوصيل';
const kCoverageDerivedNote = 'محسوبة من الأحياء';
const kCoverageEditPolygon = 'ارسم مضلع الحي';
