const orderStatuses = [
  'new',
  'confirmed',
  'preparing',
  'ready',
  'out_for_delivery',
  'delivered',
  'cancelled',
];

const statusAr = {
  'new': 'جديد',
  'confirmed': 'تم التأكيد',
  'preparing': 'جاري التحضير',
  'ready': 'جاهز',
  'out_for_delivery': 'في الطريق',
  'delivered': 'تم التسليم',
  'cancelled': 'ملغي',
};

const payMethodAr = {'cash': 'كاش', 'card': 'كارت', 'wallet': 'محفظة'};
const payStatusAr = {
  'paid': 'مدفوع',
  'pending': 'في الانتظار',
  'unpaid': 'غير مدفوع',
  'failed': 'فشل',
  'refunded': 'مسترد',
};


// Blocked phone numbers (a restaurant can stop a number from ordering).
const blockPhoneTitle = 'حظر الرقم';
const blockPhoneBtn = 'حظر الرقم من الطلب عند المتجر';
const unblockPhoneBtn = 'فك الحظر';
const blockedPhonesTitle = 'الأرقام المحظورة';
const blockedPhonesEmpty = 'مفيش أرقام محظورة';
const blockPhoneConfirm = 'الرقم ده مش هيقدر يطلب من المتجر ده تاني. تكمل؟';
const phoneBlockedDone = 'الرقم اتحظر';
const phoneUnblockedDone = 'الحظر اتفك';
const blockedBadge = 'محظور';

// ===== app =====
const kNavCourierPay = 'أجر المندوب';
const kNavCourierPerformance = 'أداء المناديب';
const kNavModifiers = 'إضافات المنتج';
const kNavGroupAdmin = 'الإدارة';
const kNavGroupSettings = 'الإعدادات';
const kNavGroupAds = 'الإعلانات';
const kNavRefunds = 'الاستردادات';
const kNavGroupOps = 'التشغيل';
const kNavStoreTypes = 'التصنيفات الرئيسية';
const kNavFoodCategories = 'التصنيفات الفرعية';
const kNavReports = 'التقارير';
const kNavDiscounts = 'الخصومات';
const kNavPlans = 'الخطط والاشتراكات';
const kNavGroupHome = 'الرئيسية';
const kNavOrders = 'الطلبات';
const kNavGroupOffers = 'العروض';
const kNavCoupons = 'الكوبونات';
const kNavGroupMoney = 'المالية';
const kNavRestaurants = 'المتاجر';
const kNavCouriers = 'المناديب';
const kNavGroupProducts = 'المنتجات';
const kSessionExpired = 'انتهت الجلسة، سجّل الدخول من جديد';
const kNavCustomerFees = 'رسوم العميل';
const kNavAudit = 'سجل العمليات';
const kAppName = 'سحابة';
const kNavCourierStuck = 'طلبات محتاجة تدخل';
const kNavOverview = 'نظرة عامة';

// ===== features/shell =====
const kShellMfa = 'التحقق بخطوتين';
const kLogout = 'خروج';

// ===== features/overview =====
const kOverviewLatestOrders = 'آخر الطلبات';
const kOverviewLatestOrdersTip = 'أحدث 8 طلبات على المنصة بالحالة والإجمالي. كروت الطلبات فوق بتوديك لشاشة الطلبات كاملة.';
const kOverviewTodayOrdersTip = 'إجمالي طلبات النهارده (ما عدا الملغي) — رقم تشغيلي سريع. الأرقام المالية المعتمدة في شاشة التقارير المالية.';
const kOverviewTodayRevenue = 'إيراد النهارده';
const kOverviewExpiringSubs = 'اشتراكات قربت تخلص أو منتهية';
const kOverviewExpiringSubsTip = 'المتاجر اللي اشتراكها خلص أو فاضل عليه 30 يوم أو أقل — جدد قبل ما المتجر يقفل استقبال الطلبات.';
const kOverviewActiveStoresTip = 'المتاجر اللي حالتها شغالة دلوقتي من إجمالي المتاجر المسجلة.';
const kRefresh = 'تحديث';
const kOverviewTodayOrders = 'طلبات النهارده';
const kOverviewNewOrders = 'طلبات جديدة';
const kOverviewNewOrdersTip = 'طلبات لسه مستنية المتجر يقبلها. دوس للذهاب لشاشة الطلبات.';
const kOverviewSubsHealthy = 'كل الاشتراكات سليمة';
const kOverviewTodayOrdersAllTip = 'كل طلبات النهارده بكل حالاتها. دوس للذهاب لشاشة الطلبات.';
const kOverviewActiveStores = 'متاجر شغالة';
const kOverviewNoSubscription = 'مفيش اشتراك';
const kNoOrders = 'مفيش طلبات';

// ===== features/payments =====
const kPayCustomerChangedMethod = 'العميل غيّر وسيلة الدفع';
const kPayCustomerCancelled = 'العميل لغى الدفع';
const kAll = 'الكل';
const kPayTimeout = 'انتهت مهلة الدفع (30 دقيقة)';
const kPaymentsLog = 'سجل المدفوعات';
const kPayFailed = 'فاشلة';
const kPayRefunded = 'مستردة';
const kPayPending = 'معلّقة';
const kPayEmpty = 'مفيش مدفوعات إلكترونية';
const kPayEmptyStatus = 'مفيش مدفوعات بالحالة دي';
const kPaySuccess = 'ناجحة';
const kPayStatusesTip = 'ناجحة = الفلوس اتقبضت. فاشلة = محاولة الدفع ما تمتش والعميل مش متخصم منه. معلّقة = لسه في انتظار الدفع وبتتلغي تلقائيا بعد 30 دقيقة. مستردة = المبلغ رجع للعميل على نفس وسيلة الدفع.';

// ===== features/audit =====
const kAuditActorAdmin = 'أدمن';
const kAdd = 'إضافة';
const kAuditActionCancel = 'إلغاء';
const kAuditActionStop = 'إيقاف';
const kAuditEntitySubscription = 'اشتراك';
const kAuditEmpty = 'السجل فاضي';
const kAuditActorCustomer = 'العميل';
const kAuditActorSystem = 'النظام';
const kAuditEntityCategory = 'تصنيف';
const kAuditEntityStoreType = 'تصنيف رئيسي';
const kAuditEntityStoreCategory = 'تصنيف لمتجر';
const kAuditEntityStoreApp = 'تطبيق المتجر';
const kEdit = 'تعديل';
const kAuditActionActivate = 'تفعيل';
const kDelete = 'حذف';
const kAuditEntityLedger = 'حركة حساب';
const kAuditEntityDiscount = 'خصم';
const kAuditEntityPlan = 'خطة';
const kAuditActionLink = 'ربط';
const kAuditEntityOrder = 'طلب';
const kAuditActionUnlink = 'فك ربط';
const kAuditEntityProductCategory = 'قسم منتجات';
const kAuditEntityCoupon = 'كوبون';
const kAuditEntityStore = 'متجر';
const kAuditEntityModifierGroup = 'مجموعة إضافات';
const kAuditEntityProduct = 'منتج';

// ===== features/modifiers =====
const kModSearchHint = 'ابحث باسم المجموعة أو الإضافة';
const kSaved = 'اتحفظ';
const kDeletedF = 'اتمسحت';
const kPickStore = 'اختار متجر';
const kModLinkTip = 'اربط المجموعة بالصنف من صفحة المنتجات (تعديل الصنف).';
const kModGroupNameHint = 'اسم المجموعة (مثلاً: إضافات)';
const kModGroupNameEmpty = 'اكتب اسم المجموعة';
const kName = 'الاسم';
const kModNamePriceRequired = 'الاسم والسعر مطلوبين';
const kSortOrder = 'الترتيب';
const kModExtraPrice = 'السعر الإضافي (ج.م)';
const kModEditModifier = 'تعديل الإضافة';
const kModEditGroup = 'تعديل المجموعة';
const kModGroup = 'مجموعة';
const kModNewGroup = 'مجموعة إضافات جديدة';
const kClear = 'مسح';
const kModEmptyModifiers = 'مفيش إضافات';
const kModEmptyGroups = 'مفيش مجموعات إضافات';

// ===== features/settings =====
const kSettingsAddGovernorate = 'إضافة محافظة';
const kSettingsSaved = 'اتحفظت الإعدادات';
const kSettingsSupportPhoneTip = 'الرقم اللي زر "تواصل مع الدعم" في تطبيق المندوب بيفتحه على واتساب. اكتبه بكود الدولة وأرقام بس. سيبه فاضي عشان تخفي الزر.';
const kGovernorate = 'المحافظة';
const kSettingsOfferSecondsLabel = 'المدة بالثواني (30 - 900)';
const kSettingsOfferSecondsTip = 'المندوب بيشوف العرض ويرنّ عليه المدة دي بالثواني (180 = 3 دقايق). لو ما قبلش أو ما ردش، العرض بيروح للمندوب اللي بعده.';
const kPercentLabelFull = 'النسبة %';
const kSettingsGatewayFeeTip = 'النسبة + المبلغ الثابت اللي بيتحملها المتجر على كل طلب إلكتروني (كارت أو محفظة) بيتسلّم، وبتتسجل على حسابه كبند «رسوم بوابة الدفع». دي مش دخل سحابة ولا بتتضاف على العميل. الافتراضي هنا بيتطبق على أي متجر ملهوش إعداد خاص في فورمه، وإعداد المتجر بيغلب. القيمة بتتطبق على الطلبات اللي بتتسلّم بعد الحفظ، مفيش تحصيل رجعي.';
const kSettingsCustomerFeeTip = 'بتتضاف للعميل في الـ checkout على كل طلب (أي طريقة دفع). دي دخل سحابة المباشر وملهاش أي علاقة بكشف حساب المتجر. بتتطبق على أي محافظة ملهاش رسوم خاصة تحت.';
const kSaving = 'بيحفظ...';
const kFixedEgp = 'ثابت (ج.م)';
const kSettingsSave = 'حفظ الإعدادات';
const kSettingsGatewayFeeInvalid = 'راجع أرقام رسم بوابة الدفع: لازم تكون قيم صحيحة 0 أو أكتر';
const kSettingsNumbersInvalid = 'راجع الأرقام: لازم تكون قيم صحيحة 0 أو أكتر';
const kSettingsCustomerFeeDefault = 'رسوم الخدمة على العميل (الافتراضي)';
const kSettingsGatewayFeeTitle = 'رسوم بوابة الدفع (على المتجر)';
const kSettingsPerGovernorateFees = 'رسوم مختلفة لمحافظات معينة';
const kSettingsSupportPhoneInvalid = 'رقم الدعم لازم أرقام بس مع كود الدولة (مثال 201151841722)';
const kSettingsCourierSupportPhone = 'رقم دعم المندوبين (واتساب)';
const kSettingsLocationIntervalInvalid = 'فترة إرسال موقع المندوب لازم تكون بين 15 و 300 ثانية';
const kSettingsLocationIntervalLabel = 'كل كام ثانية (15 - 300)';
const kSettingsGovernorateRowIncomplete = 'كمّل كل صف محافظة: المحافظة + النسبة + الثابت';
const kSettingsPerGovernorateTip = 'لو عايز رسوم العميل تختلف من محافظة للتانية (مثلاً الإسكندرية غير القاهرة). الرسوم بتتحدد بمحافظة المتجر اللي العميل بيطلب منه، وأي محافظة مش موجودة هنا بتاخد الافتراضي اللي فوق.';
const kFixedAmountEgp = 'مبلغ ثابت (ج.م)';
const kSettingsSupportPhoneHint = 'مثال: 201151841722';
const kSettingsOfferSecondsTitle = 'مدة عرض الطلب على المندوب';
const kSettingsOfferSecondsInvalid = 'مدة عرض الطلب لازم تكون بين 30 و 900 ثانية';
const kSettingsCourierLocationTitle = 'موقع المندوب (للأدمن بس)';
const kSettingsGovernorateDuplicate = 'نفس المحافظة متكررة في أكتر من صف';
const kSettingsCourierLocationTip = 'وهو معاه طلب، التطبيق بيبعت موقعه كل كام ثانية، وبيقف أول ما الطلب يتقفل. بتشوفه من «مكانه» في شاشة المناديب. مش بيظهر للعميل ولا للمتجر. كل ما قللت الرقم بطارية وداتا أكتر.';

// ===== features/coupons =====
const kCouponsMaxUses = 'أقصى عدد استخدامات (فاضي = مفتوح)';
const kCouponsMinOrder = 'أقل قيمة للطلب (ج.م)';
const kCouponsSearchHint = 'ابحث بالكود أو رقم المتجر';
const kDeleted = 'اتمسح';
const kPickDate = 'اختيار تاريخ';
const kCouponsCodeHint = 'الكود (مثلاً SAVE10)';
const kStore = 'المتجر';
const kNoExpiry = 'بدون تاريخ انتهاء';
const kCouponsEdit = 'تعديل الكوبون';
const kSave = 'حفظ';
const kCouponsInvalid = 'راجع البيانات: الكود، قيمة الخصم، المتجر';
const kCouponsValue = 'قيمة الخصم (ج.م)';
const kCouponsNew = 'كوبون جديد';
const kFixedAmount = 'مبلغ ثابت';
const kEnabled = 'مفعّل';
const kCouponsEmpty = 'مفيش كوبونات';
const kPercentLabel = 'نسبة %';
const kCouponsPercent = 'نسبة الخصم (1 - 100)';

// ===== features/store_types =====
const kStoreTypesTip = 'أول ما يبقى فيه أكتر من تصنيف مفعّل، شريط التصنيفات الرئيسية بيظهر في الرئيسية فوق الدواير';
const kRemove = 'إزالة';
const kActivated = 'اتفعّل';
const kDeactivated = 'اتقفل';
const kStoreTypeNameEn = 'اسم التصنيف الرئيسي بالإنجليزي (اختياري)';
const kStoreTypeNameAr = 'اسم التصنيف الرئيسي بالعربي (مطلوب)';
const kStoreTypeNameEmpty = 'اكتب اسم النوع بالعربي';
const kStoreTypesSortTip = 'الأصغر يظهر الأول في شريط التصنيفات الرئيسية عند العميل.';
const kStoreTypeNameHint = 'الاسم اللي هيظهر على الشريط للعميل (زي: مطاعم، ماركت، صيدلية، إلكترونيات، ملابس).';
const kSortMustBeNumber = 'الترتيب رقم';
const kStoreTypesIntroTip = 'التصنيف الرئيسي هو نوع المتجر (مطاعم، ماركت، صيدلية، إلكترونيات، ملابس...). كل متجر بيتحط تحت تصنيف رئيسي واحد من فورم المتجر، وكل تصنيف فرعي (برجر، بيتزا...) بيتبع تصنيف رئيسي واحد، فالمتجر مايختارش غير تصنيفات تصنيفه الرئيسي. في الرئيسية عند العميل الشريط بيظهر لما يبقى فيه أكتر من تصنيف رئيسي مفعّل، وبيعرض متاجر وتصنيفات التصنيف المختار بس. ';
const kImageTooLarge = 'الصورة أكبر من 20 ميجا';
const kColor = 'اللون';
const kStoreTypeDeleteConfirm = 'المسح نهائي. النوع مفيهوش متاجر ولا تصنيفات، فيتعمله مسح عادي.';
const kNotAnImage = 'الملف ده مش صورة نقراها. جرّب jpg أو png أو webp';
const kDeleteIt = 'امسح';
const kNameEnTip = 'بيظهر لما العميل بيستخدم الموقع بالإنجليزي. لو فاضي بيستخدم العربي.';
const kStoreTypeNew = 'تصنيف رئيسي جديد';
const kStoreTypeEdit = 'تعديل التصنيف الرئيسي';
const kChangeImage = 'تغيير الصورة';
const kUploadImage = 'رفع صورة';
const kStoreTypeImageTip = 'صورة الشريط في الرئيسية عند العميل. بتتضغط لوحدها قبل الرفع. اختيارية: لو مفيش صورة بيظهر حرف الاسم الأول في دايرة ملونة.';
const kStoreTypeEnabledTip = 'لو مقفول، التصنيف بيختفي من شريط الرئيسية عند العميل، من غير ما يتمسح ولا يفصل من المتاجر والتصنيفات.';
const kStoreTypeColorLabel = 'لون الشريط (اختياري)';
const kStoreTypeColorTip = 'لون خلفية الشريط وحرف الاسم لما ميكونش فيه صورة. كود hex زي #0F6944.';
const kStoreTypesNoneEnabled = 'مفيش أي نوع مفعّل';
const kStoreTypesEmpty = 'مفيش تصنيفات رئيسية لسه';
const kDisabled = 'مقفول';

// ===== features/menu =====
const kSizes = 'أحجام';
const kSizesPrices = 'أحجام / أسعار';
const kMenuSearchHint = 'ابحث باسم المنتج أو القسم';
const kSizeNameHint = 'اسم الحجم (مثلاً وسط)';
const kItemName = 'اسم الصنف';
const kSectionName = 'اسم القسم';
const kSizesAddedFromItem = 'الأحجام بتتضاف من الصنف نفسه بعد الحفظ.';
const kNameRequired = 'الاسم مطلوب';
const kSortHint = 'الترتيب (رقم أصغر يظهر الأول)';
const kPriceEgp = 'السعر (ج.م)';
const kSectionVisible = 'القسم ظاهر للزباين';
const kMenuPageTitle = 'المنتجات - أقسام المنتجات';
const kSizeEdit = 'تعديل الحجم';
const kItemEdit = 'تعديل الصنف';
const kSectionEdit = 'تعديل القسم';
const kSizeNew = 'حجم جديد';
const kMenuIntroTip = 'دي أقسام المنتجات جوه صفحة المتجر (زي: سندوتشات، مشروبات، حلويات) وبتظهر كشريط أقسام بيعمل سكرول للقسم. مش هي "التصنيفات" (برجر، بيتزا...) اللي بتظهر على الكارت وبتفلتر المتاجر في الرئيسية - دي بتتظبط من "التصنيفات" في القايمة الجانبية وبتتربط بالمتجر من فورم المتجر.';
const kSinglePrice = 'سعر واحد';
const kItemNew = 'صنف جديد';
const kSectionNew = 'قسم جديد';
const kAvailableForOrder = 'متاح للطلب';
const kModifierGroups = 'مجموعات الإضافات';
const kMenuEmptyItems = 'مفيش أصناف';
const kMenuEmptySections = 'مفيش أقسام لسه. ضيف قسم.';
const kDescriptionOptional = 'وصف (اختياري)';

// ===== features/food_categories =====
const kCategorySearchHint = 'ابحث بالاسم أو برقم متجر';
const kDisplayNameEn = 'اسم العرض بالإنجليزي (اختياري)';
const kDisplayNameAr = 'اسم العرض بالعربي (اختياري)';
const kInternalNameTip = 'اسم داخلي للأدمن بس، مش بيظهر للعميل في أي حتة. بيفرّق التصنيفات عن بعضها في القايمة دي.';
const kInternalNameEmpty = 'اكتب الاسم الداخلي';
const kCategoriesSortTip = 'الأصغر يظهر الأول في الكاروسيل وفي الشبكة.';
const kInternalNameLabel = 'الاسم الداخلي (مطلوب)';
const kDisplayNameTip = 'الاسم اللي بيتحكت تحت الدايرة عند العميل. سيبه فاضي لو عايز دايرة بصورة بس.';
const kCategoryStoreTypeTip = 'التصنيف الفرعي ده بيتبع تصنيف رئيسي واحد (مطاعم، ماركت، صيدلية...). ميتربطش بمتاجر من تصنيف رئيسي تاني، وبيظهر للعميل تحت شريط التصنيفات الرئيسية جوه التصنيف ده بس. التصنيفات الرئيسية بتتظبط من شاشة "التصنيفات الرئيسية".';
const kNoEndDate = 'بدون نهاية';
const kDisplayNameEnTip = 'بيظهر لما العميل بيستخدم التطبيق بالإنجليزي. لو فاضي بيستخدم العربي.';
const kParentCategoryLabel = 'تابع لتصنيف رئيسي؟ (اختياري)';
const kParentCategorySection = 'تابع للتصنيف الرئيسي';
const kEndAfterStart = 'تاريخ النهاية لازم يكون بعد البداية';
const kCategoryNew = 'تصنيف فرعي جديد';
const kCategoryEdit = 'تعديل التصنيف الفرعي';
const kCategoryScheduleTip = 'جدولة اختيارية: التصنيف يظهر من تاريخ البداية ويختفي بعد النهاية. سيبهم "مش محدد" = يظهر دايماً.';
const kAlways = 'دايماً';
const kCategoriesIntroTip = 'دي التصنيفات الفرعية: الدواير اللي بتظهر في الرئيسية عند العميل تحت شريط التصنيفات الرئيسية، وبتفلتر المتاجر (زي طلبات). مش هي أقسام المنتجات (مشروبات، سندوتشات...) جوه كل متجر - دي من شاشة "المنتجات". ربط المتاجر بالتصنيفات بيتعمل من فورم المتجر. كل تصنيف فرعي بيتبع تصنيف رئيسي واحد (مطاعم، ماركت، صيدلية...) من شاشة "التصنيفات الرئيسية"، والعميل بيشوف تصنيفات التصنيف اللي هو واقف عليه بس.';
const kCategoryImageTip = 'صورة الدايرة اللي بتظهر للعميل. بتترفع من الموبايل أو الكمبيوتر وبتتضغط لوحدها قبل الرفع. لازم صورة أو اسم عرض واحد على الأقل.';
const kAllTypes = 'كل الأنواع';
const kIndependentCategory = 'لا - تصنيف رئيسي مستقل';
const kCategoryNeedsImageOrName = 'لازم صورة أو اسم عرض (عربي أو إنجليزي) واحد على الأقل';
const kParentCategoryTip = 'لو التصنيف ده فرع من تصنيف أكبر، اختار الرئيسي هنا (زي "بيتزا" تابعة لـ "إيطالي"). سيبه "لا" لو ده تصنيف مستقل - وده الأغلب. التابع بيظهر في كاروسيل الرئيسية لوحده زي أي تصنيف، والربط ده للتنظيم بس.';
const kCategoryEnabledTip = 'لو مقفول، التصنيف بيختفي من الرئيسية فوراً من غير ما يتمسح ولا يفصل من المتاجر.';
const kCategoryColorLabel = 'لون الدايرة (اختياري)';
const kCategoryColorTip = 'لون خلفية الدايرة وحرف الاسم لما ميكونش فيه صورة. كود hex زي #0F6944.';
const kCategoriesEmpty = 'مفيش تصنيفات لسه';
const kFromNow = 'من الآن';
const kImageAltLabel = 'نص بديل للصورة (اختياري)';
const kImageAltTip = 'وصف الصورة اللي بيتقال لقارئ الشاشة أو لو الصورة متحملتش.';
const kStarts = 'يبدأ';
const kEnds = 'ينتهي';

// ===== features/restaurants =====
const kStoreMaxKmTip = 'أبعد من كده المتجر مش بيظهر للعميل ومش بيقدر يطلب منه توصيل. المسافة بالخط المستقيم.';
const kStoreDeactivateConfirm = 'أجهزة الاستقبال المفتوحة دلوقتي هتفضل شغالة لحد ما تتعاد تفعيلها. تكمل؟';
const kArchive = 'أرشفة';
const kStoreMaxKmLabel = 'أقصى مسافة توصيل (كم)';
const kStoreMaxKmInvalid = 'أقصى مسافة توصيل: اكتب رقم من 0.1 لـ 100 كيلو';
const kStoreMinOrderTip = 'أقل قيمة أصناف يقدر العميل يطلبها من المتجر ده، من غير رسوم الخدمة والتوصيل. بتظهر على الكارت وفي صفحته (زي "أقل طلب 50 ج.م")، والطلب الأقل من كده بيترفض. سيبها فاضية لو مفيش حد أدنى.';
const kStoreMinOrderLabel = 'أقل مبلغ للطلب (ج.م) - اختياري';
const kStoreMinOrderInvalid = 'أقل مبلغ للطلب: اكتب رقم صحيح (بالجنيه) أو سيبها فاضية';
const kStoreDeliveryMinTip = 'أقل وقت متوقع للتوصيل.';
const kStoreDeliveryMaxTip = 'أكبر وقت متوقع. لازم يكون أكبر من "من".';
const kOnLeave = 'إجازة';
const kActions = 'إجراءات';
const kHideSubscriptionCard = 'إخفاء كارت الاشتراك';
const kHideSubscriptionCardTip = 'إخفاء كارت الاشتراك عن المتجر';
const kHideAccountsCard = 'إخفاء كارت الحسابات';
const kHideAccountsCardTip = 'إخفاء كارت الحسابات عن المتجر';
const kShowPlanBadge = 'إظهار شارة الباقة للعميل';
const kClose = 'إغلاق';
const kToMinutes = 'إلى (دقيقة)';
const kAdEndsTip = 'إمتى الإعلان يختفي. فاضية = من غير نهاية.';
const kBadgeEndsTip = 'إمتى تختفي (تاريخ ووقت). سيبها فاضية لو مش عايزها تنتهي لوحدها.';
const kPlanBadgeEndsTip = 'إمتى شارة الباقة تختفي. فاضية = من غير نهاية.';
const kStoreSearchHint = 'ابحث برقم المتجر أو الاسم أو التليفون';
const kArchived = 'اتأرشف';
const kDeleteDone = 'اتحذف';
const kStoreSavedCategoriesFailed = 'اتحفظ المتجر بس ربط التصنيفات فشل. افتح تعديل وجرّب تاني';
const kHoursSaved = 'اتحفظت ساعات العمل';
const kRestored = 'اتسترجع';
const kPickPlanAndDuration = 'اختار الباقة والمدة.';
const kPickStoreType = 'اختار التصنيف الرئيسي';
const kPickPlan = 'اختار باقة';
const kStoreBranchTip = 'اختياري. اسم الفرع لو المتجر له أكتر من فرع، وبيظهر جنب المنطقة على الكارت وفي صفحة المتجر. كل فرع بيتضاف كمتجر لوحده.';
const kStoreAreaTip = 'اختياري. اكتب اسم المنطقة.';
const kStoreAddressTip = 'اختياري. الشارع والمعلم القريب. بيظهر للعميل في صفحة المتجر.';
const kStorePhoneTip = 'اختياري. رقم المتجر اللي بيظهر للعميل للتواصل.';
const kSubscriptionNoteTip = 'اختياري. مثال: استلمت 500 كاش، أو تحويل فودافون كاش. بتتسجل مع الاشتراك لتفكرك.';
const kRestore = 'استرجاع';
const kStoreNameLabel = 'اسم المتجر (مطلوب)';
const kTapToPick = 'اضغط عشان تختار';
const kStoreNameEmpty = 'اكتب اسم المتجر';
const kGovernorateWriteTip = 'اكتب اسم المحافظة بنفسك.';
const kGovernorateEmpty = 'اكتب المحافظة';
const kSunday = 'الأحد';
const kWednesdayShort = 'الأربع';
const kAd = 'الإعلان';
const kAdsEnabled = 'الإعلانات مفعّلة';
const kMondayShort = 'الاتنين';
const kStoreNameTip = 'الاسم اللي بيظهر للعميل في صفحة المتجر وفي قايمة المتاجر.';
const kStoreBasicsTip = 'الاسم والفرع والتليفون: البيانات اللي بتظهر للعميل في كل مكان.';
const kSubscription = 'الاشتراك';
const kCurrentSubscription = 'الاشتراك الحالي';
const kSubscriptionExpired = 'الاشتراك منتهي';
const kPlan = 'الباقة';
const kNewPlan = 'الباقة الجديدة';
const kPlanNoUpfrontTip = 'الباقة دي مفيهاش رسوم اشتراك مقدمة: النسبة بتتسجل على كل طلب لما يتسلّم.';
const kBasicsSection = 'البيانات الأساسية';
const kTaxonomySection = 'التصنيف';
const kStoreType = 'التصنيف الرئيسي';
const kStoreTypeLabel = 'التصنيف الرئيسي (مطلوب)';
const kStoreTypeTip = 'التصنيف الرئيسي بيحدد المتجر يظهر تحت أنهي تصنيف في الرئيسية عند العميل (مطاعم، ماركت، صيدلية...)، وبيحدد التصنيفات الفرعية اللي تقدر تختارها هنا. التصنيفات الرئيسية بتتظبط من شاشة "التصنيفات الرئيسية".';
const kCategories = 'التصنيفات';
const kStoreCategoriesTip = 'التصنيفات بتظهر على الكارت وفي صفحة المتجر، وهي الدواير اللي بتفلتر المتاجر في الرئيسية. مش هي أقسام المنتجات.';
const kTuesdayShort = 'التلات';
const kPhone = 'التليفون';
const kDeliveryBy = 'التوصيل بواسطة';
const kDeliveryByStore = 'التوصيل بواسطة المتجر: بيوصّل بنفسه وبيحاسب العميل';
const kDeliveryBySahaba = 'التوصيل بواسطة سحابة';
const kDeliveryBySahabaTip = 'التوصيل بواسطة سحابة: المندوب بيدفع للمتجر ثمن الأكل عند الاستلام لو الطلب كاش (الأونلاين مبيدفعش) ورسوم التوصيل بتاعتنا';
const kDeliveryAndMoney = 'التوصيل والفلوس';
const kFriday = 'الجمعة';
const kStatus = 'الحالة';
const kRequiredFieldsTip = 'الحقول اللي مكتوب عليها (مطلوب) لازم تتملى، والباقي اختياري.';
const kThursday = 'الخميس';
const kSaturday = 'السبت';
const kBadge = 'الشارة';
const kBadgeStopped = 'الشارة متوقفة، مش هتظهر للعميل';
const kBadgeAndAdTip = 'الشارة والإعلان: حاجتين بيظهروا على كارت المتجر في الرئيسية وفي صفحة المتجر. الاتنين اختياريين.';
const kBadgeNoEnd = 'الشارة: شغالة من غير نهاية';
const kBadgeStoppedShort = 'الشارة: متوقفة';
const kPartnerTip = 'الشريك دايماً بتوصيل سحابة: المندوب مبيدفعش للمتجر حاجة عند الاستلام. الكلمة في صفحة المتجر "التوصيل بواسطة سحابة".';
const kLogo = 'الشعار';
const kLogoLabel = 'الشعار (اللوجو)';
const kMapPinTip = 'الصق رابط الموقع (أو الإحداثيات) واضغط "حدد". أو حرّك الخريطة تحت الدبوس.';
const kImages = 'الصور';
const kTaxPercent = 'الضريبة %';
const kAddressDetails = 'العنوان بالتفصيل';
const kCover = 'الغلاف';
const kBranch = 'الفرع';
const kStoreCodeOnceTip = 'الكود بيظهر مرة واحدة بس. انسخه وابعته لصاحب المتجر.';
const kReceptionCodeOnceTip = 'الكود بيظهر مرة واحدة بس. انسخه وابعته للمطعم لتطبيق الاستقبال.';
const kPaymentMethodsTip = 'اللي تشيل العلامة بتاعه مش هيظهر للعميل كطريقة دفع، ومش هيقدر يطلب بيها.';
const kActiveOnStoreTip = 'اللي شغال دلوقتي على المتجر.';
const kStoreSavedImageFailed = 'المتجر اتضاف بس رفع الصورة فشل. افتح تعديل وارفعها تاني';
const kDeliveryByStoreTip = 'المتجر بيوصّل بنفسه وبيقبض من العميل (النظام الحالي). الكلمة في صفحة المتجر "التوصيل بواسطة المكان".';
const kStoreNoPinTip = 'المتجر مش هيظهر للعملاء لحد ما تحدد نقطته على الخريطة.';
const kGovernorateLabel = 'المحافظة (مطلوب)';
const kDuration = 'المدة';
const kArea = 'المنطقة';
const kLocationAndDelivery = 'الموقع والتوصيل';
const kEndedNotVisible = 'انتهت، مش بتظهر للعميل دلوقتي';
const kEnded = 'انتهى';
const kCopySundayToAll = 'انسخ إعدادات الأحد على كل الأيام';
const kSubscriptionStart = 'بدء الاشتراك';
const kAdStart = 'بداية الإعلان';
const kBadgeStart = 'بداية الشارة';
const kPlanBadgeStart = 'بداية شارة الباقة';
const kNoOrExpiredSubscription = 'بدون اشتراك أو منتهي';
const kOutsideHours = 'برة ساعات العمل';
const kStoreData = 'بيانات المتجر';
const kGatewayFixedTip = 'بيتضاف للنسبة على كل طلب إلكتروني.';
const kAcceptingOrders = 'بيستقبل طلبات';
const kBadgeTextTip = 'بيظهر جنب اسم المتجر. لو سيبته فاضي هتظهر كلمة "جديد". أقصى حاجة 20 حرف.';
const kEndMustBeFuture = 'تاريخ النهاية لازم يكون بعد دلوقتي';
const kFixedDate = 'تاريخ محدد';
const kFixedEndDateTip = 'تاريخ نهاية محدد بإيدك (مفيد للتجربة أو الفترات القصيرة). رسوم الاشتراك بتتحسب بالتناسب مع الأيام.';
const kRenew = 'تجديد';
const kRenewCurrent = 'تجديد الحالي';
const kStoreEdit = 'تعديل المتجر';
const kChangePlan = 'تغيير الباقة';

// ===== features/restaurants =====
const kBadgeEnable = 'تفعيل الشارة';
const kDone = 'تم';
const kLocationResolved = 'تم تحديد الموقع من الرابط';
const kInfoTitle = 'توضيح';
const kSavingNow = 'جاري الحفظ...';
const kNew = 'جديد';
const kLocate = 'حدد';
const kDeletePermanently = 'حذف نهائي';
const kBadgeFreeTextTip = 'خانة حرة بتظهر زي ما كتبتها بالظبط على كارت المتجر. مش مربوطة بالفرع، ولو سبتها فاضية مش هتظهر خالص.';
const kMapsLinkLabel = 'رابط الموقع من جوجل ماب';
const kGatewayFeePercent = 'رسوم البوابة %';
const kFeesSectionOptional = 'رسوم الدفع الإلكتروني والضريبة - اختياري';
const kWorkingHours = 'ساعات العمل';
const kSahabaCollectsTip = 'سحابة بتقبض كل حاجة من العميل (الأكل + التوصيل) ومبتدفعش للمتجر حاجة وقت الطلب. فلوس الأكل بتتجمع للمتجر عندنا وآخر الشهر كشف الحساب بيطلع المستحق للمتجر: مبيعات الأكل ناقص العمولة.';
const kAdPriceCustom = 'سعر الإعلان الخاص';
const kDeliveryPriceByGovernorate = 'سعر التوصيل بيتحدد تلقائي من محافظة المتجر (25 أو 35 أو 45 ج.م) وهو نفسه أجر المندوب للتوصيل.';
const kDeliveryPriceGovernorateMissing = 'سعر التوصيل حسب محافظة المتجر: مش محدد — المحافظة مش متطابقة';
const kDeliveryPriceInvalid = 'سعر التوصيل: اكتب المبلغ الثابت وسعر الكيلو أرقام صحيحة (0 أو أكتر)';
const kDailyPriceLabel = 'سعر اليوم (سيبه فاضى للرجوع لسعر المنصة)';
const kDeliveryPriceAndRange = 'سعر ومدى التوصيل';
const kYear = 'سنة';
const kDeliveryTimeOptionalTip = 'سيب الاتنين فاضيين لو مش عايز وقت توصيل يظهر للعميل.';
const kGatewayFeeEmptyTip = 'سيبها فاضية = مفيش رسوم بوابة ولا ضريبة على المتجر ده.';
const kPlanBadge = 'شارة الباقة';
const kPartnerDeliveryLabel = 'شريك: التوصيل والتحصيل بواسطة سحابة';
const kOn = 'شغال';
const kOpen24h = 'شغال 24 ساعة كل يوم';
const kOpenForCustomer = 'شغال عند العميل';
const kActiveNoEnd = 'شغالة دلوقتي ومن غير نهاية';
const kStoreImagesTip = 'صور المتجر. بتتضغط تلقائيا قبل الرفع.';
const kCoverImage = 'صورة الغلاف';
const kCoverImageTip = 'صورة عريضة بتظهر فوق صفحة المتجر. بتتضغط تلقائيا.';
const kLogoImageTip = 'صورة مربعة بتظهر جنب اسم المتجر. بتتضغط تلقائيا.';
const kPaymentMethods = 'طرق الدفع';
const kVisibleToCustomers = 'ظاهر للعملاء';
const kOnStoreCard = 'على كارت المتجر';
const kOpenForCustomerShort = 'عند العميل: مفتوح';
const kStoreAddressLabel = 'عنوان المتجر اللي بيظهر للعميل في صفحة المتجر.';
const kPayCard = 'كارت (فيزا / ماستركارد)';
const kPayCashOnDelivery = 'كاش عند الاستلام';
const kAllCategories = 'كل التصنيفات';
const kDeliveryMoneySectionTip = 'كل اللي ليه علاقة بفلوس المتجر في مكان واحد: شريك ولا عادي، مين بيوصّل، نقطة المتجر على الخريطة، سعر التوصيل وأقصى مسافة، وقت التوصيل، وأقل مبلغ للطلب. العمولة وكشف الحساب من زرار "كشف الحساب" في تفاصيل المتجر.';
const kReceptionCode = 'كود الاستقبال';
const kAppCode = 'كود التطبيق';
const kKilometer = 'كيلو';
const kStoreNoLocationYet = 'لسه ما حددتش موقع المتجر. من غير موقع المتجر مش هيظهر للعملاء.';
const kStoreNoSubCategories = 'لسه مفيش تصنيفات فرعية. ضيفها من شاشة "التصنيفات الفرعية" في القايمة الجانبية وبعدين ارجع اختار منها هنا.';
const kHoursAfterMidnightTip = 'لو الإغلاق بعد منتصف الليل (مثلا من 18:00 لـ 02:00) اكتبه عادي.';
const kHideAccountsCardLongTip = 'لو شغّال: كارت الحسابات مش بيظهر في إعدادات تطبيق الاستقبال لهذا المتجر. الحسابات نفسها بتفضل شغالة عندنا.';
const kArchiveSafeTip = 'لو عليها أي سجل مالي، الأرشفة هي الطريقة الآمنة.';
const kBadgeOffTip = 'لو مقفولة الشارة ما بتظهرش للعميل خالص، حتى لو جوه الفترة.';
const kBadgeColor = 'لون الشارة';
const kAdBgColor = 'لون خلفية الإعلان';
const kAdTextColor = 'لون نص الإعلان';
const kBadgeTextColor = 'لون نص الشارة';
const kArchivedBadge = 'مؤرشف';
const kStoreNew = 'متجر جديد';
const kPartnerStore = 'متجر شريك';
const kPartnerStoreTip = 'متجر شريك: التوصيل بواسطة سحابة، وسحابة بتقبض من العميل وبتدفع للمتجر آخر الشهر';
const kStopped = 'متوقف';
const kExample50 = 'مثال: 50';
const kExamplePro = 'مثال: pro';
const kExampleAlexandria = 'مثال: الإسكندرية';
const kExampleSmouha = 'مثال: سموحة';
const kExampleBranch = 'مثال: فرع سموحة';
const kDeletedArchived = 'محذوف (مؤرشف)';
const kPayWallet = 'محفظة إلكترونية (فودافون كاش وأمثالها)';
const kHideSubscriptionCardLongTip = 'مستقل عن كارت الحسابات: لو شغّال، بيانات الاشتراك بس هي اللي بتختفي من تطبيق الاستقبال. المستحقات والكشف بيفضلوا زي ما هم.';
const kNotAccepting = 'مش بيستقبل طلبات';
const kNotVisible = 'مش ظاهر';
const kNotVisibleToCustomers = 'مش ظاهر للعملاء';
const kNotSet = 'مش محدد';
const kNoItemsYet = 'مفيش أصناف لسه';
const kNoCategoryPick = 'مفيش تصنيف (اختاره من تعديل المتجر)';
const kNoStoreType = 'مفيش تصنيف رئيسي';
const kNoCategory = 'مفيش تصنيف فرعي';
const kNoSubCategoriesForType = 'مفيش تصنيفات فرعية تابعة للتصنيف الرئيسي ده لسه. ضيفها من شاشة "التصنيفات الفرعية" واختار لها نفس التصنيف الرئيسي.';
const kStoresEmpty = 'مفيش متاجر';
const kStoresNoSearchResults = 'مفيش متاجر بالبحث ده';
const kNoDeletedStores = 'مفيش متاجر محذوفة';
const kNoMapPin = 'مفيش نقطة على الخريطة';
const kNoMapPinHidden = 'مفيش نقطة على الخريطة (المتجر مخفي عن العملاء). حددها من تعديل المتجر.';
const kClosedForCustomer = 'مقفول عند العميل';
const kClosedForOrders = 'مقفول للطلبات';
const kPlanBadgeTip = 'مقفولة افتراضيا. لو فتحتها وفيه نص شارة على باقة المتجر، العميل هيشوفها جنب الاسم. لو مقفولة العميل ما بيشوفش أي حاجة عن الباقة.';
const kStoreLocation = 'مكان المتجر';
const kPaymentNote = 'ملاحظة دفع';
const kStoreAddressNote = 'ملحوظة مهمة: ده عنوان المتجر المكتوب للعميل بس. ظهور المتجر في الرئيسية بيعتمد على نقطته على الخريطة ومدى التوصيل (قسم "التوصيل والفلوس" اللي فوق)، وعلى وجود أصناف في صفحته.';
const kCancelledStatus = 'ملغي';
const kFromMinutes = 'من (دقيقة)';
const kAdStartsTip = 'من إمتى الإعلان يظهر على الكارت (تاريخ ووقت). فاضية = يظهر فوراً.';
const kBadgeStartsTip = 'من إمتى تبدأ تظهر للعميل (تاريخ ووقت). سيبها فاضية لو عايزها تظهر من دلوقتي.';
const kPlanBadgeStartsTip = 'من إمتى شارة الباقة تظهر للعميل (تاريخ ووقت). فاضية = تظهر فوراً لو المفتاح مفتوح.';
const kSubscriptionSectionTip = 'من هنا بتبدأ أو تغير أو تجدد اشتراك المتجر. القرار بيتنفذ كله مرة واحدة: بيتقفل القديم، يبدأ الجديد، وتتسجل الرسوم في كشف حساب المتجر (صفحة الحسابات). المتجر ليه اشتراك واحد شغال بس.';
const kExpired = 'منتهي';
const kDeliveryByCourierTip = 'مندوب سحابة بيوصّل الطلب: بيدفع للمتجر ثمن الأكل عند الاستلام (لو الطلب كاش بس، الأونلاين مبيدفعش) وبيقبض من العميل ثمن الأكل + التوصيل. رسوم التوصيل بتاعت سحابة، والعمولة بتتسجل على المتجر عادي. الكلمة في صفحة المتجر هتبقى "التوصيل بواسطة سحابة".';
const kWhoDelivers = 'مين بيوصّل';
const kGatewayFeeTipShort = 'نسبة على الطلبات الإلكترونية (فيزا/محفظة).';
const kTaxTip = 'نسبة يدفعها العميل وبتروح للمتجر. 0 = مفيش ضريبة.';
const kCopy = 'نسخ';
const kCopyStoreLink = 'نسخ رابط المتجر';
const kAdTextAr = 'نص الإعلان بالعربي';
const kBadgeTextAr = 'نص الشارة بالعربي';
const kAdTextEnTip = 'نفس الإعلان للعميل اللي بيستخدم الموقع بالإنجليزي. لو فاضي بيظهر النص العربي.';
const kBadgeTextEnTip = 'نفس النص للعميل اللي بيستخدم الموقع بالإنجليزي. لو فاضي بيظهر النص العربي أو "New".';
const kStoreMapPin = 'نقطة المتجر على الخريطة';
const kAdEnd = 'نهاية الإعلان';
const kBadgeEnd = 'نهاية الشارة';
const kPlanBadgeEnd = 'نهاية شارة الباقة';
const kMonthlyOrderCapReached = 'وصل لسقف الطلبات الشهري';
const kDeliveryTimeAndMin = 'وقت التوصيل والحد الأدنى';
const kDeliveryTimeInvalid = 'وقت التوصيل: اكتب من وإلى بالدقايق (أرقام) أو سيبهم فاضيين';
const kDeliveryTimeMaxInvalid = 'وقت التوصيل: الحد الأقصى لازم يكون أكبر من الأدنى';
const kNoItemsSuffix = 'ومفيش له أصناف لسه.';
