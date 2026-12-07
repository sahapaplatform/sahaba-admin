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
const kDeleted = 'اتمسحت';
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
const kPercentLabel = 'النسبة %';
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
