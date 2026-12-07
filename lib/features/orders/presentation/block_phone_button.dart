import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../../../core/theme/app_colors.dart';
import 'blocked_phones_data.dart';

/// Block / unblock button for one order's phone number, shown inside the order dialog.
class BlockPhoneButton extends StatefulWidget {
  final String restaurantId;
  final String phone;
  const BlockPhoneButton({super.key, required this.restaurantId, required this.phone});
  @override
  State<BlockPhoneButton> createState() => _BlockPhoneButtonState();
}

class _BlockPhoneButtonState extends State<BlockPhoneButton> {
  String? _blockId; // id of the block row when this phone is blocked at this restaurant
  bool _loaded = false;
  bool _busy = false;
  bool _confirm = false; // inline confirm, so nothing opens on top of the order dialog

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final rows = await loadBlockedPhones(restaurantId: widget.restaurantId);
      String? id;
      for (final r in rows) {
        if (r['phone'] == widget.phone) id = r['id'] as String?;
      }
      if (mounted) setState(() {
            _blockId = id;
            _loaded = true;
          });
    } catch (_) {
      if (mounted) setState(() => _loaded = true);
    }
  }

  Future<void> _toggle() async {
    final blocked = _blockId != null;
    // واحد في المرة: التأكيد بيتفتح جوه نفس السطح، مش dialog فوق اللي مفتوح.
    if (!blocked && !_confirm) {
      setState(() => _confirm = true);
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = true;
      _confirm = false;
    });
    try {
      if (blocked) {
        await Api.i.remove('blocked-phones', _blockId!);
      } else {
        await Api.i.create('blocked-phones', {'restaurant_id': widget.restaurantId, 'phone': widget.phone});
      }
      await _refresh();
      if (mounted) toast(context, blocked ? phoneUnblockedDone : phoneBlockedDone);
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || !RegExp(r'^01[0-9]{9}$').hasMatch(widget.phone)) return const SizedBox.shrink();
    final blocked = _blockId != null;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _toggle,
            icon: Icon(blocked ? Icons.lock_open : Icons.block, size: 18),
            label: Text(blocked ? unblockPhoneBtn : blockPhoneBtn),
            style: OutlinedButton.styleFrom(foregroundColor: blocked ? null : Colors.red),
          ),
        ),
        if (_confirm) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: kDangerSoft, borderRadius: BorderRadius.circular(10)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text(blockPhoneConfirm),
              const SizedBox(height: 6),
              Row(children: [
                TextButton(
                    onPressed: () => setState(() => _confirm = false),
                    child: const Text(kBack)),
                const SizedBox(width: 8),
                FilledButton(
                    onPressed: _busy ? null : _toggle,
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text(blockPhoneTitle)),
              ]),
            ]),
          ),
        ],
      ]),
    );
  }
}
