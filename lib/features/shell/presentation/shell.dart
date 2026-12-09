import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../ads/presentation/ads_page.dart';
import '../../auth/presentation/mfa_enroll_page.dart';
import '../state/nav_counts_cubit.dart';
import '../state/shell_cubit.dart';
import 'shell_scaffold.dart';

// منطق عنوان القسم اتساب في ملف لوحده، وبيتصدّر من هنا عشان اللي كان
// بيستورده من الشل يفضل شغال زي ما هو.
export 'nav_group_tap.dart';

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

  Future<void> _openMfa(BuildContext context) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const MfaEnrollPage()));
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ShellCubit>().state;
    // الهيكل (الشريط + القايمة القابلة للطي) في shell_scaffold.dart، والصفحة
    // نفسها بتتبعت له — فالطي والفتح بيتعرضوا لوحدهم في الاختبارات.
    return ShellScaffold(
      page: _page(context, st),
      onLogout: onLogout,
      onOpenMfa: () => _openMfa(context),
    );
  }
}
