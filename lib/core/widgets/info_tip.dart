import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../constants/app_strings.dart';
import '../theme/app_text.dart';
import '../theme/app_spacing.dart';

/// أيقونة "؟" صغيرة جنب العنوان بتفتح الشرح الكامل عند الضغط (قاعدة أحمد ٢ ديسمبر:
/// أي شرح طويل يدخل في تول تب، وعند الحقل يفضل اختصار بسيط بس عشان الـ UI مايبهدلش).
/// اتعممت من forms.dart عشان الكروت والأقسام (مش بس الحقول) تقدر تستخدمها.
Widget infoTip(String text) => Builder(builder: (context) => Tooltip(
      message: text,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 8),
      padding: const EdgeInsets.all(AppSpacing.md),
      constraints: const BoxConstraints(maxWidth: 300),
      textStyle: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily ?? 'Cairo',
          fontFamilyFallback: const ['Cairo', 'Noto Sans Arabic'],
          fontSize: AppText.sizeXs,
          height: 1.6,
          color: kWhite),
      decoration: BoxDecoration(color: kOverlay, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kInkMuted, width: 1.3)),
          child: Text(kQuestionMark, style: TextStyle(fontSize: AppText.sizeXxs, height: 1.1, fontWeight: FontWeight.w800, color: kInkSoft)),
        ),
      ),
    ));
