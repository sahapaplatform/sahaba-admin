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
  // دفعة اتعملها استرداد ولسه شغال: الأوردر نفسه مش ملغي، الاسترداد بس قيد التنفيذ.
  'refund_pending': 'استرداد قيد التنفيذ',
  'new': 'جديد',
  'confirmed': 'تم التأكيد',
  'preparing': 'جاري التحضير',
  'ready': 'جاهز',
  'out_for_delivery': 'في الطريق',
  'delivered': 'تم التسليم',
  'cancelled': 'ملغي',
  'expired': kExpired,
  'upcoming': kOfferNotStarted,
};

const kPayRefundPending = 'استرداد قيد التنفيذ';

const payMethodAr = {'cash': 'كاش', 'card': 'كارت', 'wallet': 'محفظة'};
const payStatusAr = {
  'paid': 'مدفوع',
  'pending': 'في الانتظار',
  'unpaid': 'غير مدفوع',
  'failed': 'فشل',
  'refunded': 'مسترد',
  // طلب اتلغى ودفعه كان ناجح، فمستنى استرداد من بوابة الدفع.
  'refund_pending': kPayRefundPending,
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
const kNavPayments = 'سجل المدفوعات';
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
const kShellNavShow = 'إظهار القايمة';
const kShellNavHide = 'إخفاء القايمة';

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


// ---- مراجعة المدفوعات (٧ ديسمبر ٢٠٢٦): حالة تحت المراجعة واسترداد بضغطة ----
const kPayUnderReview = 'تحتاج مراجعة';
const kPayReviewTip = 'تحتاج مراجعة = الفلوس اتقبضت بس المبلغ أو العملة مش مطابقين للطلب. بترجع للعميل باسترداد من هنا.';
const kPayRefund = 'استرداد';
const kPayRefundBody = 'المبلغ هيرجع كامل للعميل على نفس وسيلة الدفع، والإجراء ده مش بيترجع بعده.';
const kPayRefundSent = 'الاسترداد اتبعت';
const kPayRefundAlready = 'الاسترداد شغال خلاص على الدفعة دى، مش محتاج تدوس تانى.';
const kPayRefundNotReview = 'الدفعة مش تحت المراجعة دلوقتى، فمفيش استرداد يدوى.';
const kPayReceived = 'اتقبض';
const kPayAmountMismatch = 'المبلغ المستلم مختلف عن المبلغ المطلوب';
const kPayCurrencyMismatch = 'عملة الدفع مختلفة عن عملة الطلب';

// ---- أسباب فشل بوابة الدفع: العربي أولًا، والكود الأصلي في تفاصيل الدفعة ----
/// أسباب الفشل الشائعة من بوابة الدفع (Paymob وغيرها). أي كود مش هنا بيطلع
/// [kPayFailUnknown] — نص مفهوم بدل الرمز الإنجليزي الخام — والكود الأصلي
/// بيفضل ظاهر في تفاصيل الدفعة عشان الدعم يقدر يتتبعه.
const Map<String, String> kPayFailAr = {
  'customer_cancelled': kPayCustomerCancelled,
  'expired': kPayTimeout,
  'method_switched': kPayCustomerChangedMethod,
  'amount_mismatch': kPayAmountMismatch,
  'currency_mismatch': kPayCurrencyMismatch,
  // كارت/بنك
  'AUTHENTICATION_NOT_SUPPORTED': 'البنك رفض التحقق بخطوتين (3DS) للكارت ده',
  'AUTHENTICATION_FAILED': 'فشل التحقق بخطوتين (3DS) على الكارت',
  'AUTHENTICATION_REQUIRED': 'البنك طالب تحقق بخطوتين (3DS) والعميل ما كمّلوش',
  'CARD_DECLINED': 'الكارت مرفوض من البنك',
  'DECLINED': 'العملية مرفوضة من البنك',
  'REJECTED': 'العملية مرفوضة من البنك',
  'DO_NOT_HONOR': 'البنك رفض العملية من غير سبب واضح — جرّب كارت تاني',
  'INSUFFICIENT_FUNDS': 'الرصيد مش كفاية',
  'INVALID_CARD': 'بيانات الكارت غير صحيحة',
  'INVALID_NUMBER': 'رقم الكارت غير صحيح',
  'EXPIRED_CARD': 'الكارت منتهي',
  'CARD_EXPIRED': 'الكارت منتهي',
  'CALL_ISSUER': 'البنك طالب إن العميل يتصل بيه',
  'RESTRICTED_CARD': 'الكارت مش مسموح له بالدفع أونلاين',
  'TIMEOUT': 'انتهت مهلة الاتصال ببوابة الدفع',
  'PROCESSING_ERROR': 'بوابة الدفع رجّعت خطأ في المعالجة',
  // محافظ
  'Receiver is not registered': 'رقم المحفظة مش مسجّل عند مزوّد الدفع',
  'INVALID_WALLET_NUMBER': 'رقم المحفظة غير صحيح',
  'WALLET_NOT_FOUND': 'المحفظة مش موجودة عند مزوّد الدفع',
  // إدارة المحاولات
  'superseded': 'العملية اتلغت لأن فيه محاولة أحدث على نفس الطلب',
};

/// أي كود فشل مش في [kPayFailAr]: نص مفهوم بدل الكود الإنجليزي الخام.
const kPayFailUnknown = 'رفض من مزوّد الدفع';

/// بادئة الكود الأصلي في تفاصيل الدفعة (tooltip).
const kPayFailCodeTip = 'كود بوابة الدفع: ';

// ---- أسعار الإعلانات (٧ ديسمبر ٢٠٢٦): سعر يومى لكل تصنيف + سعر «كل التصنيفات» ----
const kNavAdsPrices = 'أسعار الإعلانات';
const kAdsPricesTitle = 'أسعار الإعلانات';
const kAdsPricesTip = 'السعر اليومى لكل تصنيف. سيب الخانة فاضية عشان التصنيف يرجع للسعر العام.';
const kAdsAllCategories = 'كل التصنيفات';
const kAdsAllPriceHint = 'سعر حملة «كل التصنيفات» بيغلب سعر التصنيف';
const kAdsGeneralPrice = 'السعر العام';
const kAdsEffective = 'السعر الفعّال';
const kAdsFallsBack = 'افتراضى';
const kAdsOwnPrice = 'سعر خاص للتصنيف';
const kAdsPriceEmptyHint = 'السعر العام';
const kAdsPerDay = 'ج.م/يوم';
const kAdsPricePerDay = 'سعر اليوم';
const kAdsPriceUnknown = 'السعر مش متاح دلوقتي — راجع شاشة أسعار الإعلانات';
const kAdsPriceUnavailableBlock = 'مش هنعمل الحملة قبل ما نعرف سعر اليوم — السعر مش راجع من السيرفر. راجع شاشة أسعار الإعلانات وبعدين جرّب تاني.';
/// مفتاح الإعلانات: بيتحكم في **إنشاء** حملة جديدة بس. العرض للعميل بيمشي على
/// حالة الحملة (`ads_pick` مش بتقرأ العمود)، فمفتاح مقفول مش بيوقف حملة شغالة.
/// (قبل migration 20261208041000 كان بيتشال من الشاشة لأنه كان بلا أثر.)
const kAdsEnabledNote =
    'الإعلانات بتظهر للعميل حسب حالة الحملة: حملة نشطة = بتظهر. سويتش «المتجر يقدر ينشئ حملة إعلانية» في فورم المتجر بيتحكم في إنشاء حملة جديدة (مقفول = الإنشاء بيترفض)، وإقفاله بيوقف الحملة الشغالة والأيام المتبقية بترجع رصيد.';
const kAdsPriceSaved = 'السعر اتظبط';
const kAdsPriceCleared = 'السعر الخاص اتشال — رجع للسعر العام';
const kAdsPriceInvalid = 'السعر لازم يكون رقم أكبر من صفر';
const kAdsNoCategories = 'مفيش تصنيفات لسه';

// سطر الإعلانات في بطاقة المتجر: مفتاح التاجر وحالة الحملة النشطة مستقلين،
// لأن ads_pick مش بتشترط ads_enabled فالحملة بتظهر للعميل حتى لو المفتاح مقفول.
const kAdsSwitchOn = 'مفتاح مفتوح';
const kAdsSwitchOff = 'مفتاح مقفول';

/// ads_enabled: مفتاح المتجر نفسه. مقفول = إنشاء حملة جديدة بيترفض، والحملة
/// الشغالة بتتوقف والأيام المتبقية بترجع رصيد للمتجر.
const kAdsEnabledSwitch = 'المتجر يقدر ينشئ حملة إعلانية';
const kAdsEnabledSwitchTip =
    'مقفول = إنشاء حملة جديدة من لوحة المتجر بيترفض، والحملة الشغالة بتتوقف والأيام المتبقية بترجع رصيد للمتجر. مستقل عن الشارة وعن سعر اليوم.';
/// سطر مفتاح الإعلانات في شيت تفاصيل المتجر: الحالة + منين بيتغيّر.
const kAdsKeyStateOn = 'إنشاء حملات جديدة: مسموح';
const kAdsKeyStateOff = 'إنشاء حملات جديدة: مقفول';
const kAdsKeyWhereToChange =
    'بيتغيّر من «تعديل المتجر» ← «على كارت المتجر» ← «الإعلان».';
const kAdsActiveCampaign = 'حملة شغالة';
const kAdsNoActiveCampaign = 'مفيش حملة';
/// حملة موجودة بس موقوفة: البطاقة كانت بتقول «مفيش حملة» والفلوس والأيام لسه فيها.
const kAdsPausedCampaign = 'حملة موقوفة';
const kAdsCampaignChecking = 'بنراجع الحملات…';
const kAdsCampaignUnknown = 'تعذّر جلب الحملات';
const kCategoryAdsPrice = 'سعر اليوم';
const kAllCategoriesAdsPrice = 'حملة كل التصنيفات';
const kAdsNoCustomPrice = 'مفيش سعر خاص — السعر العام';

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
// أسماء العمليات: كل كلمة في كود العملية بتتترجم لوحدها (merchant_code_rotated ←
// «تدوير كود التاجر»)، فمفيش كود إنجليزي بيظهر للأدمن حتى لو العملية جديدة.
const kAuditActionFallback = 'عملية إدارية';
const kAuditStatusChange = 'الحالة: ';
const kAuditDetailsNote = 'ملاحظة: ';
// فلتر المتجر في سجل العمليات: صفوف إعدادات المنصة مالهاش متجر، وبتظهر مع أي متجر.
const kAuditSettingsAlwaysShown =
    'صفوف إعدادات المنصة (اللي من غير متجر) بتظهر مع المتجر المختار كمان. القايمة محدودة بآخر ١٠٠ صف من السجل.';
// صف تغيير إعداد: المفتاح + القيمة القديمة والجديدة (platform_settings).
const kAuditSettingChange = 'الإعدادات: ';
const kAuditSettingFrom = 'من ';
// أسماء مفاتيح platform_settings في سجل التغيير: أحمد بيقرا «سعر اليوم لكل
// التصنيفات» مش `ads.all_daily_price`. أي مفتاح مش هنا بيظهر باسمه التقني.
const kAuditSetAdsDaily = 'سعر اليوم لتصنيف واحد';
const kAuditSetAdsAll = 'سعر اليوم لكل التصنيفات';
const kAuditSetAdsMinDays = 'أقل عدد أيام للإعلان';
const kAuditSetAdsBlockTitle = 'عنوان بلوك الإعلانات';
const kAuditSetCourierMaxKm = 'أقصى مسافة لأجر المندوب';
const kAuditSetCourierMissingKm = 'المسافة الناقصة لأجر المندوب';
const kAuditSetCustomerPct = 'نسبة رسوم العميل';
const kAuditSetCustomerFixed = 'رسوم العميل الثابتة';
const kAuditSetGatewayPct = 'نسبة رسوم بوابة الدفع';
const kAuditSetGatewayFixed = 'رسوم بوابة الدفع الثابتة';
const kAuditSetTaxPct = 'نسبة الضريبة';
const kAuditSetDeliveryMaxKm = 'أقصى مسافة لتوصيل العميل';
const kAuditSetDebtCap = 'سقف مديونية المتجر';
const kAuditSetGraceDays = 'أيام السماح للاشتراك';
const kAuditSetCourierEnabled = 'تشغيل المناديب';
const kAuditSettingTo = 'إلى ';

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

/// مجموعة إضافات إجبارية (min_select): العميل لازم يختار عدد معيّن من المجموعة قبل ما يضيف الصنف.
/// 0 = اختيارى، وأى رقم أكبر = الحد الأدنى المطلوب (مش أكتر من عدد الخيارات المفعّلة).
const kModMinSelect = 'أقل عدد اختيارات مطلوب';
const kModMinSelectTip = '0 = اختيارى. الرقم ميزيدش عن عدد الخيارات المفعّلة فى المجموعة.';
const kModMinSelectInvalid = 'اكتب عدد صحيح (0 يعنى اختيارى)';
const kModMinSelectTooBig = 'الرقم أكبر من عدد الخيارات المفعّلة فى المجموعة';
const kModMinSelectNoOptions = 'المجموعة ملهاش خيارات مفعّلة، فمينفعش تطلب اختيار منها.';
const kModRequiredChip = 'إجبارى';

// ===== features/settings =====
const kSettingsAddGovernorate = 'إضافة محافظة';
const kSettingsSaved = 'اتحفظت الإعدادات';
const kSettingsSupportPhoneTip = 'الرقم اللي زر "تواصل مع الدعم" في تطبيق المندوب بيفتحه على واتساب. اكتبه بكود الدولة وأرقام بس. سيبه فاضي عشان تخفي الزر.';
const kGovernorate = 'المحافظة';

/// طلب قديم اتسجل قبل ما المحافظة تتحفظ عليه — بنقولها صريح بدل ما السطر يختفي.
const kGovernorateNotSnapshotted = 'مش مسجّلة وقت الطلب';
/// فاضى في سطر قايمة: شرطة قصيرة بدل نص طويل بيكسر السطر (التفاصيل فيها النص الكامل).
const kEmptyDash = '—';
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
const kStoreFixedFeeLabel = 'رسم التوصيل الثابت (جنيه)';
const kStorePerKmLabel = 'سعر الكيلو (جنيه)';
const kStoreFixedFeeTip = 'مبلغ ثابت بيتضاف على كل طلب توصيل من المتجر، قبل حساب الكيلوات.';
const kStorePerKmTip = 'سعر كل كيلو فوق الرسم الثابت. المسافة بالخط المستقيم من نقطة المتجر لنقطة العميل.';
const kStoreFeeFormulaTip = 'سعر التوصيل للعميل = الرسم الثابت + سعر الكيلو × المسافة. سعر محافظة سحابة بيتحدد من قسم «سعر توصيل سحابة» ومش أجر المندوب.';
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
const kTaxPercent = 'الضريبة % (مؤجل — مش بيتطبق على العميل)';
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
const kDeliveryPriceByGovernorate = 'سعر التوصيل للعميل = الرسم الثابت + سعر الكيلو × المسافة (بالخط المستقيم من نقطة المتجر لنقطة العميل). أجر المندوب بيتحدد في شاشة «أجر المندوب» وهو حاجة تانية.';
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
const kMerchantCode = 'كود لوحة التاجر';
const kMerchantCodeOnceTip = 'الكود بيظهر مرة واحدة بس. انسخه وابعته لصاحب المتجر — بيدخل بيه لوحة التاجر. لو ضاع، اعمل كود جديد.';
const kNewStoreCodesTitle = 'أكواد المتجر الجديد';
const kNewStoreCodesTip = 'الكودين دول ظهروا دلوقتى ومرة واحدة بس. انسخهم وسلّمهم لصاحب المتجر: كود لوحة التاجر للوحة الويب، وكود الاستقبال لتطبيق الاستقبال. لو ضاع أى واحد فيهم، اعمله من جديد من إجراءات المتجر.';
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
const kOfferNotStarted = 'لسه مبدأش';
const kOfferEndedTip = 'التوجل مقفول: تاريخ النهاية عدّى، فالعرض مش شغال';
const kOfferNotStartedTip = 'التوجل مقفول: العرض لسه مبدأش';
const kDeliveryByCourierTip = 'مندوب سحابة بيوصّل الطلب: بيدفع للمتجر ثمن الأكل عند الاستلام (لو الطلب كاش بس، الأونلاين مبيدفعش) وبيقبض من العميل ثمن الأكل + التوصيل. رسوم التوصيل بتاعت سحابة، والعمولة بتتسجل على المتجر عادي. الكلمة في صفحة المتجر هتبقى "التوصيل بواسطة سحابة".';
const kWhoDelivers = 'مين بيوصّل';
const kGatewayFeeTipShort = 'نسبة على الطلبات الإلكترونية (فيزا/محفظة).';
const kTaxTip = 'مؤجل — مش بيتطبق على العميل. الرقم بيتحفظ زي ما هو لحد ما نفعّل الضريبة، ومش داخل في أي حساب ولا بيظهر للعميل ولا للتاجر في أي شاشة أو فاتورة أو تقرير.';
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

// ===== features/couriers =====
const kCourierPayIntroTip = 'أجر الطلب المسلّم = (كيلو المندوب ← المتجر × السعر) + رسم الاستلام + (كيلو المتجر ← العميل × السعر) + رسم التوصيل. بيتحسب بالمحافظة اللي فيها المتجر وقت إسناد الطلب. أي محافظة ملهاش أجر خاص تحت بتاخد الافتراضي ده. التغيير بيسري على الطلبات الجديدة بس.';
const kCourierGovernoratePay = 'أجر محافظة';
const kCourierCustomGovernoratePay = 'أجر مختلف لمحافظة';

/// كل محافظة ظاهرة في شاشة أجر المندوب، والسطر ده بيقول إن الرقم اللي جنبها
/// هو اللي محفوظ عليها فعلًا في `courier_pay:<id>`.
const kCourierPaySavedRow = 'الأسعار دي محفوظة على المحافظة دي.';

/// محافظة مالهاش مفتاح محفوظ: الشاشة مابتحسبش رقم بدالها، بتقول الحقيقة.
const kCourierPayFallsBackToDefault =
    'المحافظة دي مالهاش رقم محفوظ، فهي بتاخد الأجر الافتراضي دلوقتي. لو حفظت هنا هيتسجل لها رقم لوحدها.';
const kCourierTotalPay = 'إجمالي الأجر';
const kAssign = 'إسناد';
const kReassign = 'إعادة إسناد';
const kRetry = 'إعادة المحاولة';
const kCourierStop = 'إيقاف المندوب';
const kCourierEmailLabel = 'إيميل المندوب (اختياري، لإرسال كود الدخول لو نسيه)';
const kRefundResent = 'اتبعت للاسترداد تاني';
const kRefundedDone = 'اتسترد';
const kLogged = 'اتسجلت';
const kAssignedToNewCourier = 'اتسند للمندوب الجديد';
const kAssigned = 'اتسندله';
const kAttemptsReset = 'اتصفّرت المحاولات';
const kCancelled = 'اتلغى';
const kFailureApproved = 'اتوافق على الفشل';
const kStoppedDone = 'اتوقف';
const kPickGovernorateFirst = 'اختار المحافظة الأول';
const kPickCourier = 'اختار مندوب';
const kReceivedFromHim = 'استلمت منه';
const kReceivedInSettlement = 'استلمت منه في التسوية';
const kCorrectionReasonEmpty = 'اكتب سبب التصحيح';
const kAmountInvalid = 'اكتب مبلغ صحيح';
const kDefaultPay = 'الأجر الافتراضي';
const kCourierPerformanceTip = 'الأرقام من الطلبات اللي اتسندت للمندوب في الفترة دي. الطلب اللي اتنقل لمندوب تاني بيتحسب على المندوب الأخير. مفيش تقييم من العملاء لسه.';
const kReasonRequired = 'السبب (لازم)';
const kOrderNoCourierTookIt = 'الطلب اتعرض على المناديب ومحدش قبله: محتاج إسناد يدوي';
const kOrderClosedWrongCodes = 'الطلب اتقفل: ٥ أكواد غلط';
const kCashCustody = 'العهدة والتسوية';
const kFailureRejected = 'الفشل اترفض';
const kCourierCodeOnceTip = 'الكود بيظهر مرة واحدة بس. ابعته للمندوب، هيدخل بيه مع رقم تليفونه. لو ضاع اعمل كود جديد.';
const kCustodyIntroTip = 'اللي دفعه للمتجر واللي حصّله من العميل على الأكل، ومعاها العهدة اللي صرفتها له. الصفر معناه الأكل متساوي.';
const kSahabaOwesTip = 'اللي سحابة مدينة بيه له عن الطلبات المقفولة (بالسالب).';
const kAmountEgp = 'المبلغ (ج.م)';
const kCashReceivedTip = 'المبلغ اللي استلمته كاش منه. بيتخصم من اللي معاه.';
const kCashPaidTip = 'المبلغ اللي صرفته له من اللي سحابة مدينة بيه.';
const kStoreRefundedFood = 'المتجر رجّع فلوس الأكل';
const kMore = 'المزيد';
const kCourier = 'المندوب';
const kCourierAvailableOnly = 'المندوب (المتاحين بس)';
const kCourierDeliveredCannotClose = 'المندوب استلم الطلب خلاص: مفيش إغلاق مباشر. لو الطلب فشل، «موافقة على الفشل» ثم كود الإرجاع وتأكيد المتجر.';
const kCourierSystemOff = 'النظام اتقفل';
const kCourierSystemOn = 'النظام اشتغل';
const kToday = 'النهاردة';
const kCourierSearchHint = 'بحث بالاسم أو التليفون أو رقم المندوب';
const kInProgress = 'بيتنفذ';
const kCollectDeliveryAndService = 'تحصيل رسوم التوصيل والخدمة';
const kCollectFoodCash = 'تحصيل فلوس الأكل من العميل';
const kLog = 'تسجيل';
const kRun = 'تشغيل';
const kCourierSystemEnable = 'تشغيل نظام المناديب';
const kCourierSystemEnableConfirm = 'تشغيل نظام المناديب؟ أي طلب يتأكد من متجر توصيله سحابة هيتوزع على المناديب المتاحين تلقائي.';
const kCorrection = 'تصحيح';
const kReset = 'تصفير';
const kResetAttempts = 'تصفير المحاولات';
const kEditData = 'تعديل البيانات';
const kCourierEdit = 'تعديل المندوب';
const kCourierActivate = 'تفعيل المندوب';
const kOk = 'تمام';
const kCorrectionTip = 'حركة تصحيح بسبب مكتوب. مفيش تعديل أو مسح لحركة قديمة.';
const kDeductFromHim = 'خصم من اللي معاه (سحابة مدينة له أكتر)';
const kPaidStoreOnPickup = 'دفع للمتجر عند الاستلام';
const kCourierPayNumbersInvalid = 'راجع الأرقام الخمسة: لازم 0 أو أكتر';
const kCourierNamePhoneInvalid = 'راجع الاسم ورقم التليفون';
const kPickupFee = 'رسم الاستلام';
const kDeliveryFee = 'رسم التوصيل';
const kDeliveryServiceCollectedTip = 'رسوم التوصيل والخدمة اللي حصّلها كاش من العملاء. دي فلوس سحابة معاه.';
const kSahabaFeesBox = 'رسوم سحابة';
const kReject = 'رفض';
const kCourierPhoneLabel = 'رقم التليفون (بيدخل بيه)';
const kCourierToStoreKmTip = 'سعر الكيلو عن المسافة من مكان المندوب لحد المتجر (بتتحسب مرة واحدة وقت الإسناد).';
const kStoreToCustomerKmTip = 'سعر الكيلو عن مسافة التوصيل للعميل.';
const kDelivered = 'سلّم';
const kPaidToHim = 'صرفت له';
const kPaidInSettlement = 'صرفت له في التسوية';
const kFailedOrderAwaitingReturn = 'طلب فاشل: مستني المتجر يأكد استلام المرتجع';
const kFailedOrderCustomerRefused = 'طلب فشل: المندوب بيقول العميل مبيردش أو رفض الاستلام';
const kOpeningCustody = 'عهدة بداية';
const kOpeningCustodyPaid = 'عهدة بداية (صرفتها له)';
const kFailed = 'فشل';
const kFoodCashBox = 'فلوس الأكل';
const kFoodCashBoxTip = 'فلوس صرفتها له كاش عشان يدفع للمتاجر. بترجع في التسوية.';
const kOutForDelivery = 'في الطريق';
const kCloseOrder = 'قفل الطلب';
const kAllCouriersRejected = 'كل المناديب المتاحين رفضوا الطلب أو معدّوا الوقت: محتاج إسناد يدوي';
const kNewActivationCode = 'كود تفعيل جديد';
const kNewCode = 'كود جديد';
const kCourierRevokeSessions = 'اقفل كل الجلسات';
const kCourierRevokeConfirm = 'ده هيقفل كل أجهزة المندوب ده. الكود بتاعه هيفضل شغال. تكمل؟';
const kCourierRevokeDone = 'كل جلسات المندوب اتقفلت. الكود لسه شغال — لو دخل بيه هيلاقي توكن جديد.';
const kStoreToCustomerKm = 'كيلو: المتجر ← العميل';
const kCourierToStoreKm = 'كيلو: المندوب ← المتجر';
const kPickupMoment = 'لحظة الاستلام';
const kDeliveryMoment = 'لحظة التسليم';
const kNoCourierYet = 'لسه مفيش مندوب';
const kPickupFeeTip = 'مبلغ ثابت عن الاستلام من المتجر.';
const kDeliveryFeeTip = 'مبلغ ثابت عن التوصيل للعميل. مبيتدفعش في الطلب الفاشل بعد الاستلام.';
const kCourierPayRealDeliveryFee = 'رسم التوصيل في أجر المندوب (قراءة بس)';
const kCourierPayRealDeliveryFeeTip = 'ده الجزء بتاع التوصيل جوّه أجر المندوب (مفتاح courier_pay:<المحافظة> · delivery_fee) — جزء من أجر المندوب، ومش سعر التوصيل اللي العميل بيدفعه. سعر العميل مفتاح تاني خالص (customer_delivery:<المحافظة>) وموجود في شاشة الإعدادات المالية. مفيش أي مقارنة أو طرح بينهم. الخانة القديمة كانت بتكتب governorates.delivery_fee، ومفيش دالة في الداتابيز بتقرا العمود ده.';
const kOrderFee = 'سعر الأوردر (جنيه)';
const kOrderFeeTip = 'مبلغ ثابت عن كل أوردر مسلّم، زيادة على سعر المسافة والاستلام والتسليم. صفر = مفيش زيادة.';
const kAvailable = 'متاح';
const kSettled = 'متصفّي';
const kStuckCourierLate = 'متعطل: المندوب ملحقش يوصل المتجر';
const kAvgCustomerPickup = 'متوسط الاستلام للعميل';
const kAvgStoreArrival = 'متوسط الوصول للمتجر';
const kWaiting = 'مستني';
const kGovernoratePayDeleteConfirm = 'مسح أجر المحافظة دي؟ هتاخد الأجر الافتراضي من النهارده. الطلبات اللي اتحسبت قبل كده مبتتغيرش.';
const kUnavailable = 'مش متاح';
const kUnknown = 'مش معروفة';
const kStoreIssueReported = 'مشكلة في المتجر (المندوب بلّغ)';
const kHasOrder = 'معاه طلب';
const kHasOpenOrderTip = 'معاه طلب مفتوح دلوقتي: حركاته مش داخلة في الرصيد لحد ما الطلب يتقفل.';
const kNone = 'مفيش';
const kNoCoordinates = 'مفيش إحداثيات نعرضها';
const kRefundsEmpty = 'مفيش استردادات لسه.';
const kNoEntriesYet = 'مفيش حركات لسه';
const kStuckEmpty = 'مفيش طلبات محتاجة تدخل. كله ماشي.';
const kCouriersEmpty = 'مفيش مناديب لسه.';
const kCouriersEmptyAdd = 'مفيش مناديب لسه. دوس «مندوب جديد».';
const kNoCourierTookOrder = 'مفيش مندوب خد الطلب: محتاج إسناد يدوي';
const kNoCourierAvailable = 'مفيش مندوب متاح دلوقتي';
const kNoCourierLocationYet = 'مفيش موقع للمندوب لسه';
const kNoLocationRecorded = 'مفيش موقع متسجل';
const kNoResults = 'مفيش نتيجة';
const kCourierLocation = 'مكان المندوب';
const kHisLocation = 'مكانه';
const kNotesOptional = 'ملاحظات (اختياري)';
const kNoteOptional = 'ملاحظة (اختياري)';
const kCourierNew = 'مندوب جديد';
const kApproveFailure = 'موافقة على الفشل';
const kSuspended = 'موقوف';
const kSuccessRate = 'نسبة النجاح';
const kWaitingAtCustomer = 'واقف عند العميل';
const kWaitingAtStore = 'واقف عند المتجر';
const kCourierSystemTip = 'وهو مقفول: مفيش أي طلب بيتوزع على مناديب وكل حاجة شغالة زي ما كانت. وهو شغال: أي طلب يتأكد من متجر توصيله سحابة بيتعرض على أقرب مندوب متاح، ولو مرد خلال دقيقة بيروح للي بعده.';

// ===== features/orders =====
const kNewCodes = 'أكواد جديدة';
const kAssignToCourier = 'إسناد لمندوب';
const kCancelOrder = 'إلغاء الطلب';
const kWithdrawnFromCourier = 'اتسحب من المندوب';
const kAssignedNotified = 'اتسند وبعتنا إشعار للمندوب';
const kNewCodesDone = 'اتعملت أكواد جديدة';

// إصدار أكواد لمتجر موجود (صف 819b): الزرار بيبان بس لما المتجر ناقصه كود،
// والحقلين has_merchant_code / has_reception_code هما اللي بيقولوا كده.
const kIssueCodes = 'إصدار أكواد';
const kIssueCodesTitle = 'أكواد المتجر';
const kIssueCodesOnceTip = 'الأكواد دي بتظهر مرة واحدة بس ومش هتظهر تاني. انسخهم وابعتهم للمتجر قبل ما تقفل النافذة.';
const kIssueCodesConflict = 'المتجر ده عنده أكواد بالفعل — مفيش تدوير. لو محتاج كود جديد استخدم «كود لوحة التاجر» أو «كود الاستقبال».';
const kOrderCancelled = 'اتلغى الطلب';
const kPickup = 'استلام';
const kOpenCustomerMap = 'افتح موقع العميل على الخريطة';
const kTotal = 'الإجمالي';
const kDelivery = 'التوصيل';
const kDiscount = 'الخصم';
const kPayment = 'الدفع';
const kOrderDeliveredCannotChangeCourier = 'الطلب اتسلّم من المتجر، مش بيتغير المندوب';
const kAddress = 'العنوان';
const kSubtotal = 'المجموع';
const kDistance = 'المسافة';
const kCourierFreeOnly = 'المندوب (اللي مفيش معاه طلب)';
const kType = 'النوع';
const kTime = 'الوقت';
const kConfirm = 'تأكيد';
const kRegenerateCodesConfirm = 'تغيير أكواد الطلب؟ الكود القديم هيتوقف فورًا، والمطعم هيشوف كود استلام جديد والعميل هيشوف كود تسليم جديد. لازم توصّل الكودين الجديدين لهم.';
const kDeliveryType = 'توصيل';
const kBack = 'رجوع';
const kServiceFee = 'رسوم الخدمة';
const kCancelReason = 'سبب الإلغاء';
const kCancelReasonOptional = 'سبب الإلغاء (اختياري)';
const kCancelByPlatform = 'المنصة';
const kCancelByMerchant = 'المتجر';
const kCancelByCourier = 'المندوب';
const kCancelByCustomer = 'العميل';
const kCancelReasonNote = 'تفاصيل إضافية (اختياري)';
const kCancelReasonRequired = 'اختار مين السبب الأول — الإلغاء مش بيتم من غير سبب.';
const kCancelNoRefundNote = 'السبب إجبارى: الاسترداد بيتم على اللي غلط. من غير سبب مفيش استرداد، والسيرفر بيرفض العملية.';
const kWithdraw = 'سحب';
const kWithdrawOrderConfirm = 'سحب الطلب من المندوب؟ هيتعرض تلقائي على أقرب مندوب متاح، وتقدر تسنده لمندوب بنفسك.';
const kWithdrawFromCourier = 'سحب من المندوب';
const kLoadMore = 'عرض المزيد';
const kChangeStatus = 'غيّر الحالة';
const kAllStatuses = 'كل الحالات';
const kNoFreeCourier = 'مفيش مندوب فاضي دلوقتي';

/// مفيش ولا مندوب مفعّل على المنصة أصلاً (مش نفس «مفيش مندوب فاضي»).
const kNoActiveCourier = 'مفيش مندوب مفعّل على المنصة — فعّل مندوب من قسم المناديب';

/// سطر فوق قائمة الإسناد: كل مندوب جنبه زرار إسناد، مفيش خطوة تأكيد تانية.
const kPickCourierHint = 'اضغط «إسناد» جنب المندوب — الإسناد بيتم فورًا';
const kAssignShort = 'إسناد';

/// سطر «مفيش نتيجة» في بحث قائمة اختيار المندوب جوه الطلب (نفس بحث صفحة المناديب).
const kCourierSearchEmpty = 'مفيش مندوب مطابق للبحث';
const kNoLocationYet = 'مفيش موقع مسجّل';
const kBusyWithOrder = 'مشغول بطلب';

/// «متاح» بس موقعه قديم: التوزيع مش هيشوفه (شرط الـ١٠ دقايق).
const kAvailableStaleLocation = 'متاح — موقعه قديم';
const kStaleLocationTip =
    'التوزيع الأوتوماتيك بيسأل على مندوب آخر موقع بتاعه أحدث من ١٠ دقايق. المندوب ده «متاح» بس موقعه قديم، فمش هيوصله عرض لحد ما يفتح التطبيق ويبعت موقعه.';
const kNoCourierAssignedYet = 'مفيش مندوب لسه';

/// تفاصيل الطلب: مين بيوصّل، وليه كنترول التعيين ظاهر أو مخفي.
const kDeliveryByUnset = 'مش محدد — الطلب مش متسجل له مين بيوصّل';
const kNeedsCourierBadge = 'الطلب مستني مندوب: مفيش مندوب متعيّن عليه';
const kAssignSahabaOnlyTip =
    'تعيين المندوب متاح لأوردرات «توصيل سحابة» بس. الأوردر ده مش توصيل سحابة، فمفيش مندوب يتعيّن عليه.';

/// تبديل مين بيوصّل الأوردر (أدمن بس، قبل التسليم).
const kDeliveryBySwitchToSahaba = 'حوّله لتوصيل سحابة';
const kDeliveryBySwitchToStore = 'حوّله لتوصيل المتجر';
const kDeliveryBySwitchTitle = 'تبديل مين بيوصّل';
const kDeliveryBySwitchTip =
    'التبديل بيغيّر مين بيوصّل بس — إجمالي العميل ورسوم التوصيل اللي اتدفعت مش بيتغيروا.';
const kDeliveryByReasonLabel = 'السبب (اختياري)';
const kDeliveryBySwitched = 'اتغيّر مين بيوصّل';
const kNotes = 'ملاحظات';
const kMoveToAnotherCourier = 'نقل لمندوب تاني';

// ===== features/discounts =====
const kDiscountsSearchHint = 'ابحث بالعنوان أو رقم المتجر';
const kSearchProducts = 'ابحث في المنتجات';
const kDiscountProductsRequired = 'اختار منتج واحد على الأقل أو خلّيه على كل المنتجات';
const kDiscountProductsTip = 'اختار منتجات معينة يتطبق عليها الخصم، أو خلّيه على كل المنتجات. في الأوردر الخصم بيتحسب على الأصناف المختارة بس.';
const kSelectAll = 'اختيار الكل';
const kDiscountMaxTip = 'اختياري: أكبر مبلغ يخصمه هذا الخصم من الطلب الواحد (ج.م)';
const kDiscountMinTip = 'اختياري: الخصم يتطبق بس لو إجمالي الأصناف وصل المبلغ ده (ج.م)';
const kInternalNameOptional = 'اسم داخلي (اختياري)';
const kDiscountValueEmpty = 'اكتب قيمة الخصم';
const kDiscountLimitsInvalid = 'الحد الأدنى والحد الأقصى لازم يكونوا رقم أكبر من صفر (أو سيبهم فاضيين)';
const kDiscountAllStoresTip = 'الخصم هيتطبق على كل منتجات كل المتاجر.';
const kConditions = 'الشروط';
const kStoreNoProducts = 'المتجر ده مفيهوش منتجات';
const kFundedByStore = 'المطعم (شعار المطعم)';
const kPercentRangeInvalid = 'النسبة لازم تكون من 1 لـ 99';
const kNoSchedule = 'بدون موعد';
const kDiscountEdit = 'تعديل الخصم';
const kMin = 'حد أدنى';
const kMax = 'حد أقصى';
const kDiscountNew = 'خصم جديد';
const kFundedBySahaba = 'سحابة (شعار سحابة)';
const kDiscountConditionsTip = 'شروط اختيارية: حد أدنى لإجمالي الأصناف عشان الخصم يتطبق، وحد أقصى لمبلغ الخصم في الطلب الواحد، ومواعيد بداية ونهاية.';
const kDiscountFundedBy = 'صاحب الخصم';
const kDiscountFixedPerItem = 'قيمة الخصم من سعر كل منتج (ج.م)';
const kAllStores = 'كل المتاجر';
const kAllProducts = 'كل المنتجات';
const kDiscountsIntroTip = 'كل خصم مفعّل بيظهر كشارة على كارت المتجر وفي صفحته: أول 3 شارات بتظهر والباقي بيتلم في شارة "+N". نص الشارة اللي بتكتبه هو اللي العميل بيقراه، والخصم نفسه بيتطبق على أسعار الأصناف اللي تختارها (أو كل المنتجات). خانة "صاحب الخصم" تحدد الشعار على كارت الخصم داخل صفحة المطعم (شعار المطعم أو شعار سحابة).';
const kTextColor = 'لون النص';
const kDiscountDeleteConfirm = 'مسح الخصم؟';
const kDiscountsEmpty = 'مفيش خصومات';
const kNoProductByName = 'مفيش منتج بالاسم ده';
const kFundedByStoreShort = 'ممول من المطعم';

// مصدر الخصم: مين عمله — من لوحة التاجر ولا من لوحة المنصة.
// التاجر والأدمن بيكتبوا فى نفس جدول discounts، والفرق بيتعرف من سجل التدقيق.
const kSourceLabel = 'المصدر / مين عمله';
const kSourceMerchant = 'لوحة التاجر';
const kSourcePlatform = 'لوحة المنصة';
const kSourceUnknown = 'مصدر غير مسجل';
const kFundedBySahabaShort = 'ممول من سحابة';
const kSelectedProducts = 'منتجات مختارة';
const kDiscountPercent = 'نسبة الخصم (1 - 99)';
const kBadgeTextEn = 'نص الشارة بالإنجليزي (فاضي = تلقائي)';
const kBadgeTextArAuto = 'نص الشارة بالعربي (فاضي = تلقائي)';
const kBadgeTextAutoTip = 'نص الشارة هو اللي العميل بيقراه على كارت المتجر وصفحته. فاضي = نص تلقائي من قيمة الخصم.';
const kDiscountFundedByTip = 'يحدد الشعار الذي يظهر على كارت الخصم داخل صفحة المطعم';
const kIncludes = 'يشمل';

// ===== features/ads =====
const kAdsMinDays = 'أقل عدد أيام للحملة';
const kCreate = 'إنشاء';
const kRefundLogged = 'اتسجل الاسترداد';
const kCollectionLogged = 'اتسجل التحصيل';
const kCampaignCreated = 'اتعملت الحملة';
const kPickStoreAndCategory = 'اختار المتجر والتصنيف';
const kRefund = 'استرداد';
const kDaysInvalid = 'اكتب عدد أيام صحيح';
const kCampaigns = 'الحملات';
const kLedger = 'الدفتر';
const kLedgerEmpty = 'الدفتر فاضى';
const kReasonRequiredDash = 'السبب — إجبارى';
const kCollectedAmount = 'المبلغ المحصّل';
const kReferenceRequired = 'المرجع (رقم التحويل أو الإيصال) — إجبارى';
const kReferenceRequiredTip = 'المرجع إجبارى — مفيش تحصيل من غيره';
const kReferenceAndReasonRequired = 'المرجع والسبب إجباريين';
const kReferenceRequiredShort = 'المرجع — إجبارى';
const kConfirmCollection = 'تأكيد تحصيل';
const kCollectionDateHint = 'تاريخ التحصيل (اختيارى) YYYY-MM-DD';
const kCollect = 'تحصيل';
const kAdsPriceTip = 'تعديل السعر العام من شاشة الإعدادات، والسعر الخاص من كارت المتجر.';
const kCampaignNew = 'حملة جديدة';
/// إجمالي الحملة = عدد الأيام × سعر اليوم (بيتحسب للعرض من نفس رقم السيرفر).
const kAdsCampaignTotal = 'الإجمالي';
const kFinished = 'خلصت';
const kDailyPrice = 'سعر اليوم لكل تصنيف';
const kRunning = 'شغالة';
const kDaysCount = 'عدد الأيام';
const kLoadingStores = 'لسه بيحمّل المتاجر والتصنيفات';
const kRefundAmount = 'مبلغ الاسترداد';
const kStoresWithCustomPrice = 'متاجر عندها سعر خاص';
const kAwaitingCollection = 'مستنية تحصيل';
const kCampaignsEmpty = 'مفيش حملات لسه';
const kNoEntries = 'مفيش قيود';
const kCancelledF = 'ملغية';

// ===== features/plans =====
const kPlanMaxOrdersMonth = 'أقصى عدد طلبات في الشهر';
const kPlanMaxProducts = 'أقصى عدد منتجات';
const kPlanMaxProductsInvalid = 'أقصى عدد منتجات لازم يكون 1 أو أكتر (أو سيبه فاضي)';
const kPlanHomePriority = 'أولوية الظهور في الرئيسية';
const kPlanGraceMax = 'أيام السماح لحد 60 يوم';
const kPlanGraceDays = 'أيام سماح بعد النهاية';
const kPlanNameEnTip = 'اختياري. للاستخدام لو احتجنا نعرض الاسم بالإنجليزي.';
const kPlanMinMonthlyTip = 'اختياري. لو إجمالي النسب والرسوم في الشهر أقل منه، الفرق بيتضاف لحساب المتجر في آخر الشهر (بيتحسب بالتناسب لو الاشتراك بدأ أو اتغير في نص الشهر). سيبه 0 لو مش عايزه.';
const kPlanNoteTip = 'اختياري. ملاحظة داخلية تفكرك الباقة دي لمين.';
const kPlanNameEn = 'اسم الباقة (إنجليزي)';
const kPlanNameAr = 'اسم الباقة (عربي) *';
const kPlanNameRequired = 'اسم الباقة مطلوب';
const kPlanTypeSubPlusPercent = 'اشتراك شهري + نسبة';
const kPlanTypeFixed = 'اشتراك شهري ثابت';
const kPlanTypeSubPlusPercentTip = 'اشتراك شهري صغير + نسبة أقل من كل طلب يتسلّم. الاتنين بيتسجلوا في كشف الحساب.';
const kPlanInternalNameTip = 'الاسم اللي هتشوفه إنت في الأدمن.';
const kPlansIntroTip = 'الباقة هي اتفاق بيتسجل على المتجر: بيدفع كام، وبيتحاسب إزاي، وبياخد إيه. كل الأرقام من عندك وتقدر تعدلها في أي وقت (التعديل بيسري على الاشتراكات الجديدة والتجديد، والاشتراكات الشغالة بتفضل بشروطها اللي اتفقتوا عليها).';
const kPlanAutoRenewOff = 'التجديد التلقائي ملغي: الاشتراك بيتجدد يدوي من شاشة الاشتراكات.';
const kPlanListOrder = 'الترتيب في القائمة';
const kPlansTitle = 'الخطط';
const kOnlinePaymentLabel = 'الدفع أونلاين (فيزا ومحفظة)';
const kPlanOverCapFee = 'الرسم على كل طلب فوق السقف (ج.م)';
const kPlanMonthlyPrice = 'السعر الشهري (ج.م)';
const kPlanDeliveryByCourierTip = 'الطلب اتوصّل بمندوب سحابة: في الكاش: قبض من العميل ثمن الأكل + التوصيل ودفع للمتجر ثمن الأكل عند الاستلام. في الأونلاين مدفعش ولا قبض حاجة. الرسوم دي بتاعت سحابة فمبيتسجلش على المتجر حاجة (القيمة 0).';
const kPlanMinMonthlyTopUpTip = 'الفرق اللي اتضاف عشان المتجر يوصل للحد الأدنى الشهري.';
const kColorHexInvalid = 'اللون لازم يكون كود زي #0F6944';
const kPlanFeaturesTip = 'اللي المتجر بياخده من الباقة دي. كلها اختيارية. بتسري على المتاجر المشتركة فورا.';
const kPlanFixedPerOrderTip = 'المبلغ الثابت لكل طلب في باقة النسبة + مبلغ ثابت.';
const kPlanTypeFixedTip = 'المتجر بيدفع مبلغ ثابت كل شهر مهما كان عدد طلباته. المبلغ بيتسجل في كشف حسابه أول ما الاشتراك يبدأ أو يتجدد.';
const kPlanOverCapContinueTip = 'المتجر بيكمل شغل عادي، وكل طلب بعد السقف بيتسجل عليه الرسم اللي تحدده تحت لما يتسلّم.';
const kPlanOverCapBlockTip = 'المتجر مش بيستقبل طلبات جديدة لحد الشهر الجديد، والعملاء يشوفوه مقفول. الطلب الملغي بيفضي مكان.';
const kPlanOverCapBlock = 'المتجر يقفل للطلبات الجديدة';
const kPlanDurationSection = 'المدة والتجديد';
const kPlanPercentInvalid = 'النسبة لازم تكون بين 0 و 100';
const kPlanFoodPercent = 'النسبة من سعر الأكل (%)';
const kPlanNew = 'باقة جديدة';
const kPlanDefaultsTip = 'بتتحدد وقت تعيين الاشتراك، والأرقام هنا هي الافتراضي.';
const kPlanCommissionTip = 'بتتحسب على كل طلب يتسلّم فقط. مثال: 5 يعني 5%. الطلب الملغي مفيش عليه حاجة.';
const kPlanDefaultPickTip = 'بتظهر مختارة تلقائيا لما تعين الباقة لمتجر. تقدر تغيرها وقتها.';
const kPlanDataSection = 'بيانات الباقة';
const kPlanSubscriptionFeeTip = 'بيتحسب على المدة كلها وقت بدء الاشتراك أو تجديده. سيبه 0 لو الباقة من غير اشتراك مدفوع (زي الباقة الأساسية).';
const kPlanRecordedOnDelivery = 'بيتسجل على الطلب لما يتسلّم.';
const kPlanAddedAbovePercent = 'بيتضاف على كل طلب يتسلّم فوق النسبة.';
const kPlanOrderCapTip = 'بيتعد كل الطلبات غير الملغية من أول الشهر (أو من بداية الاشتراك لو بدأ في نص الشهر).';
const kPlanYearlyDiscountTip = 'بينطبق لما المدة 12 شهر أو أكتر. مثال: 10 يعني السنة بسعر 10.8 شهر. سيبه 0 لو مفيش خصم.';
const kPlanMaxOrdersTip = 'تحدد أقصى عدد طلبات في الشهر للباقة دي. سيب الخانة فاضية لو مفيش سقف.';
const kSettlementReceiveCash = 'تسوية (استلام فلوس)';
const kPlanEdit = 'تعديل الباقة';
const kManualAdjustmentEntryTip = 'تعديل كتبته بنفسك (زيادة أو خصم) مع سبب.';
const kManualAdjustment = 'تعديل يدوي';
const kMinMonthlyTopUp = 'تكملة الحد الأدنى';
const kPlanMinMonthly = 'حد أدنى شهري (ج.م)';
const kPlanYearlyDiscount = 'خصم الاشتراك السنوي (%)';
const kLedgerSahabaDiscountTip = 'خصم على الطلب دفعته سحابة للعميل. بيرجع للمطعم بالكامل، فبيظهر بالسالب وبيقلل المستحق عليه.';
const kLedgerSahabaDiscount = 'خصم ممول من سحابة';
const kPlanNewLegacy = 'خطة جديدة';
const kPlanTypeTip = 'ده أهم اختيار: المتجر هيتحاسب إزاي.';
const kLedgerFixedFee = 'رسم ثابت على طلب';
const kLedgerOverCapFee = 'رسم طلب فوق السقف';
const kPlanOverCapFeeTip = 'رسم على الطلبات اللي عدّت سقف الشهر في الباقات اللي سقفها بالرسم.';
const kLedgerSubscriptionFee = 'رسوم اشتراك';
const kLedgerGatewayFee = 'رسوم بوابة دفع على طلب إلكتروني';
const kLedgerDeliveryFee = 'رسوم توصيل سحابة';
const kPlanHomePriorityTip = 'رقم أكبر = المتجر يظهر أعلى في القايمة (قبل الأقرب). 0 = ترتيب عادي حسب المسافة.';
const kPlanListOrderTip = 'رقم صغير يظهر أول. سيبه فاضي لو مش فارق.';
const kLedgerFoodCreditTip = 'سحابة قبضت ثمن الأكل من العميل: إما متجر شريك (المندوب قبض ومدفعش للمتجر حاجة) أو طلب اتدفع أونلاين (فيزا/محفظة). لو المتجر هو اللي وصّل بيتضاف رسم التوصيل كمان. المبلغ بيتجمع للمتجر عند سحابة ويتحوله آخر الشهر، فبيظهر بالسالب.';
const kPlanPriceForDurationTip = 'سعر الاشتراك عن المدة (بعد خصم السنة لو فيه).';
const kPlanMonthlyCap = 'سقف الطلبات الشهري (اختياري)';
const kPlanCapInvalid = 'سقف الطلبات لازم يكون 1 أو أكتر (أو سيبه فاضي)';
const kPlanBadgeEn = 'شارة الباقة (إنجليزي)';
const kPlanBadgeAr = 'شارة الباقة (عربي)';
const kPlanBillingType = 'طريقة الحساب';
const kPlanGraceDaysTip = 'عدد الأيام اللي المتجر يفضل فيها شغال بعد انتهاء الاشتراك قبل ما يتقفل. الافتراضي 0 يعني يتقفل فورا.';
const kPlanMaxProductsEmptyTip = 'فاضي = من غير حد. لو المتجر وصل للحد مش هيقدر يضيف منتج جديد.';
const kLedgerFoodCredit = 'فلوس أكل للمتجر عند سحابة';
const kLedgerCashReceivedTip = 'فلوس استلمتها من المتجر، بتنقص المستحق.';
const kPlanNumberFieldInvalid = 'فيه خانة رقمية مكتوب فيها حاجة مش رقم';
const kPlanBadgeBgTip = 'كود لون زي #0F6944. فاضي = لون الموقع الافتراضي.';
const kPlanBadgeTextColorTip = 'كود لون زي #FFFFFF. فاضي = أبيض.';
const kNoNumbersYet = 'لسه من غير أرقام';
const kPlanWhenCapReached = 'لما السقف يخلص';
const kPlanOnlinePaymentOffTip = 'لو قفلته، المتجر بياخد كاش بس مهما كانت إعدادات الدفع بتاعته.';
const kPlanActiveToggleTip = 'لو قفلتها مش هتظهر عند تعيين اشتراك جديد، لكن المتاجر المشتركة فيها فعلا بتكمل عادي.';
const kPlanBadgeBg = 'لون خلفية الشارة';
const kPlanFixedPerOrder = 'مبلغ ثابت على كل طلب (ج.م)';
const kPlanNameHint = 'مثال: الباقة الأساسية. بيظهر في قائمة الخطط وعند تعيين الاشتراك.';
const kPlanDefaultMonths = 'مدة الاشتراك الافتراضية (بالشهور)';
const kPlanDefaultMonthsInvalid = 'مدة الاشتراك الافتراضية من 1 إلى 60 شهر';
const kPlanActive = 'مفعّلة';
const kNoNegativeNumbers = 'مفيش أرقام بالسالب';
const kPlanTypePercentTip = 'مفيش اشتراك شهري. بتاخد نسبة من سعر الأكل في كل طلب يتسلّم. النسبة بتتحسب من سعر الأكل بعد الخصم والكوبون، من غير التوصيل ورسوم الخدمة.';
const kPlanTypePercentPlusFixedTip = 'مفيش اشتراك شهري. على كل طلب يتسلّم بتاخد نسبة من سعر الأكل + مبلغ ثابت (مثلا 3% + 2 جنيه).';
const kPlansEmpty = 'مفيش خطط';
const kPlanFeatures = 'مميزات الباقة';
const kPlanGatewayFeeNote = 'نسبة + مبلغ ثابت بيتسجلوا على المتجر لكل طلب فيزا/محفظة يتسلّم، من نفس أساس العمولة. النسب بتتعيّن لكل متجر من فورمه (قسم التوصيل والفلوس).';
const kPlanTypePercentPlusFixed = 'نسبة + مبلغ ثابت على كل طلب';
const kPlanPercentBaseTip = 'نسبة الباقة من سعر الأكل بعد خصومات المطعم والكوبون. خصومات سحابة مبتحسبش على المطعم: بترجعله كاملة.';
const kPlanTypePercent = 'نسبة من المبيعات';
const kPlanPercentPerOrder = 'نسبة من طلب';
const kPlanBadgeTextTip = 'نص يظهر على كارت المتجر في موقع العميل، جنب الشارة العادية. فاضي = مفيش شارة. مثال: مميز.';
const kPlanBadgeEnTip = 'نفس الشارة للعميل اللي بيستخدم الإنجليزي.';
const kPlanType = 'نوع الباقة';
const kPlansPageTip = 'هنا بتعمل أنواع الباقات اللي بتبيعها للمتاجر: اشتراك شهري ثابت بمستويات، نسبة من المبيعات، نسبة + مبلغ على الطلب، أو اشتراك + نسبة، وتحدد مميزات كل باقة وسقف الطلبات. تعيين الباقة لمتجر بيتم من صفحة المتاجر > الاشتراك، ومتابعة المستحقات من صفحة الحسابات.';
const kDescription = 'وصف';
const kPlanOverCapPayFee = 'يكمل ويدفع رسم على كل طلب زيادة';

// ===== features/reports =====
const kReportItemsSold = 'أصناف اتباعت';
const kReportPeakHours = 'أوقات الذروة';
const kReportItemsSoldDesc = 'أي صنف بيبيع أكتر وأقل في كل متجر — الكمية والإيراد وعدد الطلبات.';
const kReportTotalPieces = 'إجمالي القطع';
const kReportCouponsCostDesc = 'إجمالي خصم الكوبونات في طلبات الشهر المُسلَّمة — دي التكلفة الفعلية على سحابة.';
const kReportItemsRevenue = 'إيراد الأصناف';
const kReportSearchHint = 'ابحث عن تقرير...';
const kReportCouponsUsageDesc = 'استخدام كل كوبون في الشهر وتكلفته الفعلية (خصمه في الطلبات المُسلَّمة) مقابل إجمالي قيمة الطلبات اللي جهت بيه.';
const kReportCouponsCardDesc = 'استخدام كل كوبون وتكلفته الفعلية على سحابة.';
const kReportMonthUses = 'استخدامات الشهر';
const kReportCancellations = 'الإلغاءات';
const kMonday = 'الاثنين';
const kReportGroupMarketing = 'التسويق';
const kMonthlyAccounts = 'الحسابات الشهرية';
const kNextMonth = 'الشهر اللي بعده';
const kPrevMonth = 'الشهر اللي فات';
const kPrevMonthNote = 'الشهر اللي قبله بنفس القاعدة للمقارنة.';
const kReportCancellationsDesc = 'الطلبات اللي حالتها ملغي — من العميل أو المتجر أو انتهاء مهلة الدفع.';
const kReportDeliveredOrdersDesc = 'الطلبات المُسلَّمة في الشهر الحالي — أساس كل الأرقام المالية.';
const kReportOrdersByHour = 'الطلبات بالساعة';
const kReportOrdersByWeekday = 'الطلبات بيوم الأسبوع';
const kReportOrdersDistributionDesc = 'الطلبات متوزعة إزاي على ساعات اليوم وأيام الأسبوع — لتخطيط المندوبين والعروض.';
const kCommissions = 'العمولات';
const kCancelledByCustomer = 'العميل لغى';
const kReportGroupMoney = 'الفلوس';
const kReportGroupSales = 'المبيعات';
const kInactiveStores = 'المتاجر الخاملة';
const kCancelledByStore = 'المتجر لغى';
const kCancellationRateDesc = 'الملغي من إجمالي طلبات الشهر بالظبط لرقمين عشريين.';
const kPayTimeoutB = 'انتهاء مهلة الدفع';
const kReportCouponsCost = 'تكلفة الكوبونات';
const kReportOrdersDistributionNote = 'توزيع الطلبات غير الملغية على ساعات اليوم وأيام الأسبوع في الشهر المعروض — يساعد في تخطيط المندوبين والعروض.';
const kPlatformIncome = 'دخل المنصة';
const kPlatformIncomeDesc = 'العمولات + رسوم الاشتراكات + رسوم العميل.';

/// الأرقام كلها جاية من private.report_platform_income بالباراميتر الافتراضي
/// (p_include_test = false)، يعنى المتاجر المعلّمة is_test مستثناة من كل السطور.
const kExcludesTestStores = 'بدون متاجر التجربة';
const kIncomeBreakdownDesc = 'دخل سحابة شهر بشهر: العمولات ورسوم الاشتراكات ورسوم التوصيل من دفتر الحسابات المدقق، ورسوم العميل من الطلبات المُسلَّمة. رسوم بوابة الدفع والضريبة معروضة لوحدها لأنها تحصيل لطرف تالت مش دخل.';
const kIncomeBreakdownDescShort = 'دخل سحابة شهر بشهر: عمولات واشتراكات ورسوم توصيل ورسوم عميل.';
const kLedgerSubscriptionFeeB = 'رسوم الاشتراكات';
const kGatewayFeesCollected = 'رسوم بوابة الدفع (بتتحصّل وبتتدفع لـPaymob)';
const kTaxCollected = 'ضريبة محصلة (للمصلحة مش لسحابة)';
const kReportMonthOrders = 'طلبات الشهر';
const kReportDeliveredOrders = 'طلبات مُسلَّمة';
const kReportDistinctItemsDesc = 'عدد الأصناف المختلفة اللي اتباعت في طلبات مُسلَّمة الشهر ده.';
const kReportCouponOrdersDesc = 'عدد الطلبات المُسلَّمة اللي اتطبق عليها كوبون في الشهر المعروض.';
const kReportByHourDesc = 'عدد الطلبات غير الملغية في كل ساعة من اليوم (بتوقيت القاهرة) خلال الشهر المعروض. العمود البرتقالي هو ساعة الذروة.';
const kReportByWeekdayDesc = 'عدد الطلبات غير الملغية في كل يوم من الأسبوع خلال الشهر المعروض. العمود البرتقالي هو أكثر يوم عليه طلبات.';
const kNotSetB = 'غير محدد';
const kReportStoreBalancesDesc = 'كشف حساب كل متجر في الشهر: مستحق لك عليه ولا ليه عندك.';
const kAllReports = 'كل التقارير';

// ===== features/billing =====
const kLatestEntries = 'آخر الحركات';
const kApril = 'أبريل';
const kAugust = 'أغسطس';
const kOctober = 'أكتوبر';
const kStoreBalanceTotalTip = 'إجمالي كل اللي اتسجل على المتجر ناقص التسويات. لو 0 يبقى الحساب متصفي.';
const kRecorded = 'اتسجل';
const kBillingNumbersNote = 'الأرقام دي للشهر المعروض فوق بس، ومحسوبة من الطلبات المُسلَّمة وفق قواعد الحساب المعتمدة (العمولة على المبيعات بعد الخصم، وخصومات سحابة بترجع للمتجر كاملة).';
const kSettlementAmountTip = 'الافتراضي هو كل المستحق. غيره لو استلمت جزء.';
const kReasonRequiredBilling = 'السبب (مطلوب)';
const kManualAdjustmentReasonRequired = 'السبب مطلوب في التعديل اليدوي';
const kPartners = 'الشركاء';
const kSubscriptionTermsTip = 'الشروط المتفق عليها مع المتجر وقت بدء الاشتراك.';
const kDeliveredOrdersMoneyTip = 'الطلبات اللي اتسلّمت للعميل في الشهر المعروض بس — الملغي واللسه شغال مش بيدخل في أي رقم مالي.';
const kAmountSigned = 'المبلغ (ج.م) موجب أو سالب';
const kTransferredAmount = 'المبلغ المحوّل (ج.م)';
const kReceivedAmount = 'المبلغ المستلم (ج.م)';
const kAdjustmentNoteTip = 'بيتسجل في الكشف عشان تفتكر ليه اتعدل.';
const kRecordSettlement = 'تسجيل تسوية';
const kRecordSettlementReceive = 'تسجيل تسوية (استلام فلوس)';
const kRecordStorePayout = 'تسجيل دفع للمتجر (تحويل فلوسه)';
const kManualAdjustmentTitle = 'تعديل يدوي على الحساب';
const kSahabaDelivery = 'توصيل سحابة';
const kStoreAccounts = 'حسابات المتاجر';
const kDecember = 'ديسمبر';
const kGatewayFeesLabel = 'رسوم بوابة الدفع';
const kDeliveryFeesTip = 'رسوم توصيل طلبات (توصيل سحابة) المُسلَّمة في الشهر — دي فلوس سحابة.';
const kGatewayFeesTip = 'رسوم شركات الدفع الإلكتروني على المدفوعات الناجحة في الشهر.';
const kSeptember = 'سبتمبر';
const kCashReceivedLogTip = 'سجل الفلوس اللي استلمتها من المتجر. المبلغ بيتخصم من المستحق، ومينفعش يكون أكبر منه.';
const kStorePayoutLogTip = 'سجل الفلوس اللي حولتها للمتجر. المبلغ بيتخصم من المستحق له عند سحابة، ومينفعش يكون أكبر منه.';
const kSahabaPaysStoreTip = 'سحابة بتدفع للمتجر: فلوس الأكل اللي قبضتها من العملاء ناقص العمولة والرسوم. لو 0 يبقى الحساب متصفي.';
const kDeliveredOrdersCount = 'طلبات اتسلّمت';
const kOwedByYou = 'عليك';
const kOrdersCommission = 'عمولة الطلبات';
const kCommissionTip = 'عمولة سحابة من طلبات الشهر المُسلَّمة، محسوبة على مبيعات الأكل بعد خصومات المتجر. خصومات سحابة بترجع للمتجر كاملة ومش بتنقص منه. الرسوم اللي بتتسجل كتسويات يدوية مش داخلة في الرقم ده — بتظهر في رصيد المتجر تحت.';
const kFebruary = 'فبراير';
const kOnlineFoodCashTip = 'فلوس الأكل اللي سحابة قبضتها من العملاء (طلبات أونلاين ومتاجر شريكة) في الشهر ده.';
const kLedgerEntriesTip = 'كل حركة على الحساب من الأحدث للأقدم. الأحمر = مستحق عليه، الأخضر = اتسدد أو اتخصم.';
const kStoreBalancesTip = 'كل متجر تحته رصيده واتجاهه: ليك = المتجر مدين لك، عليك = انت مدين للمتجر (فلوس الأكل الأونلاين والشركاء المتجمعة عندك). اضغط على أي متجر لكشف الحساب التفصيلي وتسجيل تسوية.';
const kManualAdjustmentTip = 'لتصحيح أي حاجة يدويا، زي رد فلوس طلب اتلغى بعد التسليم. اكتب مبلغ موجب لو هتزود على المتجر، وسالب (-) لو هتنقص من حسابه.';
const kOwedToYou = 'ليك';
const kMarch = 'مارس';
const kMay = 'مايو';
const kSettlementAmountInvalid = 'مبلغ التسوية لازم يكون موجب';
const kSettledShort = 'متصفي';
const kAmountSignExample = 'مثال: -50 يخصم 50 جنيه من المستحق.';
const kSettlementNoteExample = 'مثال: كاش، أو تحويل فودافون كاش يوم كذا.';
const kDueToYou = 'مستحق لك';
const kDueToStores = 'مستحق للمتاجر';
const kDueToStoresOnlinePartners = 'مستحق للمتاجر (أونلاين وشركاء)';
const kBillingEmptyMonth = 'مفيش حاجة اتسجلت الشهر ده لسه.';
const kNoEntriesDot = 'مفيش حركات.';
const kStoresNoFilterResults = 'مفيش متاجر بالفلتر ده';
const kMonthSummary = 'ملخص الشهر';
// المتاجر التجريبية مستثناة من أرقام finance_overview، والسطر ده بيقولها بالعدد بدل ما الرقم يبان ناقص من غير سبب.
const kExcludedTestStores = 'مستثنى:';
const kExcludedTestStoresNote = 'متجر تجريبي — مش محسوبين في الأرقام فوق.';
const kExcludedTestStoresTip = 'العدد بيتغير مع إضافة متاجر تجريبية — مش رقم ثابت.';
const kRefundClosed = 'مقفول';
const kWithoutSubscription = 'من غير اشتراك';
const kNovember = 'نوفمبر';
const kJanuary = 'يناير';
const kJuly = 'يوليو';
const kJune = 'يونيو';

// ===== core/widgets =====
const kBadgeTextArWidgets = 'النص بالعربي';
const kBadgeTextEnWidgets = 'النص بالإنجليزي';
const kCode = 'الكود';
const kDefault = 'الافتراضي';
const kBadgeNoTextHidden = 'مفيش نص - مش هتظهر';
const kBadgeLivePreview = 'معاينة مباشرة زي ما هتظهر للعميل';
const kFontWeightLabel = 'سمك الخط';
const kFontWeightHint = 'اختار سمك خط النص جوه الخانة. الافتراضي 800 زي الشكل الحالي.';
const kWeight400 = 'عادي (400)';
const kWeight500 = 'متوسط (500)';
const kWeight600 = 'نص تخين (600)';
const kWeight700 = 'تخين (700)';
const kWeight800Default = 'تخين قوي (800) — الافتراضي';
const kWeight900 = 'أتخن حاجة (900)';
const kColorHint = 'اختار لون جاهز أو اكتب الكود بنفسك. فاضي = اللون الافتراضي.';
const kBackgroundColor = 'لون الخلفية';
const kBackgroundOpacity = 'شفافية الخلفية';
const kOpacityHint = 'حرّك الشريط: 100% لون كامل، وكل ما تقلل الرقم الخلفية بتبقى أشفاف. الشفافية على الخلفية بس، النص بيفضل واضح.';
const kLoadingFirstTime = 'لسه بنحمّل… أول تحميل بعد النشر ممكن ياخد لحظات';
const kPickStoreWidgets = 'اختيار المتجر';
const kSearchStoreHint = 'اكتب رقم المتجر أو اسمه أو تليفونه';
const kNoStoreFound = 'مفيش متجر بالرقم أو الاسم ده';
const kQuestionMark = '؟';
const kUnexpectedError = 'حصل خطأ غير متوقع';
const kCopied = 'اتنسخ';
const kImageLabel = 'الصورة';
const kImageStillLarge = 'الصورة لسه أكبر من 2 ميجا بعد الضغط. جرّب صورة تانية';

// ===== core/network =====
const kCloudDashboardTitle = 'لوحة تحكم سحابة';

// ===== features/auth =====
const kMfaCodeRequired = 'لازم كود التحقق عشان تكمّل';
const kMfaEnrollRequired = 'الحساب ده محتاج تفعيل التحقق بخطوتين قبل ما تدخل اللوحة';
const kResetLinkSentHint = 'لو الإيميل ده مسجل عندنا، هيوصلك لينك تعيّن بيه كلمة سر جديدة خلال دقيقة. لو مش لاقيه: تاب التحديثات أو البريد العشوائى.';
const kEmail = 'الإيميل';
const kPassword = 'كلمة السر';
const kSignIn = 'دخول';
const kForgotPassword = 'نسيت كلمة السر؟';
const kEnterValidEmail = 'اكتب الإيميل صح';
const kResetLinkInfo = 'هنبعتلك لينك على إيميلك تعيّن بيه كلمة سر جديدة. اللينك صالح لمدة ساعة.';
const kEmailNotReceivedHint = 'مش لاقي الإيميل في الصندوق؟ بص في تاب «التحديثات» وفي «البريد العشوائى» — Gmail بيحط إيميلات الحساب هناك ساعات.';
const kResend = 'إرسال تاني';
const kSendLink = 'إرسال اللينك';
const kEnterSixDigits = 'اكتب الـ٦ أرقام كلها';
const kVerifyStep = 'خطوة التحقق';
const kMfaCodeHint = 'افتح تطبيق المصادقة على موبايلك (Google Authenticator) واكتب الـ٦ أرقام اللي ظاهرين دلوقتي.';
const kTwoFactorEnabled = 'التحقق بخطوتين مفعّل';
const kTwoFactorProtected = 'الحساب ده محمى بكلمة السر + كود من تطبيق المصادقة';
const kTwoFactorReEnrollHint = 'لو عايز تفعّله من جديد (موبايل جديد مثلاً)، عطّله الأول وبعدها سجّل عامل جديد.';
const kDisableTwoFactor = 'تعطيل التحقق بخطوتين';
const kTwoFactorActivated = 'التحقق بخطوتين اتفعّل';
const kTwoFactorFutureHint = 'من هنا ورايح، الدخول على اللوحة هيبقى كلمة السر + الكود اللي في تطبيق المصادقة.';
const kEnrollStep1 = '١) افتح Google Authenticator على موبايلك.';
const kEnrollStep2 = '٢) اختار «إضافة حساب» ثم «امسح كود QR» وصوّر الكود ده:';
const kEnrollManualKey = 'مش عارف تصوّره؟ اختار «إدخال مفتاح الإعداد» واكتب المفتاح ده:';
const kEnrollStep3 = '٣) اكتب الـ٦ أرقام اللي هيظهرلك عشان نتأكد إن الإعداد مظبوط:';
const kConfirmAndEnable = 'تأكيد وتفعيل';
const kPasswordMin12 = 'كلمة السر لازم تكون 12 حرف على الأقل';
const kPasswordMismatch = 'كلمتا السر مش متطابقتين';
const kResetPasswordTitle = 'إعادة تعيين كلمة السر';
const kResetMfaWhy = 'الحساب عليه تحقق بخطوتين، فمحتاجين الكود من تطبيق المصادقة قبل ما نحفظ كلمة السر الجديدة.';
const kNewPasswordHint = 'اكتب كلمة سر جديدة للوحة التحكم';
const kNewPassword = 'كلمة السر الجديدة';
const kConfirmPassword = 'تأكيد كلمة السر';
const kResetLinkInvalidHint = 'ارجع لشاشة الدخول واطلب لينك جديد من «نسيت كلمة السر؟».';
const kSavePassword = 'حفظ كلمة السر';
const kBackToSignIn = 'رجوع لتسجيل الدخول';

// ===== features/reports =====
const kItemSales = 'مبيعات الأصناف';
const kItemSalesDesc = 'مبيعات كل صنف في المتجر المختار من الطلبات المُسلَّمة بس (الملغي والشغال مش بيدخل) — الكمية والإيراد وعدد الطلبات، مرتبة من الأعلى للأقل.';
const kOnlinePaymentsDesc = 'كل عمليات الدفع الإلكتروني وحالاتها وأسباب الفشل.';
const kCancelRateDescShort = 'نسبة الإلغاء لكل متجر وأسبابها — مين بيلغي وليه.';
const kCancelRateDesc = 'نسبة الإلغاء لكل متجر في الشهر مع أسبابها: انتهاء مهلة الدفع (30 دقيقة من غير دفع)، إلغاء العميل، أو إلغاء المتجر.';
const kIdleStoresDescShort = 'متاجر شغالة من غير طلبات من فترة — محتاجة متابعة قبل ما تهجر.';
const kIdleStoresDesc = 'متاجر شغالة (مش مقفولة) مفيهاش طلبات غير ملغية من المدة المختارة أو أكتر — دي اللي محتاجة متابعة قبل ما تهجر المنصة.';
const kNoReportFound = 'مفيش تقرير بالاسم ده — جرب كلمة تانية';
const kTotalQtyDesc = 'مجموع الكميات المباعة من كل الأصناف في الطلبات المُسلَّمة.';
const kItemsRevenueDesc = 'مجموع أسعار الأصناف (بعد خصومات الأصناف وقت الطلب) في الطلبات المُسلَّمة — قبل رسوم التوصيل والخدمة.';
const kNoDeliveredSales = 'مفيش مبيعات مُسلَّمة للمتجر ده في الشهر ده';
const kSortedByRevenueDesc = 'مرتبة من الأعلى إيراد للأقل — أول القايمة الأكثر مبيعا وآخرها الأقل.';
const kAllMonthOrdersDesc = 'كل الطلبات اللي اتعملت في الشهر المعروض (بكل حالاتها).';
const kCancelRate = 'نسبة الإلغاء';
const kNoOrdersThisMonth = 'مفيش طلبات في الشهر ده';
const kNoReasonRecorded = 'من غير سبب مسجل';
const kNoCouponsUsed = 'مفيش كوبونات مستخدمة';
const kIdleStores = 'متاجر خاملة';
const kNoOrdersAtAll = 'من غير أي طلب خالص';
const kNeverDeliveredDesc = 'متاجر شغالة معمرها ما استلمت طلب — دي أولوية المتابعة.';
const kNoIdleStores = 'كل المتاجر الشغالة عليها طلبات — مفيش خمول';
const kNeverDelivered = 'معمرها ما استلمت طلب';

// ===== features/couriers =====
const kStaleLocationSuffix = '  (قديم، ممكن التطبيق مقفول أو الـGPS واقف)';
const kSuspendedSuffix = '  (موقوف)';

// ===== features/food_categories =====
const kClosedSuffix = ' (مقفول)';

// ===== features/menu =====
const kHiddenSuffix = '  (مخفي)';

// ===== features/orders =====
const kCommaSeparator = '، ';

// ===== features/plans =====
const kStoppedSuffix = '  (متوقفة)';

// ===== features/restaurants =====
const kFixedAmountPlus = '+ مبلغ ثابت (ج.م)';
const kDayOffTodaySuffix = ' (إجازة النهاردة)';

// ===== app =====
const kExpiredLinkHint = 'اللينك ده منتهي أو اتستخدم قبل كده. اطلب لينك جديد من «نسيت كلمة السر؟» تحت.';

// ---- مناطق التشغيل (٧ ديسمبر ٢٠٢٦): تغطية المنصة كلها كمضلعات ----
const kNavZones = 'مناطق التشغيل';
const kZonesTip = 'المنطقة اللي بتتقفل، العميل اللي جواها مش هيقدر يطلب وبيشوف رسالة إننا مش بنوصّل منطقته لسه. '
    'المناطق دي بتاعة سحابة كلها، مش متجر بعينه: مدى توصيل كل متجر ورسومه زي ما هم.';
const kZonesEmpty = 'مفيش مناطق لسه. اعمل منطقة وحدد كورنرزها على الخريطة.';
const kZoneNew = 'منطقة جديدة';
const kZoneEdit = 'تعديل المنطقة';
const kZoneName = 'اسم المنطقة';
const kZoneTapHint = 'اضغط على الخريطة عشان تحط كورنر. ٣ كورنرز على الأقل، وبترتيب حوالين الشكل.';
const kZoneDragHint = 'وعشان تعدّل كورنر، اسحبه بالإصبع أو بالماوس.';
const kZoneCorners = 'كورنر';
const kZoneOpenLabel = 'مفتوحة';
const kZoneClosedLabel = 'مقفولة';
const kZoneSwitchHint = 'المقفولة بتعتبر العميل اللي جواها بره التغطية لحد ما تفتحها.';
const kZoneUndo = 'امسح آخر كورنر';
const kZoneClearAll = 'امسح الكل';
const kZoneNeed3 = 'محتاج ٣ كورنرز على الأقل عشان المنطقة تتقفل';
const kZoneNameRequired = 'اكتب اسم للمنطقة';
const kZoneOpened = 'المنطقة اتفتحت';
const kZoneClosedMsg = 'المنطقة اتقفلت';
const kZoneDelete = 'مسح منطقة';
const kZoneDeleteBody = 'المسح بيرجّع كل العملاء اللي جواها لبره التغطية فوراً. الطلبات اللي اتعملت خلاص مابتتأثرش.';
const kZoneDeleted = 'المنطقة اتمسحت';

// ---- طلبات الإعلانات (طلبات محتاجة تدخل) ----
const kAdsRequestsTitle = 'طلبات إعلانات مستنية موافقة';
const kAdsRequestDays = 'يوم';
const kAdsRequestSent = 'اتبعت';
const kAdsRequestNote = 'ملاحظة المتجر';
const kAdsRequestApprove = 'موافقة (تحصيل)';
const kAdsRequestReject = 'رفض الطلب';
const kAdsRequestOpen = 'افتح الحملة';
const kAdsRequestApproved = 'الحملة اتفعّلت والتحصيل اتسجل';
const kAdsRequestRejected = 'الطلب اترفض';
const kAdsRequestRejectConfirm = 'رفض طلب الإعلان؟ الطلب هيقف ومش هيتفعّل، والمتجر مش هيتعرض.';
const kNoStoreName = 'متجر';
const kAdsRejected = 'مرفوض';
const kAdsRequestNotPending = 'الطلب مش مستنى موافقة خلاص — حد تعامل معاه.';
const kAdsRequestGone = 'الطلب مش موجود.';
const kAdsFilterAll = 'الكل';
const kAdsFilterPending = 'مستنية';
const kAdsFilterActive = 'شغالة';
const kAdsFilterRejected = 'مرفوضة';
const kAdsFilterFinished = 'خلاص';
/// تابين كانوا ناقصين: الحملة الملغية والموقوفة مالهمش طريق غير «الكل».
const kAdsFilterCancelled = 'ملغية';
const kAdsFilterPaused = 'موقوفة';
const kAdsFilterEmpty = 'مفيش حملات بالحالة دى';
const kAdsCampaignSearchHint = 'اسم أو رقم أو تليفون';
const kAdsCampaignNoMatch = 'مفيش حملات بالبحث ده';
const kAdsRequestSearchHint = 'دوّر باسم المتجر أو رقم المتجر';
const kAdsRequestNoMatch = 'مفيش طلب إعلان بالبحث ده';
const kAdsNewRequestBanner = 'وصل طلب إعلان جديد';
const kAdsNewRequestBannerBody = 'افتح «طلبات محتاجة تدخل» ووافق أو ارفض.';

// ---- سعر توصيل سحابة (سعر العميل لكل محافظة) ----
const kNavCustomerDelivery = 'سعر توصيل سحابة';
const kCustomerDeliveryTitle = 'سقف المسافة';
const kCustomerDeliveryTip = 'ده سعر العميل لما سحابة هي اللي بتوصّل: الرسم الثابت + سعر الكيلو × المسافة. أجر المندوب حاجة تانية خالص في شاشة «أجر المندوب»، ومفيش أي حساب مشترك بينهم.';
const kCustomerDeliveryMaxKmLabel = 'أقصى مسافة توصيل (كم)';
const kCustomerDeliveryDefaultTitle = 'الافتراضي (لأي محافظة من غير سعر)';
const kCustomerDeliveryDefaultTip = 'بيتطبق على أي محافظة ملهاش صف بسعر، وعلى أي متجر محافظته مش معروفة.';
const kCustomerDeliveryBaseLabel = 'الرسم الثابت (ج.م)';
const kCustomerDeliveryPerKmLabel = 'سعر الكيلو (ج.م)';
const kCustomerDeliveryBaseShort = 'ثابت';
const kCustomerDeliveryPerKmShort = 'الكيلو';
const kCustomerDeliveryByGovTitle = 'سعر كل محافظة';
const kCustomerDeliveryByGovTip = 'اللي بيتحسب للعميل فعلاً في المحافظة دي. الفاضي معناه إنه واخد الافتراضي.';
const kCustomerDeliveryMaxKmInvalid = 'سقف المسافة: اكتب رقم صحيح أكبر من صفر';
const kCustomerDeliveryRateInvalid = 'كل الأسعار لازم أرقام صحيحة (0 أو أكتر)';
const kCustomerDeliverySaved = 'أسعار توصيل العميل اتحفظت';

// ---- ليبـل رسوم التوصيل في الشاشات المالية ----
// القاعدة (قرار 2026-12-07): الليبل يتبع مين بيوصّل. متجر بيوصّل بنفسه فلوسه مش فلوس سحابة،
// فمفيش كلمة «سحابة» على رقم توصيل مجمّع مش معروف مين وصّله.
const kDeliveryFeesCollected = 'رسوم التوصيل المحصّلة';
const kDeliveryFeesCollectedTip = 'كل رسوم التوصيل المحصّلة على الطلبات المُسلَّمة في الشهر، سواء المتجر وصّل بنفسه أو سحابة وصّلت. فلوس المتجر اللي بيوصّل بنفسه مش دخل سحابة.';
// ---- وضوح أرقام الفلوس (قرار 2026-12-07) ----
const kRefundWillReturn = 'هيترجع للعميل';
const kReviewScopeAllStores = 'على كل المتاجر';
const kRefundsTotal = 'إجمالي المستردات';
const kLedgerBalancesScope = 'الصناديق دي من غير الطلب المفتوح (لو فيه)';
const kLedgerEntriesLimit = 'الحركات تحت: آخر ١٠٠ حركة';

// ---- استثناءات أجر المندوب في الحالات غير الناجحة (courier_pay_exception:*) ----
const kCourierPayExceptionTitle = 'الحالات غير الناجحة (استثناءات)';
const kCourierPayExceptionTip = 'ده أجر المندوب لما الطلب مايكملش: فشل بعد الاستلام، أو إلغاء بعد الإسناد، أو فشل قبل الاستلام. الأرقام دي منفصلة تمامًا عن سعر التوصيل اللي العميل بيدفعه، ومفيش أي مقارنة بينهم.';
const kCourierPayExceptionDefault = 'الافتراضي لكل المحافظات';
const kCourierPayExceptionInherit = 'أي محافظة ملهاش استثناء خاص بيها واخدة الافتراضي ده.';
const kCourierPayExceptionEmpty = 'مفيش صفوف استثناء لسه — احفظ الافتراضي أو ضيف محافظة.';
const kCourierPayExceptionNumbersInvalid = 'راجع الأرقام الأربعة: لازم 0 أو أكتر في كل خانة.';
const kCourierPayExceptionAddGov = 'ضيف استثناء لمحافظة';
const kCourierPayExceptionPickupKm = 'كيلو الاستلام';
const kCourierPayExceptionPickupFee = 'رسم الاستلام';
const kCourierPayExceptionOutboundKm = 'كيلو الخروج للعميل';
const kCourierPayExceptionReturnKm = 'كيلو الرجوع';

// ===== features/settings — الضريبة ونافذة القبول والاشتراكات والمديونية =====
const kSettingsTaxTitle = 'الضريبة على الفاتورة';
const kSettingsTaxTip = 'نسبة الضريبة الافتراضية اللي بتتضاف على الفاتورة للمتاجر اللي ملهاش نسبة خاصة في فورمها. بتتطبق على الطلبات الجديدة بعد الحفظ، مفيش تحصيل رجعي.';
const kSettingsTaxLabel = 'نسبة الضريبة %';
const kSettingsTaxInvalid = 'نسبة الضريبة لازم تكون رقم من 0 لـ 100';
const kSettingsAcceptTitle = 'مدة قبول المتجر للطلب';
const kSettingsAcceptTip = 'المدة اللي المتجر بيلاقي فيها الطلب على شاشته ويقبله، بالدقايق.';
const kSettingsAcceptLabel = 'المدة بالدقايق (1 - 120)';
const kSettingsAcceptMinutesInvalid = 'مدة قبول الطلب لازم تكون عدد دقايق من 1 لـ 120';
const kSettingsSubsTitle = 'الاشتراكات والمديونية';
const kSettingsSubsTip = 'أيام السماح: المدة اللي الاشتراك بيفضل شغال بعد تاريخ انتهائه قبل ما يتوقف. سقف المديونية: أقصى مبلغ المتجر يقدر يوصله مديونية لسحابة قبل ما الطلبات تتوقف.';
const kSettingsGraceLabel = 'أيام السماح (افتراضي)';
const kSettingsGraceDaysInvalid = 'أيام السماح لازم تكون عدد صحيح من 0 لـ 90';
const kSettingsDebtCapLabel = 'سقف مديونية المتجر (ج.م)';
const kSettingsDebtCapInvalid = 'سقف المديونية لازم يكون رقم 0 أو أكتر';
const kSettingsKeysRejected = 'السيرفر محفظش المفاتيح دي (مش مسموحة في admin/settings): ';
const kSettingsEmptyNotSaved = 'الحقل الفاضى مش بيتحفظ — بيفضل زي ما هو على السيرفر.';

// ===== features/overview =====
const kOverviewPartial = 'مش جاي من السيرفر: ';

// ===== restaurants: accepts_delivery =====
const kStoreAcceptsDelivery = 'العميل يقدر يطلب توصيل';
const kStoreAcceptsDeliveryTip = 'مقفول = استلام من الفرع بس: موقع العميل مش بيعرض اختيار التوصيل ولا سعر التوصيل، والطلب بيتبني على الاستلام.';

// ===== restaurants: show_delivery_to_merchant =====
const kShowDeliveryToMerchant = 'حقول التوصيل ظاهرة للتاجر';
const kShowDeliveryToMerchantTip = 'مفتوح = تطبيق التاجر بيعرض الرسم الثابت وسعر الكيلو وأقصى مسافة ويقدر يعدّلهم. مقفول = مش بيشوفهم ولا بيقدر يعدّلهم (بيرد 403)، والتعديل من اللوحة هنا بس.';
const kShowDeliveryToMerchantAdminNote = 'السويتش ده بيتحكم في تطبيق التاجر بس: مقفول = التاجر مش شايف حقول التوصيل ومش بيقدر يعدّلها. حقول السعر تحت ظاهرة هنا في لوحة الأدمن في كل الحالات، لأنك اللي بتضبطها.';

// ===== features/financial_settings: شاشة الإعدادات المالية (قراءة بس) =====
const kNavFinancialSettings = 'الإعدادات المالية';
const kFinNote =
    'كل رقم مالي هنا مصدره إعداد في المنصة، والتعديل بيحصل من الشاشة اللي جنبه. الخمسة أرقام اللي ملهاش شاشة تانية بتتعدّل من كارت «أرقام ملهاش شاشة تانية» فوق.';
const kFinKeyLabel = 'المفتاح';
const kFinGoEdit = 'روح للتعديل';
const kFinEditedHere = 'بتتعدّل من كارت «أرقام ملهاش شاشة تانية» في نفس الشاشة';
const kFinEditCardTitle = 'أرقام ملهاش شاشة تانية';
const kFinEditCardTip =
    'الخمسة دول مفيش شاشة بتحررهم غير دي، فالتعديل هنا مباشر على platform_settings. كل حفظ بيتسجل في سجل العمليات: مين عدّل وامتى والقيمة القديمة والجديدة.';
const kFinErrNumber = 'اكتب رقم صحيح';
const kFinErrNegative = 'الرقم مش ممكن يكون سالب';
const kFinErrMinDays = 'أقل عدد أيام لازم 1 على الأقل';
const kFinErrMaxKm = 'أقصى مسافة لازم تكون أكبر من صفر';
const kFinErrTitleLong = 'العنوان أطول من 60 حرف';
const kFinInheritsDefault = 'بياخد القيمة الافتراضية';
const kFinDefaultRate = 'القيمة الافتراضية';
const kFinMaxKm = 'أقصى مسافة';
const kFinMissingKm = 'المسافة الناقصة تُحسب كـ';

const kFinGroupFees = 'رسوم العميل';
const kFinGroupFeesTip = 'اللي العميل بيدفعه على الطلب: نسبة من قيمة الطلب + مبلغ ثابت. الرسوم المخصصة لمحافظة بتستبدل الاتنين للمحافظة دي.';
const kFinCustomerPct = 'نسبة رسوم العميل';
const kFinCustomerFixed = 'رسم العميل الثابت لكل طلب';
const kFinCustomerByGov = 'رسوم مخصصة لمحافظة';
const kFinCustomerByGovNone = 'مفيش — كل المحافظات على النسبة والثابت فوق';
String kFinCustomerByGovCount(int n) => '$n محافظة برسوم مختلفة';

const kFinGroupGateway = 'رسوم البوابة';
const kFinGroupGatewayTip = 'رسوم بوابة الدفع: نسبة + مبلغ ثابت على كل عملية.';
const kFinGatewayPct = 'نسبة رسوم البوابة';
const kFinGatewayFixed = 'رسم البوابة الثابت';

const kFinGroupTax = 'الضريبة';
const kFinGroupTaxTip = 'نسبة الضريبة الافتراضية على الفاتورة. صفر = مفيش ضريبة.';
const kFinTaxPct = 'نسبة الضريبة';

const kFinGroupAds = 'الإعلانات';
const kFinGroupAdsTip = 'سعر يوم الإعلان لتصنيف واحد، وسعر بلوك كل التصنيفات، وأقل عدد أيام قبل ما الإعلان ينشر.';
const kFinAdsDailyPrice = 'سعر اليوم لتصنيف واحد';
const kFinAdsAllPrice = 'سعر اليوم لكل التصنيفات';
const kFinAdsMinDays = 'أقل عدد أيام للإعلان';
const kFinAdsBlockTitle = 'عنوان بلوك الإعلانات';
const kFinAdsBlockTitleEmpty = 'بدون عنوان';

const kFinGroupCustomerDelivery = 'توصيل العميل — لكل محافظة';
const kFinGroupCustomerDeliveryTip =
    'ده سعر العميل بس لما سحابة هي اللي بتوصّل: مبلغ ثابت + سعر لكل كم. أجر المندوب في قسم تاني بحساب مختلف — مفيش مقارنة بينهم.';
const kFinGroupCourierPay = 'أجر المندوب — لكل محافظة';
const kFinGroupCourierPayTip = 'ده أجر المندوب: استلام + سعر الكيلو + أجر التوصيل + سعر الأوردر. مش سعر العميل.';
const kFinPayPickup = 'استلام';
const kFinPayPickupPerKm = 'استلام';
const kFinPayDeliveryPerKm = 'توصيل';
const kFinPayDeliveryFee = 'أجر التوصيل';
const kFinPayOrderFee = 'سعر الأوردر';

const kFinGroupLimits = 'حدود ومديونية';
const kFinGroupLimitsTip = 'سقف مديونية المتجر، وأيام السماح بعد انتهاء الاشتراك.';
const kFinDebtCap = 'سقف مديونية المتجر';
const kFinGraceDays = 'أيام السماح بعد انتهاء الاشتراك';

// ===== features/merchant_money: دفتر حركة الفلوس بين التاجر والمنصة =====
const kMoneySectionTitle = 'حركة الفلوس';
const kMoneySectionTip =
    'كل حركة بتتسجل مرة واحدة ومبتتعدّلش ومبتتمسحش. لو فيه غلط في مبلغ، التصحيح بيبقى حركة جديدة في الاتجاه المعاكس وملاحظتها بتقول إنها تصحيح.';
const kMoneyDirToSahabaLabel = 'التاجر دفع لنا';
const kMoneyDirToMerchantLabel = 'دفعنا للتاجر';
const kMoneyMethodBank = 'تحويل بنكي';
const kMoneyMethodWallet = 'فودافون كاش';
const kMoneyMethodCash = 'كاش في المكتب';
const kMoneyMethodOther = 'أخرى';
const kMoneyAmountLabel = 'المبلغ';
const kMoneyMethodLabel = 'الطريقة';
const kMoneyReferenceLabel = 'المرجع';
const kMoneyDateLabel = 'التاريخ';
const kMoneyNoteLabel = 'ملاحظة';
const kMoneyPeriodLabel = 'الشهر';
const kMoneyAmountInvalid = 'اكتب مبلغ أكبر من صفر';
const kMoneyReferenceRequired = 'المرجع مطلوب — مفيش حفظ من غير مرجع';
const kMoneyReferenceTooLong = 'المرجع أطول من ١٢٠ حرف';
const kMoneyDateInvalid = 'التاريخ مش مفهوم';
const kMoneyPeriodInvalid = 'اكتب الشهر بصيغة سنة-شهر، مثال 2027-01';
const kMoneyDuplicateReference = 'المرجع ده متسجل قبل كده في نفس الاتجاه';
const kMoneyCarryExists = 'فيه ترحيل مسجل للشهر ده بالفعل';
const kMoneyDirectionRequired = 'الاتجاه مطلوب';
const kMoneyTotalToSahaba = 'إجمالي اللي التاجر دفعه';
const kMoneyTotalToMerchant = 'إجمالي اللي دفعناه للتاجر';
const kMoneyEmpty = 'مفيش حركات مسجلة';
const kMoneyCarryButton = 'رحّل للشهر الجاي';
const kMoneyCarryTitle = 'ترحيل رصيد للشهر الجاي';
const kMoneySaved = 'اتسجلت الحركة';

/// سداد صف تسوية موجود (20261208064000): الطريقة والمرجع والتاريخ على الصف نفسه.
const kSettlementNotPaid = 'غير مسددة';
const kSettlementPayButton = 'تسجيل الدفع';
const kSettlementPaidSaved = 'اتسجل الدفع والتسوية اتقفلت';
const kLinkedPaymentLabel = 'الدفعة المرتبطة';
const kSettlementPayTip =
    'التسوية دي لسه مفتوحة. سجّل الطريقة والمرجع والتاريخ — القيد المقابل بيتكتب في دفتر المتجر أوتوماتيك.';
const kSettlementPayAmountLabel = 'قيمة التسوية';
const kMoneyCarrySaved = 'اتسجل الترحيل';
const kMoneyNoEditNote = 'الدفتر مش بيتعدّل: التصحيح حركة جديدة في الاتجاه المعاكس';

// ===== أرقام التوصيل =====
const kNavDeliveryNumbers = 'أرقام التوصيل';
const kDeliveryNumbersTitle = 'أرقام التوصيل';
const kDeliveryNumbersNote =
    'تلات أرقام مستقلة لكل أوردر: اللي العميل دفعه، وأجر المندوب بأجزائه، واللي اتحسب على المتجر. '
    'كل رقم من السيرفر زي ما هو، والشاشة قراءة بس — مفيش أي حساب بينهم.';
const kDeliveryNumbersByOrder = 'بالأوردر';
const kDeliveryNumbersByGov = 'بالمحافظة';
const kDeliveryNumbersFailed = 'مقدرناش نجيب أرقام التوصيل';
const kDeliveryNumbersEmpty = 'مفيش أوردرات في الفترة دي';
const kDeliveryNumbersNoGov = 'من غير محافظة';
const kDeliveryNumbersOrders = 'أوردر';
/// سطر فوق تاب «بالمحافظة»: المجاميع على كل الأوردرات، مش على أول صفحة.
const kDeliveryNumbersGovBasis = 'المجاميع على كل الأوردرات';
const kDeliveryNumbersCustomerPaid = 'العميل دفع';
const kDeliveryNumbersCourierPay = 'أجر المندوب';
const kDeliveryNumbersStoreCharged = 'اللي على المتجر';
const kDeliveryNumbersDelivery = 'توصيل';
const kDeliveryNumbersService = 'خدمة';
const kDeliveryNumbersTotal = 'الإجمالي';
const kDeliveryNumbersOrderFee = 'رسم الأوردر';
const kDeliveryNumbersPickupFee = 'رسم الاستلام';
const kDeliveryNumbersDeliveryFee = 'رسم التسليم';
const kDeliveryNumbersPickupKm = 'كم للاستلام';
const kDeliveryNumbersDeliveryKm = 'كم للتسليم';
const kDeliveryNumbersPartsMissing = 'أجزاء الأجر مش راجعة من السيرفر';
const kDeliveryNumbersNoPayYet = 'لسه مفيش أجر — الأوردر مش مسلّم';
const kDeliveryNumbersCommission = 'عمولة';
const kDeliveryNumbersPlatformDiscount = 'خصم المنصة';
const kDeliveryNumbersKmMissing = 'كيلومترات ناقصة — الأجر اتحسب بمسافة بديلة';
const kDeliveryNumbersGovMissing = 'المحافظة ناقصة — الأجر وقع على التسعير الافتراضي';
const kDeliveryNumbersBeforeFix = 'محسوب قبل تصحيح البيانات — رقمه محفوظ زي ما اتحسب وقت الأوردر';
const kReload = 'تحديث';


// ===== الاسترداد: مين اللي هيتحمّل المبلغ (api v287 بيرفض من غير funded_by) =====
const kRefundFundedBy = 'مين اللي هيتحمّل المبلغ؟';
const kRefundFundedByStore = 'المتجر';
const kRefundFundedBySahaba = 'سحابة';
const kRefundFundedByRequired = 'اختار مين هيتحمّل المبلغ الأول';
const kRefundOrderUntouched = 'الأوردر زي ما هو، مفيش حاجة اتغيرت فيه';
const kRefundInProgress = 'استرداد قيد التنفيذ';

// ===== قيد المندوب: السبب والمرجع إجباريين (api v287) =====
const kEntryReason = 'السبب (١٠ حروف على الأقل)';
const kEntryReference = 'المرجع (٣ حروف على الأقل)';
const kEntryReasonShort = 'السبب لازم ١٠ حروف على الأقل';
const kEntryReferenceShort = 'المرجع لازم ٣ حروف على الأقل';

// ===== /admin/bundle: قسم فشل تحميله =====
const kBundleSectionFailed = 'قسم مش محمّل';

/// أسماء الأقسام اللي بتيجي في `missing` (مفاتيح الـAPI) بالعربي.
/// الشريط بيتكلم عربي، فماينفعش يطبع مفتاح إنجليزي زي `governorates` في نص عربي.
const Map<String, String> kBundleSectionNames = {
  'plans': 'الباقات',
  'governorates': 'المحافظات',
  'areas': 'المناطق',
  'store-types': 'أنواع المتاجر',
  'food-categories': 'تصنيفات الأكل',
  'restaurant-food-categories': 'تصنيفات المتجر',
  'restaurants': 'المتاجر',
  'items-count': 'أعداد الأصناف',
  'subscriptions': 'الاشتراكات',
  'settings': 'الإعدادات',
};

/// اسم عربي عام لأي مفتاح مش في الخريطة — بدل ما يظهر المفتاح الإنجليزي.
const kBundleSectionUnknown = 'بيانات إضافية';

/// اسم القسم اللي فشل تحميله بالعربي. المفاتيح المركّبة زي `<resource>:<id>`
/// بتتاخد بالجزء اللي قبل النقطتين، وأي مفتاح مش معروف بيرجع اسم عام.
String bundleSectionLabel(String key) {
  final k = key.trim();
  final direct = kBundleSectionNames[k];
  if (direct != null) return direct;
  final head = k.split(':').first.trim();
  return kBundleSectionNames[head] ?? kBundleSectionUnknown;
}


// ===== عمولة الطلب في تفاصيل الأوردر (API v291: commission_amount / commission_base) =====
const kOrderCommission = 'عمولة سحابة';
const kCommissionBaseBeforeCoupon = 'الأساس: قبل الكوبون';
const kNoCommissionPlan = 'مفيش خطة عمولة على المتجر';

// ===== كشف حساب المتجر — مكوّنات merchant_due (schema=v2) =====
const kMerchantDueTitle = 'من وين الصافي';
// 2026-12-08: السطور جوّه الكشف بتتكتب بإشارتها (خصم بالسالب، رصيد بالموجب)،
// فالصياغة القديمة «ناقص المستقطعات» كانت بتخلي القارئ يحسب عكس الصافي لما
// المستقطعات تطلع بالموجب (كشف #7: 0 و125.40 والصافي 125.40).
const kMerchantDueTip = 'مبيعات الأكل المستحقة + المستقطعات (بإشارتها) = الصافي. بالسالب = خصم من مستحقات المتجر، وبالموجب = رصيد لصالحه. كل رقم هنا من رد السيرفر (merchant_due) زي ما هو.';
const kMerchantDueFoodOwed = 'مبيعات الأكل المستحقة';
const kMerchantDueDeductions = 'صافي المستقطعات (عمولات ورسوم وغرامات)';

/// بيظهر تحت السطر لما صافي المستقطعات يطلع بالموجب (رصيد لصالح المتجر).
const kMerchantDueDeductionsCreditNote =
    'بالموجب = رصيد لصالح المتجر: رصيد الإعلانات/الاستردادات أكبر من الرسوم المستحقة عليه';
const kMerchantDueAdsCredit = 'رصيد إعلانات';
const kMerchantDueCancelTrip = 'غرامة إلغاء رحلة';
const kMerchantDueCancelPenalty = 'غرامة إلغاء';
const kMerchantDueRefundFood = 'أكل مرتجع';
const kMerchantDueInsideDeductions = 'جوّه المستقطعات — مش بتتزاد تاني';
const kMerchantDueNet = 'الصافي';
const kMerchantDuePayments = 'مدفوعات متسجلة';
const kMerchantDueCarried = 'مرحّل من شهور سابقة';
const kMerchantDueNetAfterPayments = 'الصافي بعد المدفوعات';
const kMerchantDueOrders = 'طلب محسوب';
/// عدد الطلبات في سطر حالة الدفع — رقم مش مبلغ، وبيتكتب بلافته.
const kMerchantDueOrdersCount = 'عدد الطلبات';
const kMerchantDueCases = 'توزيع على حالات الدفع';
const kMerchantDueCasesNote = 'ده تقسيم تاني لنفس الشهر (حسب حالة الدفع) — مش بيجمع للصافي اللي فوق.';
const kMerchantDueOther = 'تفاصيل تانية';
const kMerchantDueOtherNote = 'مش بتتزاد في الصافي — بتتفرج عليها بس.';
const kMerchantDueMismatch = 'المكوّنات مش مطابقة للصافي — بلّغ عن الرقم ده.';
const kMerchantDueMissing = 'الرد مش فيه merchant_due (schema=v2). الشاشة مش هتعرض أرقام v1 بدالها — حدّث الصفحة، ولو فضل كده بلّغ.';
const kMerchantDueCasePartnerCash = 'شريك — كاش';
const kMerchantDueCaseRegularCash = 'عادي — كاش';
const kMerchantDueCaseRegularElectronic = 'عادي — إلكتروني';
const kMerchantDueCaseUnspecified = 'غير محدد';
const kMerchantDueCaseNet = 'الصافي';
const kMerchantDueCaseCommission = 'عمولة';
const kMerchantDueCaseGateway = 'رسوم دفع';
const kMerchantDueCaseAdjustment = 'تسويات';
const kMerchantDueCaseFood = 'أكل';

// سجل التغيير: الفاعل (معرّف مختصر لحد ما الـAPI يرجّع الاسم) والحقول المتغيّرة.
const kAuditActorIdPrefix = 'معرّف الفاعل: ';
const kAuditChangedFields = 'اتغيّر: ';
const kAuditLoadOlder = 'حمّل الأقدم';
const kAuditLoadOlderFailed = 'ماقدرناش نحمّل الأقدم، جرّب تاني';
const kAuditShownRows = 'الصفوف المعروضة: ';

// أنواع قيود دفتر الإعلانات (ad_ledger.kind) — بتتعرض عربي في اللوحة.
const kAdKindFunding = 'تحصيل ميزانية إعلانات';
const kAdKindDailyCharge = 'خصم يومي';
const kAdKindRefund = 'استرداد';
const kAdKindAdjustment = 'تسوية';
const kAuditNoDetails = 'مفيش تفاصيل زيادة على الصف ده.';

// سجل طلبات الأدمن (قراءة بس من admin_request_log).
const kNavRequestLog = 'سجل طلبات الأدمن';
const kReqLogFrom = 'من تاريخ';
const kReqLogTo = 'إلى تاريخ';
const kReqLogActor = 'الفاعل';
const kReqLogAllActors = 'كل الفاعلين';
const kReqLogResult = 'النتيجة (كود الرد)';
const kReqLogAllResults = 'كل النتايج';
const kReqLogEmpty = 'مفيش طلبات بالفلاتر دي';
const kReqLogFailed = 'ماقدرناش نحمّل السجل، جرّب تاني';
const kReqLogClearDate = 'مسح التاريخ';
const kReqLogOk = 'ناجح';
const kReqLogErr = 'فشل';
const kReqLogInFlight = 'لسه شغال';
const kReqLogNoActor = 'من غير فاعل';
const kReqLogRead = 'قراءة بس: السجل بيتكتب أوتوماتيك على السيرفر ومش بيتعدّل من هنا.';

// ===== features/couriers — مستندات المندوب (اختيارية) =====
// قرار أحمد (١٢/١٠ ١:٠٠ ص): المستندات تتسجل وتتابع صلاحيتها وتنبيه قبل ١٤ يوم،
// بس **مش شرط** للإسناد ومش بتوقف التوزيع.
const kCourierDocs = 'المستندات';
const kCourierDocsOptionalTip = 'المستندات اختيارية: بتتسجل وصلاحيتها بتتابع، بس مش شرط للإسناد ومش بتوقف التوزيع. الأهلية زي ما هي: المندوب المفعّل والمتاح.';
const kDocNationalIdLabel = 'البطاقة القومي';
const kDocDrivingLicenseLabel = 'رخصة القيادة';
const kDocVehicleLicenseLabel = 'رخصة / ملكية المركبة';
const kDocStatusValid = 'ساري';
const kDocStatusExpiring = 'قرب ينتهي';
const kDocStatusExpired = 'منتهي';
const kDocNoExpiry = 'من غير تاريخ انتهاء';
const kDocNotRecorded = 'مش مسجل';
const kDocNumberLabel = 'رقم المستند (اختياري)';
const kDocExpiryLabel = 'تاريخ الانتهاء';
const kDocExpiryPick = 'اختار التاريخ';
const kDocExpiryHint = 'مثال: 15/11/2026 أو 2026-11-15';
const kDocExpiryInvalid =
    'تاريخ غير صحيح — اكتبه يوم/شهر/سنة (15/11/2026) أو سنة/شهر/يوم (2026-11-15).';
const kDocExpiryOutOfRange = 'التاريخ برّه المدى المسموح — من ١٠ سنين فاتوا لـ٢٠ سنة جايين.';
const kDocSaved = 'اتحفظ المستند';
const kDocDeleted = 'اتمسح المستند';
const kDocDeleteConfirm = 'مسح المستند ده؟ مش هيوقف إسناد المندوب، بس الحالة هتبقى «مش مسجل».';
const kCourierDocsEmpty = 'مفيش مستندات مسجلة للمندوب ده — وده عادي، المستندات اختيارية.';
const kCourierDocsAlert = 'مستندات محتاجة متابعة';
const kCourierDocsAlertBody = 'مستند منتهي أو قرب ينتهي (خلال ١٤ يوم). المستندات اختيارية ومش بتوقف الإسناد.';
const kCourierVehicleType = 'نوع المركبة (اختياري)';
const kVehicleNone = 'غير محدد';
const kVehicleMotorcycle = 'موتوسيكل';
const kVehicleCar = 'عربية';
const kVehicleBicycle = 'دراجة';
const kVehicleTricycle = 'توك توك';
const kVehicleOther = 'أخرى';
