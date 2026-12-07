import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../constants/app_strings.dart';

/// أيقونة "؟" صغيرة جنب العنوان بتفتح الشرح الكامل عند الضغط (قاعدة أحمد ٢ ديسمبر:
/// أي شرح طويل يدخل في تول تب، وعند الحقل يفضل اختصار بسيط بس عشان الـ UI مايبهدلش).
/// اتعممت من forms.dart عشان الكروت والأقسام (مش بس الحقول) تقدر تستخدمها.
Widget infoTip(String text) => Builder(builder: (context) => Tooltip(
      message: text,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 8),
      padding: const EdgeInsets.all(12),
      constraints: const BoxConstraints(maxWidth: 300),
      textStyle: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily ?? 'Cairo',
          fontFamilyFallback: const ['Cairo', 'Noto Sans Arabic'],
          fontSize: 12.5,
          height: 1.6,
          color: Colors.white),
      decoration: BoxDecoration(color: kOverlay, borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade600, width: 1.3)),
          child: Text(kQuestionMark, style: TextStyle(fontSize: 11, height: 1.1, fontWeight: FontWeight.w800, color: Colors.grey.shade700)),
        ),
      ),
    ));
