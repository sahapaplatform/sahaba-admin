import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../network/api.dart';
import '../utils/compress.dart';
import '../core.dart';

/// Holds an image picked before the owning record exists (new restaurant).
class PendingImage {
  PreparedImage? image;
}

/// Image picker with upload (gallery, camera or computer) and a preview. No manual URLs.
class ImageField extends StatefulWidget {
  final TextEditingController controller;
  final String? restaurantId; // null while creating: the image is kept in [pending] and uploaded after save
  final String kind; // items | categories | logo | cover
  final PendingImage? pending;
  final String label;
  const ImageField(
      {super.key,
      required this.controller,
      required this.restaurantId,
      required this.kind,
      this.pending,
      this.label = 'الصورة'});
  @override
  State<ImageField> createState() => _ImageFieldState();
}

class _ImageFieldState extends State<ImageField> {
  bool _busy = false;

  Future<void> _pick() async {
    final r = await FilePicker.pickFiles(type: FileType.image);
    if (r.isEmpty) return;
    final f = r.first;
    final bytes = await f.readAsBytes();
    if (bytes.length > 20 * 1024 * 1024) {
      if (mounted) toast(context, 'الصورة أكبر من 20 ميجا', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final prepared = await prepareImage(bytes);
      if (prepared == null) {
        if (mounted) toast(context, 'الملف ده مش صورة نقراها. جرّب jpg أو png أو webp', error: true);
        if (mounted) setState(() => _busy = false);
        return;
      }
      if (prepared.bytes.length > 2 * 1024 * 1024) {
        if (mounted) toast(context, 'الصورة لسه أكبر من 2 ميجا بعد الضغط. جرّب صورة تانية', error: true);
        if (mounted) setState(() => _busy = false);
        return;
      }
      if (widget.restaurantId == null) {
        widget.pending?.image = prepared;
        widget.controller.text = '';
      } else {
        final url = await Api.i.uploadImage(widget.restaurantId!, widget.kind, prepared.ext, prepared.bytes);
        widget.controller.text = url;
      }
      if (mounted) toast(context, 'اتضغطت: ${prepared.summary}');
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  void _clear() {
    widget.controller.text = '';
    widget.pending?.image = null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.controller.text.trim();
    final pend = widget.pending?.image;
    final has = pend != null || url.startsWith('http');
    Widget thumb = Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
      child: const Icon(Icons.image_outlined, color: Colors.grey),
    );
    if (pend != null) {
      thumb = ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(pend.bytes, width: 64, height: 64, fit: BoxFit.cover));
    } else if (url.startsWith('http')) {
      thumb = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(url, width: 64, height: 64, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined)),
      );
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      thumb,
      const SizedBox(width: 12),
      Expanded(
        child: Wrap(spacing: 8, runSpacing: 4, children: [
          OutlinedButton.icon(
            onPressed: _busy ? null : _pick,
            icon: _busy
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.upload_outlined, size: 18),
            label: Text(has ? 'تغيير ${widget.label}' : 'رفع ${widget.label}'),
          ),
          if (has && !_busy) TextButton(onPressed: _clear, child: const Text('إزالة')),
        ]),
      ),
    ]);
  }
}

TextField numField(TextEditingController c, String label, {String? tip}) => TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(label: tip == null ? null : fieldLabel(label, tip), labelText: tip == null ? label : null),
    );

/// أيقونة "؟" صغيرة جنب العنوان بتفتح الشرح الكامل عند الضغط (قاعدة أحمد ٢ ديسمبر:
/// أي شرح طويل يدخل في تول تب، وعند الحقل يفضل اختصار بسيط بس عشان الـ UI مايبهدلش).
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
      decoration: BoxDecoration(color: const Color(0xF0333333), borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade600, width: 1.3)),
          child: Text('؟', style: TextStyle(fontSize: 11, height: 1.1, fontWeight: FontWeight.w800, color: Colors.grey.shade700)),
        ),
      ),
    ));

/// عنوان حقل مع أيقونة شرح اختيارية جنبه
Widget fieldLabel(String label, [String? tip]) => Row(mainAxisSize: MainAxisSize.min, children: [
      Flexible(child: Text(label, overflow: TextOverflow.ellipsis, maxLines: 1)),
      if (tip != null && tip.isNotEmpty) infoTip(tip),
    ]);

Future<bool> showForm(BuildContext context, String title, List<Widget> children,
    {String ok = 'حفظ', double width = 400, String? Function()? check}) async {
  final r = await showDialogChecked(
    check ?? () => null,
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: width,
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: children)),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ok)),
      ],
    ),
  );
  return r == true;
}
