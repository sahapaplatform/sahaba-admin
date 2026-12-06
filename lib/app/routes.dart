import 'package:material_ui/material_ui.dart';
import '../features/ads/presentation/ads_page.dart';
import '../features/audit/presentation/audit_page.dart';
import '../features/couriers/presentation/courier_pay_page.dart';
import '../features/couriers/presentation/refunds_page.dart';
import '../features/couriers/presentation/courier_stuck_page.dart';
import '../features/couriers/presentation/couriers_page.dart';
import '../features/couriers/presentation/courier_performance_page.dart';
import '../features/coupons/presentation/coupons_page.dart';
import '../features/discounts/presentation/discounts_page.dart';
import '../features/food_categories/presentation/food_categories_page.dart';
import '../features/menu/presentation/menu_page.dart';
import '../features/modifiers/presentation/modifiers_page.dart';
import '../features/orders/presentation/orders_page.dart';
import '../features/overview/presentation/overview_page.dart';
import '../features/plans/presentation/plans_page.dart';
import '../features/reports/presentation/reports_page.dart';
import '../features/restaurants/presentation/restaurants_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/store_types/presentation/store_types_page.dart';

/// One screen of the admin: URL path, menu title, icon and page builder.
/// The order here is the order in the side menu.
///
/// قاعدة ثابتة (طلب أحمد 2026-12-02): اللوحة هتكبر (مندوبين، إعلانات، إعدادات...)
/// فكل مجال جديد = group جديد هنا + feature/ جديدة، ممنوع حشر شاشات جديدة
/// في مجموعات مش ليها علاقة بيها. المجموعات الحالية: الرئيسية، المتاجر،
/// المنتجات، العروض، المالية، الإدارة. اللي جاي: التشغيل، التسويق، الإعدادات.
class AppRoute {
  final String path;
  final String title;
  final String group;
  final IconData icon;
  final Widget Function(Key key, void Function(int) goTo) build;
  const AppRoute(this.path, this.title, this.group, this.icon, this.build);
}

final List<AppRoute> appRoutes = [
  AppRoute('overview', 'نظرة عامة', 'الرئيسية', Icons.dashboard_outlined, (k, go) => OverviewPage(key: k, goTo: go)),
  AppRoute('orders', 'الطلبات', 'الرئيسية', Icons.receipt_long_outlined, (k, _) => OrdersPage(key: k)),
  AppRoute('restaurants', 'المتاجر', 'المتاجر', Icons.storefront_outlined, (k, _) => RestaurantsPage(key: k)),
  AppRoute('store-types', 'التصنيفات الرئيسية', 'المتاجر', Icons.category_outlined, (k, _) => StoreTypesPage(key: k)),
  AppRoute('food-categories', 'التصنيفات الفرعية', 'المتاجر', Icons.fastfood_outlined, (k, _) => FoodCategoriesPage(key: k)),
  AppRoute('menu', 'المنتجات', 'المنتجات', Icons.menu_book_outlined, (k, _) => MenuPage(key: k)),
  AppRoute('modifiers', 'إضافات المنتج', 'المنتجات', Icons.add_circle_outline, (k, _) => ModifiersPage(key: k)),
  AppRoute('couriers', 'المناديب', 'التشغيل', Icons.two_wheeler_outlined, (k, _) => CouriersPage(key: k)),
  AppRoute('courier-performance', 'أداء المناديب', 'التشغيل', Icons.insights_outlined, (k, _) => CourierPerformancePage(key: k)),
  AppRoute('courier-stuck', 'طلبات محتاجة تدخل', 'التشغيل', Icons.report_problem_outlined, (k, _) => CourierStuckPage(key: k)),
  AppRoute('courier-pay', 'أجر المندوب', 'التشغيل', Icons.payments_outlined, (k, _) => CourierPayPage(key: k)),
  AppRoute('coupons', 'الكوبونات', 'العروض', Icons.local_offer_outlined, (k, _) => CouponsPage(key: k)),
  AppRoute('discounts', 'الخصومات', 'العروض', Icons.percent, (k, _) => DiscountsPage(key: k)),
  AppRoute('refunds', 'الاستردادات', 'المالية', Icons.undo, (k, _) => RefundsPage(key: k)),
  AppRoute('reports', 'التقارير', 'المالية', Icons.query_stats_outlined, (k, _) => ReportsPage(key: k)),
  AppRoute('plans', 'الخطط والاشتراكات', 'الإدارة', Icons.workspace_premium_outlined, (k, _) => PlansPage(key: k)),
  AppRoute('audit', 'سجل العمليات', 'الإدارة', Icons.history, (k, _) => AuditPage(key: k)),
  AppRoute('ads', 'الإعلانات', 'الإعلانات', Icons.campaign_outlined, (k, _) => AdsPage(key: k)),
  AppRoute('settings', 'رسوم العميل', 'الإعدادات', Icons.tune, (k, _) => SettingsPage(key: k)),
];

/// Index of the route for a URL path segment (0 when unknown).
int routeIndexForPath(String? first) {
  final k = appRoutes.indexWhere((r) => r.path == first);
  return k < 0 ? 0 : k;
}
