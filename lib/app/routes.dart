import 'package:material_ui/material_ui.dart';
import '../features/audit/presentation/audit_page.dart';
import '../features/coupons/presentation/coupons_page.dart';
import '../features/discounts/presentation/discounts_page.dart';
import '../features/food_categories/presentation/food_categories_page.dart';
import '../features/locations/presentation/locations_page.dart';
import '../features/menu/presentation/menu_page.dart';
import '../features/modifiers/presentation/modifiers_page.dart';
import '../features/orders/presentation/orders_page.dart';
import '../features/overview/presentation/overview_page.dart';
import '../features/payments/presentation/payments_page.dart';
import '../features/plans/presentation/plans_page.dart';
import '../features/restaurants/presentation/restaurants_page.dart';
import '../features/store_types/presentation/store_types_page.dart';
import '../features/zones/presentation/zones_page.dart';

/// One screen of the admin: URL path, menu title, icon and page builder.
/// The order here is the order in the side menu.
class AppRoute {
  final String path;
  final String title;
  final IconData icon;
  final Widget Function(Key key, void Function(int) goTo) build;
  const AppRoute(this.path, this.title, this.icon, this.build);
}

final List<AppRoute> appRoutes = [
  AppRoute('overview', 'نظرة عامة', Icons.dashboard_outlined, (k, go) => OverviewPage(key: k, goTo: go)),
  AppRoute('orders', 'الطلبات', Icons.receipt_long_outlined, (k, _) => OrdersPage(key: k)),
  AppRoute('restaurants', 'المطاعم', Icons.storefront_outlined, (k, _) => RestaurantsPage(key: k)),
  AppRoute('menu', 'المنيو', Icons.menu_book_outlined, (k, _) => MenuPage(key: k)),
  AppRoute('store-types', 'أنواع المتاجر', Icons.category_outlined, (k, _) => StoreTypesPage(key: k)),
  AppRoute('food-categories', 'تصنيفات الأكل', Icons.fastfood_outlined, (k, _) => FoodCategoriesPage(key: k)),
  AppRoute('modifiers', 'إضافات المنيو', Icons.add_circle_outline, (k, _) => ModifiersPage(key: k)),
  AppRoute('coupons', 'الكوبونات', Icons.local_offer_outlined, (k, _) => CouponsPage(key: k)),
  AppRoute('discounts', 'الخصومات', Icons.percent, (k, _) => DiscountsPage(key: k)),
  AppRoute('zones', 'مناطق التوصيل', Icons.map_outlined, (k, _) => ZonesPage(key: k)),
  AppRoute('locations', 'المحافظات والمناطق', Icons.location_city_outlined, (k, _) => LocationsPage(key: k)),
  AppRoute('plans', 'الخطط والاشتراكات', Icons.workspace_premium_outlined, (k, _) => PlansPage(key: k)),
  AppRoute('payments', 'المدفوعات', Icons.payments_outlined, (k, _) => PaymentsPage(key: k)),
  AppRoute('audit', 'سجل العمليات', Icons.history, (k, _) => AuditPage(key: k)),
];

/// Index of the route for a URL path segment (0 when unknown).
int routeIndexForPath(String? first) {
  final k = appRoutes.indexWhere((r) => r.path == first);
  return k < 0 ? 0 : k;
}
