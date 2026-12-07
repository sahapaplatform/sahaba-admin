// نسخة من حوار الأرقام المحجوبة قبل الـrefactor — عشان صورة «قبل». التغييرات: setState بلوك، والداتا من دالة فيك.
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';

Future<List<Map<String, dynamic>>> Function({String? restaurantId}) oldLoadBlocked = ({restaurantId}) async => [];

/// List of every blocked number (optionally for one restaurant) with an unblock action.
class OldBlockedPhonesDialog extends StatefulWidget {
  final List<Map<String, dynamic>> restaurants;
  final String? restaurantId;
  const OldBlockedPhonesDialog({super.key, required this.restaurants, this.restaurantId});
  @override
  State<OldBlockedPhonesDialog> createState() => _OldBlockedPhonesDialogState();
}

class _OldBlockedPhonesDialogState extends State<OldBlockedPhonesDialog> {
  late Future<List<Map<String, dynamic>>> _f = oldLoadBlocked(restaurantId: widget.restaurantId);

  String _rname(dynamic id) {
    for (final r in widget.restaurants) {
      if (r['id'] == id) return '${r['name']}';
    }
    return '';
  }

  Future<void> _unblock(Map<String, dynamic> b) async {
    try {
      await Future<void>.value();
      if (mounted) {
        toast(context, phoneUnblockedDone);
        setState(() {
          _f = oldLoadBlocked(restaurantId: widget.restaurantId);
        });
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
          onRetry: () => setState(() {
            _f = oldLoadBlocked(restaurantId: widget.restaurantId);
          }),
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
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text(kClose))],
    );
  }
}
