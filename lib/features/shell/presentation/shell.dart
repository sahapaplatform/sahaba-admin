import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../ads/presentation/ads_page.dart';
import '../../auth/presentation/mfa_enroll_page.dart';
import '../state/nav_counts_cubit.dart';
import '../state/shell_cubit.dart';
import 'nav_badge.dart';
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



class Shell extends StatelessWidget {
  final VoidCallback onLogout;
  const Shell({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => ShellCubit()),
      // عدّاد طلبات الإعلانات المستنية جنب بند «طلبات محتاجة تدخل».
      // كل دقيقة: طلب إعلان جديد يبان من غير ما الأدمن يفتح التبويب.
      BlocProvider(create: (_) => NavCountsCubit(pollEvery: const Duration(minutes: 1), deferFirstLoad: true)),
    ],
    child: BlocListener<NavCountsCubit, NavCountsState>(
      listenWhen: (a, b) => b.newOnes > 0 && b.newOnes != a.newOnes,
      listener: (context, st) {
        Browser.notify(kAdsNewRequestBanner, '${st.newOnes} × $kAdsNewRequestBannerBody');
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('$kAdsNewRequestBanner (${st.pendingAds})'),
            action: SnackBarAction(
              label: kNavCourierStuck,
              onPressed: () {
                final k = routeIndex('courier-stuck');
                if (k >= 0) context.read<ShellCubit>().go(k);
              },
            ),
          ),
        );
        context.read<NavCountsCubit>().acknowledge();
      },
      child: _ShellView(onLogout),
    ),
  );
}

class _ShellView extends StatelessWidget {
  final VoidCallback onLogout;
  const _ShellView(this.onLogout);

  Widget _page(BuildContext context, ShellState st) => st.newCampaign
      // `/campaigns/new`: نفس شاشة الإعلانات، بس بتفتح على حوار حملة جديدة.
      ? AdsPage(key: ValueKey('${st.index}-${st.gen}'), openNew: true)
      : appRoutes[st.index]
          .build(ValueKey('${st.index}-${st.gen}'), context.read<ShellCubit>().go);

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

  Future<void> _openMfa(BuildContext context) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const MfaEnrollPage()));
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ShellCubit>().state;
    final width = MediaQuery.of(context).size.width;
    if (width < 700) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            appRoutes[st.index].title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: AppText.sizeXl),
          ),
          backgroundColor: kWhite,
          surfaceTintColor: kWhite,
          elevation: 0.5,
        ),
        drawer: Drawer(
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
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.security),
                  title: const Text(kShellMfa),
                  onTap: () {
                    Navigator.pop(context);
                    _openMfa(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text(kLogout),
                  onTap: onLogout,
                ),
              ],
            ),
          ),
        ),
        body: _page(context, st),
      );
    }
    final labels = width >= 1000;
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: labels ? 250 : 84,
            color: kWhite,
            child: Column(
              children: [
                _brand(labels: labels),
                const Divider(height: 1),
                Expanded(child: _menu(context, st, labels: labels)),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: labels
                      ? TextButton.icon(
                          onPressed: () => _openMfa(context),
                          icon: const Icon(Icons.security, size: 18),
                          label: const Text(kShellMfa),
                        )
                      : IconButton(
                          onPressed: () => _openMfa(context),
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
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _page(context, st)),
        ],
      ),
    );
  }
}
