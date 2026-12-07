import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import 'courier_location.dart';

class LocationDialog extends StatefulWidget {
  final String orderId;
  const LocationDialog(this.orderId, {super.key});
  @override
  State<LocationDialog> createState() => _LocationDialogState();
}

class _LocationDialogState extends State<LocationDialog> {
  @override
  Widget build(BuildContext context) {
    return FormDialog(
title: kCourierLocation,
width:  AppSizes.dialogLg,
scroll: true,
confirmLabel: kClose,
onConfirm: () => Navigator.pop(context),
child: CourierLocationPanel(widget.orderId));
  }
}
