import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';

/// المتجر ناقصه كود؟ الحقلين دول من عقد الـAPI (صف 819b) على صف المتجر:
/// `has_merchant_code` و`has_reception_code`. لو الحقلين مش موجودين (الـAPI
/// لسه مش منشور بالراوت) بنرجّع false — الزرار مبيظهرش على الفاضي.
bool storeNeedsCodes(Map<String, dynamic> r) =>
    r['has_merchant_code'] == false || r['has_reception_code'] == false;

/// حوار الأكواد الجديدة: الاتنين بيتعرضوا مرة واحدة بس، وكل واحد ليه زرار نسخ.
class IssuedCodesDialog extends StatelessWidget {
  const IssuedCodesDialog({
    super.key,
    required this.storeName,
    required this.merchantCode,
    required this.receptionCode,
  });

  final String storeName;
  final String merchantCode;
  final String receptionCode;

  @override
  Widget build(BuildContext context) {
    Widget line(String label, String code) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: AppText.sizeSm)),
            const SizedBox(height: AppSpacing.xs),
            Row(children: [
              Expanded(
                child: SelectableText(
                  code,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      fontSize: AppText.sizeXl, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ),
              IconButton(
                onPressed: () => copyText(context, code),
                icon: const Icon(Icons.copy_all_outlined),
                tooltip: kCopy,
              ),
            ]),
          ],
        );

    return FormDialog(
      title: '$kIssueCodesTitle — $storeName',
      cancelLabel: kCopy,
      onCancel: () =>
          copyText(context, '$kMerchantCode: $merchantCode\n$kReceptionCode: $receptionCode'),
      confirmLabel: kDone,
      onConfirm: () => Navigator.pop(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kIssueCodesOnceTip,
              style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
          const SizedBox(height: AppSpacing.md),
          line(kMerchantCode, merchantCode),
          const SizedBox(height: AppSpacing.md),
          line(kReceptionCode, receptionCode),
        ],
      ),
    );
  }
}
