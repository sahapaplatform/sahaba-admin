import 'package:material_ui/material_ui.dart';

import '../core/theme/app_icons.dart';
import '../features/ads/presentation/ads_page.dart';
import '../features/ads/presentation/ads_prices_page.dart';
import '../features/audit/presentation/audit_page.dart';
import '../features/couriers/presentation/courier_pay_page.dart';
import '../features/delivery_numbers/presentation/delivery_numbers_page.dart';
import '../features/delivery_pricing/presentation/customer_delivery_page.dart';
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
import '../features/payments/presentation/payments_page.dart';
import '../features/reports/presentation/reports_page.dart';
import '../features/request_log/presentation/request_log_page.dart';
import '../features/restaurants/presentation/restaurants_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/financial_settings/presentation/financial_settings_page.dart';
import '../features/store_types/presentation/store_types_page.dart';
import '../features/zones/presentation/zones_page.dart';
import '../core/constants/app_strings.dart';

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

/// رقم الشاشة فى القايمة (للتنقّل من جوه شاشة، زى فتح الحملة من طلبات الإعلانات).
int routeIndex(String path) => appRoutes.indexWhere((r) => r.path == path);

final List<AppRoute> appRoutes = [
  AppRoute('overview', kNavOverview, kNavGroupHome, AppIcons.navOverview, (k, go) => OverviewPage(key: k, goTo: go)),
  AppRoute('orders', kNavOrders, kNavGroupHome, AppIcons.navOrders, (k, _) => OrdersPage(key: k)),
  AppRoute('restaurants', kNavRestaurants, kNavRestaurants, AppIcons.navRestaurants, (k, _) => RestaurantsPage(key: k)),
  AppRoute('store-types', kNavStoreTypes, kNavRestaurants, AppIcons.navStoreTypes, (k, _) => StoreTypesPage(key: k)),
  AppRoute('food-categories', kNavFoodCategories, kNavRestaurants, AppIcons.navFoodCategories, (k, _) => FoodCategoriesPage(key: k)),
  AppRoute('menu', kNavGroupProducts, kNavGroupProducts, AppIcons.navMenu, (k, _) => MenuPage(key: k)),
  AppRoute('modifiers', kNavModifiers, kNavGroupProducts, AppIcons.navModifiers, (k, _) => ModifiersPage(key: k)),
  AppRoute('couriers', kNavCouriers, kNavGroupOps, AppIcons.navCouriers, (k, _) => CouriersPage(key: k)),
  AppRoute('courier-performance', kNavCourierPerformance, kNavGroupOps, AppIcons.navCourierPerformance, (k, _) => CourierPerformancePage(key: k)),
  AppRoute('courier-stuck', kNavCourierStuck, kNavGroupOps, AppIcons.navCourierStuck, (k, go) => CourierStuckPage(key: k, onOpenAds: () => go(routeIndex('ads')))),
  AppRoute('courier-pay', kNavCourierPay, kNavGroupOps, AppIcons.navCourierPay, (k, _) => CourierPayPage(key: k)),
  AppRoute('delivery-numbers', kNavDeliveryNumbers, kNavGroupMoney, AppIcons.navCourierPay,
      (k, _) => DeliveryNumbersPage(key: k)),
  AppRoute('customer-delivery', kNavCustomerDelivery, kNavGroupMoney, AppIcons.navCourierPay, (k, _) => CustomerDeliveryPage(key: k)),
  AppRoute('zones', kNavZones, kNavGroupOps, AppIcons.navZones, (k, _) => ZonesPage(key: k)),
  AppRoute('coupons', kNavCoupons, kNavGroupOffers, AppIcons.navCoupons, (k, _) => CouponsPage(key: k)),
  AppRoute('discounts', kNavDiscounts, kNavGroupOffers, AppIcons.navDiscounts, (k, _) => DiscountsPage(key: k)),
  AppRoute('refunds', kNavRefunds, kNavGroupMoney, AppIcons.navRefunds, (k, _) => RefundsPage(key: k)),
  AppRoute('payments', kNavPayments, kNavGroupMoney, AppIcons.navPayments, (k, _) => PaymentsPage(key: k)),
  AppRoute('reports', kNavReports, kNavGroupMoney, AppIcons.navReports, (k, _) => ReportsPage(key: k)),
  AppRoute('plans', kNavPlans, kNavGroupAdmin, AppIcons.navPlans, (k, _) => PlansPage(key: k)),
  AppRoute('audit', kNavAudit, kNavGroupAdmin, AppIcons.navAudit, (k, _) => AuditPage(key: k)),
  AppRoute('request-log', kNavRequestLog, kNavGroupAdmin, AppIcons.navRequestLog, (k, _) => RequestLogPage(key: k)),
  AppRoute('ads', kNavGroupAds, kNavGroupAds, AppIcons.navAds, (k, _) => AdsPage(key: k)),
  AppRoute('ads-prices', kNavAdsPrices, kNavGroupAds, AppIcons.navAdsPrices, (k, _) => AdsPricesPage(key: k)),
  AppRoute('financial-settings', kNavFinancialSettings, kNavGroupSettings, AppIcons.navFinancialSettings,
      (k, go) => FinancialSettingsPage(key: k, onOpen: (p) => go(routeIndex(p)))),
  AppRoute('settings', kNavCustomerFees, kNavGroupSettings, AppIcons.navSettings, (k, _) => SettingsPage(key: k)),
];

/// `/campaigns/new` مش شاشة في القايمة: رابط إنشاء حملة، بيفتح شاشة الإعلانات
/// على حوار «حملة جديدة» على طول بدل ما يروح لآخر شاشة أو للنظرة العامة.
const kNewCampaignPath = 'campaigns';

bool isNewCampaignPath(String? first) => first == kNewCampaignPath;

/// عناوين بديلة بتفتح نفس الشاشة: `/stores` ← المتاجر (قبل كده كان بيقع على آخر
/// شاشة مفتوحة في التاب).
const kPathAliases = <String, String>{'stores': 'restaurants'};

String? canonicalPath(String? p) => p == null ? null : (kPathAliases[p] ?? p);

/// Index of the route for a URL path segment (0 when unknown).
int routeIndexForPath(String? first) {
  if (isNewCampaignPath(first)) return routeIndex('ads');
  final c = canonicalPath(first);
  final k = appRoutes.indexWhere((r) => r.path == c);
  return k < 0 ? 0 : k;
}
