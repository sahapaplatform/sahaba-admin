import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'api.dart';
import 'compress.dart';
import 'common.dart';

/// Text field for an image URL with an upload button and a preview.
class ImageField extends StatefulWidget {
  final TextEditingController controller;
  final String restaurantId;
  final String kind; // items | categories | logo
  const ImageField({super.key, required this.controller, required this.restaurantId, required this.kind});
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
      final url = await Api.i.uploadImage(widget.restaurantId, widget.kind, prepared.ext, prepared.bytes);
      widget.controller.text = url;
      if (mounted) toast(context, 'اتضغطت: ${prepared.summary}');
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.controller.text.trim();
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Expanded(
        child: TextField(
          controller: widget.controller,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'رابط الصورة (اختياري)'),
        ),
      ),
      const SizedBox(width: 8),
      if (url.startsWith('http'))
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.network(url, width: 44, height: 44, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined)),
        ),
      IconButton(
        onPressed: _busy ? null : _pick,
        tooltip: 'رفع صورة',
        icon: _busy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.upload_outlined),
      ),
    ]);
  }
}

TextField numField(TextEditingController c, String label) => TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
    );

Future<bool> showForm(BuildContext context, String title, List<Widget> children,
    {String ok = 'حفظ', double width = 400}) async {
  final r = await showDialog<bool>(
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
