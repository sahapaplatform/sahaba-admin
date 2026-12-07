import 'package:material_ui/material_ui.dart';
import 'package:sahaba_ui/sahaba_ui.dart' as ui;

import '../constants/app_strings.dart';
import 'feedback.dart';

export 'package:sahaba_ui/sahaba_ui.dart' show AppSpinner;

/// غلاف رفيع فوق [ui.AppLoader]: الودجت نفسها في الباكدج المشترك، والنصوص
/// بتاعة الأدمن هنا. أي تطبيق تاني (لوحة التاجر) بيعمل نفس الحاجة بنصوصه.
class Loader<T> extends StatelessWidget {
  final Future<T>? future;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;
  const Loader({super.key, required this.future, required this.builder, required this.onRetry});

  @override
  Widget build(BuildContext context) => ui.AppLoader<T>(
        future: future,
        builder: builder,
        onRetry: onRetry,
        loadingLabel: kLoadingFirstTime,
        retryLabel: kRetry,
        errorText: errText,
      );
}
