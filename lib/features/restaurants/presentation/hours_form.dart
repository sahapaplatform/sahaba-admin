import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../state/hours_cubit.dart';

/// حوار ساعات العمل: بيرسم HoursState بس، وكل تغيير بيروح للـHoursCubit.
class RestaurantHoursForm extends StatelessWidget {
  final Map<String, dynamic> r;
  final List<Map<String, dynamic>> hours;
  const RestaurantHoursForm(this.r, this.hours, {super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HoursCubit(r['id'] as String, hours),
    child: _HoursDialog(r: r),
  );
}

class _HoursDialog extends StatelessWidget {
  final Map<String, dynamic> r;
  const _HoursDialog({required this.r});

  static const _names = [
    kSunday,
    kMondayShort,
    kTuesdayShort,
    kWednesdayShort,
    kThursday,
    kFriday,
    kSaturday,
  ];

  Future<void> _pickTime(BuildContext context, int d, bool open) async {
    final c = context.read<HoursCubit>();
    final t = await showTimePicker(
      context: context,
      initialTime: open ? c.state.open[d] : c.state.close[d],
    );
    if (t == null) return;
    if (open) {
      c.setOpen(d, t);
    } else {
      c.setClose(d, t);
    }
  }

  Future<void> _save(BuildContext context) async {
    final c = context.read<HoursCubit>();
    try {
      await c.save();
      if (!context.mounted) return;
      toast(context, kHoursSaved);
      Navigator.pop(context, true);
    } catch (e) {
      if (!context.mounted) return;
      toast(context, errText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HoursCubit, HoursState>(
      builder: (context, s) => AlertDialog(
        title: Text('ساعات عمل ${r['name']}'),
        content: SizedBox(
          width: AppSizes.square,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(kOpen24h),
                  value: s.always,
                  onChanged: (v) => context.read<HoursCubit>().setAlways(v),
                ),
                if (!s.always) ...[
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      kHoursAfterMidnightTip,
                      style: TextStyle(fontSize: AppText.sizeXs, color: kInkMuted),
                    ),
                  ),
                  for (var d = 0; d < 7; d++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 60,
                            child: Text(
                              _names[d],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Switch(
                            value: !s.closed[d],
                            onChanged: (v) =>
                                context.read<HoursCubit>().setDayOpen(d, v),
                          ),
                          if (s.closed[d])
                            const Expanded(
                              child: Text(
                                kOnLeave,
                                style: TextStyle(color: kInkMuted),
                              ),
                            )
                          else ...[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _pickTime(context, d, true),
                                child: Text('من ${formatClock(s.open[d])}'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _pickTime(context, d, false),
                                child: Text('إلى ${formatClock(s.close[d])}'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () =>
                          context.read<HoursCubit>().copySundayToAll(),
                      child: const Text(kCopySundayToAll),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(kAuditActionCancel),
          ),
          FilledButton(
            onPressed: s.busy ? null : () => _save(context),
            child: const Text(kSave),
          ),
        ],
      ),
    );
  }
}
