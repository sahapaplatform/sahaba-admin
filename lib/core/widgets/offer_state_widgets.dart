import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../utils/offer_state.dart';
import 'status_chip.dart';

/// شيب بيقول إن العرض منتهي أو لسه مبدأش، وبيختفي في الحالات العادية.
class OfferStatusChip extends StatelessWidget {
  final OfferPhase phase;
  const OfferStatusChip({super.key, required this.phase});

  @override
  Widget build(BuildContext context) => switch (phase) {
        OfferPhase.ended => const StatusChip('expired'),
        OfferPhase.upcoming => const StatusChip('upcoming'),
        _ => const SizedBox.shrink(),
      };
}

/// توجل «مفعّل» اللي بيحترم التواريخ: بيبان مطفى ومقفول لما العرض منتهي أو
/// لسه مبدأش، عشان مايتقراش إنه شغال. العلم المخزّن ما بيتغيّرش من هنا.
class OfferActiveSwitch extends StatelessWidget {
  final OfferPhase phase;
  final ValueChanged<bool> onChanged;
  const OfferActiveSwitch({super.key, required this.phase, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    if (offerToggleEnabled(phase)) {
      return Switch(value: phase == OfferPhase.running, onChanged: onChanged);
    }
    return Tooltip(
      message: phase == OfferPhase.ended ? kOfferEndedTip : kOfferNotStartedTip,
      child: const Switch(value: false, onChanged: null),
    );
  }
}
