import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../auth/presentation/mfa_enroll_page.dart';
import '../state/nav_counts_cubit.dart';
import '../state/shell_cubit.dart';
import 'browser_notify.dart';
import 'nav_badge.dart';

class Shell extends StatelessWidget {
  final VoidCallback onLogout;
  const Shell({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => ShellCubit()),
      // عدّاد طلبات الإعلانات المستنية جنب بند «طلبات محتاجة تدخل».
      // كل دقيقة: طلب إعلان جديد يبان من غير ما الأدمن يفتح التبويب.
      BlocProvider(create: (_) => NavCountsCubit(pollEvery: const Duration(minutes: 1))),
    ],
    child: BlocListener<NavCountsCubit, NavCountsState>(
      listenWhen: (a, b) => b.newOnes > 0 && b.newOnes != a.newOnes,
      listener: (context, st) {
        notifyBrowser(kAdsNewRequestBanner, '${st.newOnes} × ${kAdsNewRequestBannerBody}');
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('${kAdsNewRequestBanner} (${st.pendingAds})'),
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

  Widget _page(BuildContext context, ShellState st) => appRoutes[st.index]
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
      final open = soloSameName || !labels || !st.collapsed.contains(group);
      if (labels && !soloSameName) {
        final activeInside = idxs.contains(st.index);
        items.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 5, 10, 1),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                // مجموعة فيها شاشة واحدة بس: الضغط على عنوانها بيفتح الشاشة على طول،
                // مش بيقفل/يفتح قائمة فاضية (كانت «الإعدادات» بتضغط ويفضل الـURL /overview).
                onTap: () {
                  if (idxs.length == 1) {
                    cubit.go(idxs.first);
                  } else {
                    cubit.toggleGroup(group);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      AnimatedRotation(
                        turns: open ? 0 : -0.25,
                        duration: const Duration(milliseconds: 160),
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          size: 18,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          group,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.grey.shade600,
                            letterSpacing: .2,
                          ),
                        ),
                      ),
                      if (!open && activeInside)
                        Text(
                          appRoutes[st.index].title,
                          style: const TextStyle(
                            fontSize: 11,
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
            padding: EdgeInsets.fromLTRB(14, 8, 14, 8),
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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Material(
              color: sel ? kBrandSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  if (afterTap != null) afterTap();
                  cubit.go(k);
                  // العدّاد بيتحدّث مع كل تنقّل: الطلب اللى اتعالج لازم يختفي.
                  context.read<NavCountsCubit>().load();
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: labels ? 12 : 8,
                    vertical: 10,
                  ),
                  child: labels
                      ? Row(
                          children: [
                            Icon(
                              r.icon,
                              size: 20,
                              color: sel ? kBrand : Colors.grey.shade600,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                r.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: sel
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: sel ? kBrand : Colors.grey.shade800,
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
                            color: sel ? kBrand : Colors.grey.shade600,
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
      padding: const EdgeInsets.only(bottom: 12),
      children: items,
    );
  }

  Widget _brand({required bool labels}) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
    child: Center(
      child: labels
          ? Image.asset(
              'assets/images/logo-horizontal.png',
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
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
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
            color: Colors.white,
            child: Column(
              children: [
                _brand(labels: labels),
                const Divider(height: 1),
                Expanded(child: _menu(context, st, labels: labels)),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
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
                  padding: const EdgeInsets.symmetric(vertical: 6),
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
