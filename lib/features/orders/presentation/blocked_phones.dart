import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../../../core/theme/app_colors.dart';

/// Blocked phone numbers: a blocked number cannot place orders at that restaurant.
/// Data lives in the backend (`blocked-phones`); nothing is hard-coded here.
Future<List<Map<String, dynamic>>> loadBlockedPhones({String? restaurantId}) {
  Api.i.clearCache();
  return Api.i.list('blocked-phones', query: {if (restaurantId != null) 'restaurant_id': restaurantId});
}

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
                    child: const Text('رجوع')),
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

/// List of every blocked number (optionally for one restaurant) with an unblock action.
class BlockedPhonesDialog extends StatefulWidget {
  final List<Map<String, dynamic>> restaurants;
  final String? restaurantId;
  const BlockedPhonesDialog({super.key, required this.restaurants, this.restaurantId});
  @override
  State<BlockedPhonesDialog> createState() => _BlockedPhonesDialogState();
}

class _BlockedPhonesDialogState extends State<BlockedPhonesDialog> {
  late Future<List<Map<String, dynamic>>> _f = loadBlockedPhones(restaurantId: widget.restaurantId);

  String _rname(dynamic id) {
    for (final r in widget.restaurants) {
      if (r['id'] == id) return '${r['name']}';
    }
    return '';
  }

  Future<void> _unblock(Map<String, dynamic> b) async {
    try {
      await Api.i.remove('blocked-phones', b['id'] as String);
      if (mounted) {
        toast(context, phoneUnblockedDone);
        setState(() => _f = loadBlockedPhones(restaurantId: widget.restaurantId));
      }
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(blockedPhonesTitle),
      content: SizedBox(
        width: 460,
        child: Loader<List<Map<String, dynamic>>>(
          future: _f,
          onRetry: () => setState(() => _f = loadBlockedPhones(restaurantId: widget.restaurantId)),
          builder: (rows) {
            if (rows.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text(blockedPhonesEmpty));
            return ListView(
              shrinkWrap: true,
              children: [
                for (final b in rows)
                  ListTile(
                    title: SelectableText('${b['phone']}'),
                    subtitle: Text([_rname(b['restaurant_id']), dt(b['created_at'])].where((e) => e.isNotEmpty).join('  •  ')),
                    trailing: TextButton(onPressed: () => _unblock(b), child: const Text(unblockPhoneBtn)),
                  ),
              ],
            );
          },
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق'))],
    );
  }
}
