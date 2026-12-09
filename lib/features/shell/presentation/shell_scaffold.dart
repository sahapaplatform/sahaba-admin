import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../state/nav_counts_cubit.dart';
import '../state/shell_cubit.dart';
import 'nav_badge.dart';
import 'nav_group_tap.dart';

/// عرض القايمة الجانبية بالأسماء، والضيقة بالأيقونات بس (شاشة متوسطة).
const double kNavWidth = 250;
const double kNavRailWidth = 84;

/// مفاتيح للاختبارات: القايمة نفسها، زرار الطي/الفتح، ودرج الموبايل.
const Key kShellNavKey = Key('shell-nav');
const Key kShellNavToggleKey = Key('shell-nav-toggle');
const Key kShellDrawerKey = Key('shell-drawer');

/// عرض درج الموبايل: ٣٠٠ كأقصى، ومابيزيدش عن ٨٠٪ من الشاشة — فبيفضل باين
/// إن وراه صفحة، ومابياخدش نص الشاشة.
double shellDrawerWidth(double screenWidth) => math.min(300, screenWidth * .8);

/// عرض القايمة الجانبية على الديسكتوب والتابلت.
/// مقفولة = صفر بالظبط (مش شريط ثابت واخد مساحة)، مفتوحة = ٢٥٠ بالأسماء
/// أو ٨٤ أيقونات بس.
double shellNavWidth({required bool open, required bool labels}) =>
    !open ? 0 : (labels ? kNavWidth : kNavRailWidth);

/// هيكل اللوحة كله: شريط علوي، قايمة جانبية بتتقفل وتتفتح، والصفحة.
///
/// الصفحة بتتبعت جوه [page] عشان الهيكل يتعرض لوحده في الاختبارات والصور
/// من غير أي نداء شبكة.
class ShellScaffold extends StatelessWidget {
  final Widget page;
  final VoidCallback onLogout;
  final VoidCallback onOpenMfa;

  const ShellScaffold({
    super.key,
    required this.page,
    required this.onLogout,
    required this.onOpenMfa,
  });

  /// القايمة الجانبية: كل قسم عنوان بيتفتح ويقفل، وجواه شاشاته.
  /// labels=false بيعرض أيقونات بس (شاشة متوسطة العرض).
  Widget _menu(
    BuildContext context,
    ShellState st, {
    required bool labels,
    VoidCallback? afterTap,
  }) {
    final cubit = context.read<ShellCubit>();
    final navCounts = context.watch<NavCountsCubit>().state.pendingAds;
    // الأقسام بترتيب ظهورها في appRoutes
    final sections = <String, List<int>>{};
    for (var k = 0; k < appRoutes.length; k++) {
      sections.putIfAbsent(appRoutes[k].group, () => <int>[]).add(k);
    }
    final items = <Widget>[];
    sections.forEach((group, idxs) {
      // مجموعة بعنصر واحد اسمه نفس اسم المجموعة: عنوان المجموعة تكرار للاسم،
      // فبنعرض العنصر بس. العنوان بيرجع لوحده لو المجموعة بقى فيها أكتر من عنصر.
      final soloSameName =
          idxs.length == 1 && appRoutes[idxs.first].title == group;
      // القسم اللي فيه الشاشة الحالية بيفضل مفتوح دايمًا، عشان مايحصلش إن انت
      // جوّه /payments والقسم بتاعها مقفول (شاشات الفلوس كانت بتختفي).
      final activeInside = idxs.contains(st.index);
      final open = soloSameName || !labels || !st.collapsed.contains(group) || activeInside;
      if (labels && !soloSameName) {
        items.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                // مجموعة فيها شاشة واحدة بس: الضغط على عنوانها بيفتح الشاشة على طول،
                // مش بيقفل/يفتح قائمة فاضية (كانت «الإعدادات» بتضغط ويفضل الـURL /overview).
                onTap: () {
                  final action = navGroupTap(
                    routeCount: idxs.length,
                    collapsed: st.collapsed.contains(group),
                    activeInside: activeInside,
                  );
                  if (action == NavGroupTap.collapse) {
                    cubit.toggleGroup(group);
                  } else {
                    // `go` بيفتح القسم بتاع الشاشة اللي بيروح لها (shell_cubit).
                    cubit.go(idxs.first);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      AnimatedRotation(
                        turns: open ? 0 : -0.25,
                        duration: const Duration(milliseconds: 160),
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          size: 18,
                          color: kInkFaint,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          group,
                          style: TextStyle(
                            fontSize: AppText.sizeXxs,
                            fontWeight: FontWeight.w800,
                            color: kInkMuted,
                            letterSpacing: .2,
                          ),
                        ),
                      ),
                      if (!open && activeInside)
                        Text(
                          appRoutes[st.index].title,
                          style: const TextStyle(
                            fontSize: AppText.sizeXxs,
                            fontWeight: FontWeight.w700,
                            color: kBrand,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      } else if (!labels) {
        items.add(
          const Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
            child: Divider(height: 1),
          ),
        );
      }
      if (!open) return; // القسم مقفول: شاشاته مخفية
      for (final k in idxs) {
        final r = appRoutes[k];
        final sel = k == st.index;
        items.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
            child: Material(
              color: sel ? kBrandSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () {
                  if (afterTap != null) afterTap();
                  cubit.go(k);
                  // العدّاد بيتحدّث مع كل تنقّل: الطلب اللى اتعالج لازم يختفي.
                  context.read<NavCountsCubit>().load();
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: labels ? AppSpacing.md : AppSpacing.sm,
                    vertical: AppSpacing.md,
                  ),
                  child: labels
                      ? Row(
                          children: [
                            Icon(
                              r.icon,
                              size: 20,
                              color: sel ? kBrand : kInkMuted,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                r.title,
                                style: TextStyle(
                                  fontSize: AppText.sizeMd,
                                  fontWeight: sel
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: sel ? kBrand : kInk,
                                ),
                              ),
                            ),
                            if (r.path == 'courier-stuck')
                              NavBadge(count: navCounts),
                          ],
                        )
                      : Align(
                          alignment: Alignment.center,
                          child: Icon(
                            r.icon,
                            size: 22,
                            color: sel ? kBrand : kInkMuted,
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      }
    });
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      children: items,
    );
  }

  Widget _brand({required bool labels}) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.md),
    child: Center(
      child: labels
          ? Image.asset(
              'assets/images/logo-horizontal.webp',
              height: 44,
              semanticLabel: kAppName,
            )
          : Image.asset(
              'assets/images/logo-icon.png',
              height: 32,
              width: 32,
              semanticLabel: kAppName,
            ),
    ),
  );

  /// تحت القايمة: التحقق بخطوتين والخروج. على العرض الضيق أيقونات بس.
  Widget _footer({required bool labels}) => Column(
    children: [
      const Divider(height: 1),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: labels
            ? TextButton.icon(
                onPressed: onOpenMfa,
                icon: const Icon(Icons.security, size: 18),
                label: const Text(kShellMfa),
              )
            : IconButton(
                onPressed: onOpenMfa,
                icon: const Icon(Icons.security),
                tooltip: kShellMfa,
              ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: labels
            ? TextButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout, size: 18),
                label: const Text(kLogout),
              )
            : IconButton(
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
                tooltip: kLogout,
              ),
      ),
    ],
  );

  Widget _sidePanel(
    BuildContext context,
    ShellState st, {
    required bool labels,
    VoidCallback? afterTap,
  }) => SizedBox(
    width: labels ? kNavWidth : kNavRailWidth,
    child: Column(
      children: [
        _brand(labels: labels),
        const Divider(height: 1),
        Expanded(child: _menu(context, st, labels: labels, afterTap: afterTap)),
        _footer(labels: labels),
      ],
    ),
  );

  /// درج الموبايل: مقفول افتراضيًا وبيفتح على الطلب، وبيتقفل بالكامل.
  Widget _drawer(BuildContext context, ShellState st, double screenWidth) => Drawer(
    key: kShellDrawerKey,
    width: shellDrawerWidth(screenWidth),
    backgroundColor: kWhite,
    child: SafeArea(
      child: Column(
        children: [
          _brand(labels: true),
          const Divider(height: 1),
          Expanded(
            child: _menu(
              context,
              st,
              labels: true,
              afterTap: () => Navigator.pop(context),
            ),
          ),
          _footer(labels: true),
        ],
      ),
    ),
  );

  /// الديسكتوب والتابلت: القايمة بتتقفل لعرض صفر وبتتفتح تاني، والحالة محفوظة.
  Widget _wideBody(
    BuildContext context,
    ShellState st, {
    required bool labels,
    required bool open,
  }) {
    final navW = shellNavWidth(open: open, labels: labels);
    final panelW = labels ? kNavWidth : kNavRailWidth;
    return Row(
      children: [
        ClipRect(
          child: AnimatedContainer(
            key: kShellNavKey,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            width: navW,
            decoration: const BoxDecoration(
              color: kWhite,
              border: BorderDirectional(end: BorderSide(color: kLine)),
            ),
            // القايمة جوه الكليب بعرضها الكامل، فالحركة بتكشفها وبتخفيها
            // من غير ما سطورها تتكسر أثناء الحركة.
            child: OverflowBox(
              alignment: AlignmentDirectional.centerStart,
              minWidth: panelW,
              maxWidth: panelW,
              child: _sidePanel(context, st, labels: labels),
            ),
          ),
        ),
        Expanded(child: page),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ShellCubit>().state;
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < AppBreakpoints.tablet;
    final labels = width >= 1000;
    final open = st.navOpen;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kWhite,
        surfaceTintColor: kWhite,
        elevation: .5,
        leading: Builder(
          builder: (inner) => IconButton(
            key: kShellNavToggleKey,
            tooltip: mobile || !open ? kShellNavShow : kShellNavHide,
            icon: Icon(
              !mobile && open ? Icons.menu_open : Icons.menu,
              size: 22,
            ),
            onPressed: () {
              if (mobile) {
                // الموبايل: الدرج بيتفتح على الطلب وبيتقفل بالكامل،
                // ومابيتفتحش لوحده مع تحميل الصفحة.
                Scaffold.of(inner).openDrawer();
              } else {
                context.read<ShellCubit>().toggleNav();
              }
            },
          ),
        ),
        // الديسكتوب: كل صفحة عندها عنوانها الكبير، فالشريط العلوي بيسيب أيقونة
        // الطي بس بدل عنوان صغير باهت مكرر. الموبايل لسه محتاج العنوان هنا.
        title: mobile
            ? Text(
                appRoutes[st.index].title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: AppText.sizeXl,
                  color: kInk,
                ),
              )
            : null,
      ),
      drawer: mobile ? _drawer(context, st, width) : null,
      body: mobile
          ? page
          : _wideBody(context, st, labels: labels, open: open),
    );
  }
}
