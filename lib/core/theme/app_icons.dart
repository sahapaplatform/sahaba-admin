import 'package:material_ui/material_ui.dart';

/// أيقونة واحدة لكل مفهوم فى اللوحة.
///
/// الشاشات بتستخدم [AppIcons] بدل `Icons.x` متفرقة، فلو الأيقونة اتغيّرت
/// بتتغيّر من هنا فى كل الشاشات مرة واحدة، ومفيش شاشتين بيعبّروا عن نفس
/// الحاجة بأيقونتين مختلفتين.
abstract final class AppIcons {
  // أقسام القائمة الجانبية
  static const navOverview = Icons.dashboard_outlined;
  static const navOrders = Icons.receipt_long_outlined;
  static const navRestaurants = Icons.storefront_outlined;
  static const navStoreTypes = Icons.category_outlined;
  static const navFoodCategories = Icons.fastfood_outlined;
  static const navMenu = Icons.menu_book_outlined;
  static const navModifiers = Icons.add_circle_outline;
  static const navCouriers = Icons.two_wheeler_outlined;
  static const navCourierPerformance = Icons.insights_outlined;
  static const navCourierStuck = Icons.report_problem_outlined;
  static const navCourierPay = Icons.payments_outlined;
  static const navZones = Icons.map_outlined;
  static const navCoupons = Icons.local_offer_outlined;
  static const navDiscounts = Icons.percent;
  static const navRefunds = Icons.undo;
  static const navReports = Icons.query_stats_outlined;
  static const navPayments = Icons.receipt_long_outlined;
  static const navPlans = Icons.workspace_premium_outlined;
  static const navAudit = Icons.history;
  static const navRequestLog = Icons.fact_check_outlined;
  static const navAds = Icons.campaign_outlined;
  static const navAdsPrices = Icons.sell_outlined;
  static const navSettings = Icons.tune;
  static const navFinancialSettings = Icons.account_balance_wallet_outlined;

  // إجراءات
  static const add = Icons.add;
  static const edit = Icons.edit_outlined;
  static const delete = Icons.delete_outline;
  static const save = Icons.check;
  static const close = Icons.close;
  static const search = Icons.search;
  static const refresh = Icons.refresh;
  static const filter = Icons.filter_alt_outlined;
  static const download = Icons.download_outlined;
  static const upload = Icons.upload_outlined;
  static const copy = Icons.copy_outlined;
  static const open = Icons.open_in_new;
  static const more = Icons.more_vert;
  static const print = Icons.print_outlined;

  // حالات وتلميحات
  static const info = Icons.info_outline;
  static const warning = Icons.warning_amber_rounded;
  static const error = Icons.error_outline;
  static const success = Icons.check_circle_outline;
  static const empty = Icons.inbox_outlined;
  static const help = Icons.help_outline;

  // تنقّل وطى
  static const back = Icons.arrow_back;
  static const forward = Icons.arrow_forward;
  static const expand = Icons.expand_more;
  static const collapse = Icons.expand_less;
  static const chevron = Icons.chevron_left;
  static const arrowUp = Icons.arrow_upward;
  static const arrowDown = Icons.arrow_downward;
}
