import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

/// السبينر الواحد للوحة.
///
/// [AppSpinner] جوه زرار أو صف (مقاسه من [AppSizes])، و[AppSpinner.page] وسط
/// شاشة أو قسم لسه بيحمّل. كل الشاشات بتستخدمه بدل `CircularProgressIndicator`
/// متفرقة، فسماكة الخط ومقاسه ثابتين فى كل اللوحة.
class AppSpinner extends StatelessWidget {
  final double size;
  final bool centered;
  const AppSpinner({super.key, this.size = AppSizes.spinnerMd}) : centered = false;

  /// سبينر وسط المساحة المتاحة (تحميل صفحة/قسم).
  const AppSpinner.page({super.key, this.size = 36}) : centered = true;

  @override
  Widget build(BuildContext context) {
    final indicator = SizedBox(
      width: size,
      height: size,
      child: const CircularProgressIndicator(strokeWidth: 2),
    );
    return centered ? Center(child: indicator) : indicator;
  }
}

/// تحميل بيانات مع حالات: تحميل / خطأ + إعادة محاولة.
///
/// بعد 4 ثواني تحميل بيظهر سطر صغير تحت اللودر، عشان أول فتح بعد النشر ما
/// يبقاش شكله صفحة واقفة. النصوص بتتمرر من التطبيق: الباكدج مالهاش نصوص.
class AppLoader<T> extends StatefulWidget {
  final Future<T>? future;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;

  /// السطر اللي بيظهر تحت اللودر لو التحميل طال (بعد 4 ثواني).
  final String loadingLabel;

  /// نص زرار إعادة المحاولة.
  final String retryLabel;

  /// تحويل الخطأ لنص يظهر للمستخدم.
  final String Function(Object error) errorText;

  const AppLoader({
    super.key,
    required this.future,
    required this.builder,
    required this.onRetry,
    required this.loadingLabel,
    required this.retryLabel,
    required this.errorText,
  });

  @override
  State<AppLoader<T>> createState() => _AppLoaderState<T>();
}

class _AppLoaderState<T> extends State<AppLoader<T>> {
  Timer? _slowTimer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _startSlowTimer();
  }

  @override
  void didUpdateWidget(AppLoader<T> old) {
    super.didUpdateWidget(old);
    if (old.future != widget.future) {
      _slowTimer?.cancel();
      _slow = false;
      _startSlowTimer();
    }
  }

  void _startSlowTimer() {
    _slowTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: widget.future,
      builder: (c, s) {
        if (s.connectionState != ConnectionState.done) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const CircularProgressIndicator(),
              if (_slow) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(widget.loadingLabel,
                    style: const TextStyle(color: kInkMuted, fontSize: AppText.sizeXs)),
              ],
            ]),
          );
        }
        if (s.hasError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(widget.errorText(s.error!)),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(onPressed: widget.onRetry, child: Text(widget.retryLabel)),
            ]),
          );
        }
        return widget.builder(s.data as T);
      },
    );
  }
}
