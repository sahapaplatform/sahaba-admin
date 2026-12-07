import 'package:material_ui/material_ui.dart';

class PayRow {
  int? govId; // null = الافتراضي
  bool saved;
  final pk = TextEditingController();
  final pf = TextEditingController();
  final dk = TextEditingController();
  final df = TextEditingController();
  final of = TextEditingController();
  PayRow({this.govId, this.saved = false});
  void dispose() {
    pk.dispose();
    pf.dispose();
    dk.dispose();
    df.dispose();
    of.dispose();
  }

  void fill(Map v) {
    pk.text = '${v['per_km_pickup'] ?? ''}';
    pf.text = '${v['pickup_fee'] ?? ''}';
    dk.text = '${v['per_km_delivery'] ?? ''}';
    df.text = '${v['delivery_fee'] ?? ''}';
    // order_fee بييجى من السيرفر دايمًا (0 لو مش متسجل)، والباك اند بيحافظ على المحفوظ لو مش مبعوت.
    of.text = '${v['order_fee'] ?? 0}';
  }
}
