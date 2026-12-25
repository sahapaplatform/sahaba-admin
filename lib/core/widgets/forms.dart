import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../utils/compress.dart';
import '../core.dart';
export 'pending_image.dart';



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
      this.label = kImageLabel});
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
      if (mounted) toast(context, kImageTooLarge, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final prepared = await prepareImage(bytes);
      if (prepared == null) {
        if (mounted) toast(context, kNotAnImage, error: true);
        if (mounted) setState(() => _busy = false);
        return;
      }
      if (prepared.bytes.length > 2 * 1024 * 1024) {
        if (mounted) toast(context, kImageStillLarge, error: true);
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
      decoration: BoxDecoration(color: kFill, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: const Icon(Icons.image_outlined, color: kInkMuted),
    );
    if (pend != null) {
      thumb = ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Image.memory(pend.bytes, width: 64, height: 64, fit: BoxFit.cover));
    } else if (url.startsWith('http')) {
      thumb = ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Image.network(url, width: 64, height: 64, fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined)),
      );
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      thumb,
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Wrap(spacing: 8, runSpacing: 4, children: [
          OutlinedButton.icon(
            onPressed: _busy ? null : _pick,
            icon: _busy
                ? const AppSpinner(size: AppSizes.spinnerSm)
                : const Icon(Icons.upload_outlined, size: 18),
            label: Text(has ? 'تغيير ${widget.label}' : 'رفع ${widget.label}'),
          ),
          if (has && !_busy) TextButton(onPressed: _clear, child: const Text(kRemove)),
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

/// عنوان حقل مع أيقونة شرح اختيارية جنبه
Widget fieldLabel(String label, [String? tip]) => Row(mainAxisSize: MainAxisSize.min, children: [
      Flexible(child: Text(label, overflow: TextOverflow.ellipsis, maxLines: 1)),
      if (tip != null && tip.isNotEmpty) infoTip(tip),
    ]);

/// نافذة تحقق + حفظ.
///
/// لو [submit] اتمرّرت، الإرسال للسيرفر بيحصل **جوّه** النافذة: لو رجّعت رسالة،
/// النافذة تفضل مفتوحة، والقيمة اللى المستخدم كتبها تفضل زى ما هى، والرسالة
/// تظهر جوّه النافذة. قبل كده النداء كان بيقفل النافذة الأول وبعدين يبعت، فأى
/// رفض من السيرفر (مثلًا `MIN_SELECT_TOO_BIG`) كان بيضيّع الإدخال ويطلّع توست برّه.
Future<bool> showForm(BuildContext context, String title, List<Widget> children,
    {String ok = kSave,
    double width = 400,
    String? Function()? check,
    Future<String?> Function()? submit}) async {
  if (submit == null) {
    final r = await showDialogChecked(
      check ?? () => null,
      context: context,
      builder: (c) => FormDialog(
          title: title,
          width: width,
          scroll: true,
          cancelLabel: kAuditActionCancel,
          confirmLabel: ok,
          child: Column(mainAxisSize: MainAxisSize.min, children: children)),
    );
    return r == true;
  }
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => _SubmittingForm(
        title: title, width: width, ok: ok, check: check, submit: submit, children: children),
  );
  return r == true;
}

/// النافذة اللى بتحفظ جوّاها: تحقق محلى، وبعدين إرسال، والرسالة جوّه النافذة.
class _SubmittingForm extends StatefulWidget {
  final String title;
  final double width;
  final String ok;
  final String? Function()? check;
  final Future<String?> Function() submit;
  final List<Widget> children;
  const _SubmittingForm(
      {required this.title,
      required this.width,
      required this.ok,
      required this.check,
      required this.submit,
      required this.children});

  @override
  State<_SubmittingForm> createState() => _SubmittingFormState();
}

class _SubmittingFormState extends State<_SubmittingForm> {
  String? _error;
  bool _busy = false;

  Future<void> _send() async {
    final local = widget.check?.call();
    if (local != null) {
      setState(() => _error = local);
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });
    final msg = await widget.submit();
    if (!mounted) return;
    if (msg != null) {
      setState(() {
        _error = msg;
        _busy = false;
      });
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => FormDialog(
        title: widget.title,
        width: widget.width,
        scroll: true,
        cancelLabel: kAuditActionCancel,
        confirmLabel: widget.ok,
        busy: _busy,
        onConfirm: _send,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ...widget.children,
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(children: [
                const Icon(Icons.error_outline, color: kDanger, size: 18),
                const SizedBox(width: 6),
                Flexible(child: Text(_error!, style: const TextStyle(color: kDanger))),
              ]),
            ),
        ]),
      );
}
