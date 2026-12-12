import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/couriers_repo.dart';
import '../state/courier_form_cubit.dart';
import '../state/couriers_cubit.dart';
import 'courier_documents_dialog.dart';
import 'courier_labels.dart';
import 'courier_ledger.dart';
import 'courier_location.dart';

/// شاشة "المناديب": تشغيل النظام، إضافة/تعديل/إيقاف مندوب، كود التفعيل، والعهدة والتسوية.
/// الداتا: GET/POST/PATCH admin/couriers، POST admin/couriers/:id/code، POST admin/courier-toggle.
/// الويدجت بيرسم CouriersState بس، والنداءات كلها فى CouriersCubit.
class CouriersPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final CouriersRepo? repo;

  /// الساعة اللى بيتحسب بيها عمر آخر موقع. الافتراضى الوقت الحقيقى،
  /// والاختبارات بتثبّتها عشان الـgolden ما يتغيّرش كل يوم.
  final DateTime Function()? clock;
  const CouriersPage({super.key, this.repo, this.clock});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CouriersCubit(repo: repo),
    child: _CouriersView(clock: clock),
  );
}

class _CouriersView extends StatelessWidget {
  final DateTime Function()? clock;
  const _CouriersView({this.clock});

  DateTime _now() => (clock ?? DateTime.now)();

  Future<void> _showCode(BuildContext context, String name, String code) async {
    await showDialog<void>(
      context: context,
      builder: (c) => FormDialog(
title: 'كود تفعيل $name',
cancelLabel: kCopy,
onCancel: () => copyText(c, code),
confirmLabel: kOk,
onConfirm: () => Navigator.pop(c),
child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SelectableText(
              code,
              style: const TextStyle(
                fontSize: AppText.size4xl,
                fontWeight: FontWeight.w800,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(kCourierCodeOnceTip, textAlign: TextAlign.center),
          ],
        )),
    );
  }

  Future<void> _edit(BuildContext context, [Map<String, dynamic>? k]) async {
    final cubit = context.read<CouriersCubit>();
    final name = TextEditingController(text: '${k?['name'] ?? ''}');
    final phone = TextEditingController(text: '${k?['phone'] ?? ''}');
    final notes = TextEditingController(text: '${k?['notes'] ?? ''}');
    final email = TextEditingController(text: '${k?['email'] ?? ''}');
    // نوع المركبة (اختياري) — قايمة ثابتة، و«غير محدد» معناها null.
    String? vehicle = k?['vehicle_type'] == null
        ? null
        : '${k?['vehicle_type']}';
    final ok = await showDialogChecked(
      () => BlocProvider.of<CourierFormCubit>(context, listen: false).validate(
        CourierFormInputs(
          name: name.text,
          phone: phone.text,
          email: email.text,
          notes: notes.text,
        ),
      ),
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => CourierFormCubit(),
        child: Builder(
          builder: (ctx) => FormDialog(
title: k == null ? kCourierNew : kCourierEdit,
width: AppSizes.dialogSm,
scroll: true,
cancelLabel: kAuditActionCancel,
confirmLabel: kSave,
child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: name,
                      decoration: const InputDecoration(labelText: kName),
                    ),
                    TextField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: kCourierPhoneLabel,
                      ),
                    ),
                    TextField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: kCourierEmailLabel,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: notes,
                      decoration: const InputDecoration(
                        labelText: kNotesOptional,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    StatefulBuilder(
                      builder: (ctx, setSt) => DropdownButtonFormField<String?>(
                        initialValue: vehicle,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: kCourierVehicleType,
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text(kVehicleNone),
                          ),
                          for (final v in kVehicleTypes)
                            DropdownMenuItem<String?>(
                              value: v,
                              child: Text(vehicleTypeLabel(v)),
                            ),
                        ],
                        onChanged: (v) => setSt(() => vehicle = v),
                      ),
                    ),
                  ],
                )),
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final body = CourierFormInputs(
      name: name.text,
      phone: phone.text,
      email: email.text,
      notes: notes.text,
    );
    final res = await cubit.save({
      'name': body.name.trim(),
      'phone': body.phone.trim(),
      'notes': body.notes.trim(),
      'email': body.email.trim(),
      'vehicle_type': vehicle ?? '',
    }, existing: k);
    if (res == null || !context.mounted) return;
    if (res.$2) {
      toast(context, res.$1, error: true);
      return;
    }
    if (k == null) {
      await _showCode(context, name.text.trim(), res.$1);
    } else {
      toast(context, res.$1);
    }
  }

  /// نافذة المستندات (اختيارية): تسجيل ومتابعة صلاحية بس، من غير أي بلوك على الإسناد.
  Future<void> _docs(BuildContext context, Map<String, dynamic> k) async {
    await showCourierDocuments(
      context,
      k,
      cubit: context.read<CouriersCubit>(),
      clock: clock,
    );
    if (context.mounted) context.read<CouriersCubit>().reload();
  }

  Future<void> _newCode(BuildContext context, Map<String, dynamic> k) async {
    if (!await confirmDialog(
      context,
      'كود جديد لـ ${k['name']}؟ الكود القديم والجلسة الحالية هيتقفلوا ومحتاج يدخل بالكود الجديد.',
      ok: kNewCode,
    )) {
      return;
    }
    if (!context.mounted) return;
    final res = await context.read<CouriersCubit>().newCode(k);
    if (!context.mounted) return;
    if (res.$2) {
      toast(context, res.$1, error: true);
      return;
    }
    await _showCode(context, '${k['name']}', res.$1);
  }

  /// «اقفل كل الجلسات» — بيقفل كل أجهزة المندوب من غير ما يغيّر الكود.
  Future<void> _revokeSessions(
    BuildContext context,
    Map<String, dynamic> k,
  ) async {
    if (!await confirmDialog(
      context,
      kCourierRevokeConfirm,
      ok: kCourierRevokeSessions,
    )) {
      return;
    }
    if (!context.mounted) return;
    final res = await context.read<CouriersCubit>().revokeSessions(k);
    if (!context.mounted) return;
    toast(context, res.$1, error: res.$2);
  }

  Future<void> _toggleActive(
    BuildContext context,
    Map<String, dynamic> k,
  ) async {
    final on = k['is_active'] == true;
    if (on &&
        !await confirmDialog(
          context,
          'إيقاف ${k['name']}؟ مش هيستقبل طلبات جديدة. عهدته وتسويته تفضل زي ما هي.',
          ok: kAuditActionStop,
        )) {
      return;
    }
    if (!context.mounted) return;
    final res = await context.read<CouriersCubit>().setActive(k, !on);
    if (context.mounted) toast(context, res.$1, error: res.$2);
  }

  Future<void> _setEnabled(BuildContext context, bool v) async {
    if (v &&
        !await confirmDialog(context, kCourierSystemEnableConfirm, ok: kRun)) {
      return;
    }
    if (!context.mounted) return;
    final res = await context.read<CouriersCubit>().setSystemEnabled(v);
    if (context.mounted) toast(context, res.$1, error: res.$2);
  }

  Widget _card(BuildContext context, Map<String, dynamic> k) {
    final active = k['is_active'] == true;
    final avail = k['is_available'] == true;
    // «متاح» علم من المندوب؛ التوزيع بيسأل كمان على موقع أحدث من ١٠ دقايق.
    final stale = isLocationStale(k['last_location_at'], now: _now());
    final bal = (k['balance'] as Map?)?.cast<String, dynamic>() ?? {};
    // حالة المستندات: null = مفيش مستندات مسجلة، فمفيش شريحة (المستندات اختيارية).
    final docsStatus = courierDocsStatus(k, today: _now());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '#${k['courier_number']}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: AppText.sizeLg,
                    color: kInkMuted,
                  ),
                ),
                Text(
                  '${k['name']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: AppText.sizeLg,
                  ),
                ),
                Text(
                  '${k['phone']}',
                  style: TextStyle(color: kInkSoft),
                ),
                _chip(
                  active ? kEnabled : kSuspended,
                  active ? kSuccess : kDanger,
                ),
                if (active)
                  _chip(
                    !avail
                        ? kUnavailable
                        : (stale ? kAvailableStaleLocation : kAvailable),
                    !avail ? kInkMuted : (stale ? kWarn : kSuccess),
                  ),
                if (active && avail && stale) infoTip(kStaleLocationTip),
                if (k['current_order_id'] != null)
                  _chip(kHasOrder, kWarn),
                if (k['vehicle_type'] != null)
                  _chip(vehicleTypeLabel(k['vehicle_type']), kInkMuted),
                if (docsStatus != null)
                  _chip(
                    '$kCourierDocs: ${docStatusLabel(docsStatus)}',
                    docStatusColor(docsStatus),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'طلبات مسلّمة: ${k['delivered_count'] ?? 0}   •   آخر موقع: ${_lastLocationLine(k)}',
              style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
            ),
            if (bal.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              BalanceBoxes(bal),
            ],
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 20),
            Row(
              children: [
                FilledButton.tonalIcon(
                  onPressed: () async {
                    await showCourierLedger(context, k);
                    if (context.mounted) context.read<CouriersCubit>().reload();
                  },
                  icon: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 18,
                  ),
                  label: const Text(kCashCustody),
                ),
                if (k['current_order_id'] != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    child: OutlinedButton.icon(
                      onPressed: () => showCourierLocation(
                        context,
                        '${k['current_order_id']}',
                      ),
                      icon: const Icon(Icons.place_outlined, size: 18),
                      label: const Text(kHisLocation),
                    ),
                  ),
                const Spacer(),
                PopupMenuButton<String>(
                  tooltip: kMore,
                  onSelected: (v) {
                    if (v == 'edit') _edit(context, k);
                    if (v == 'docs') _docs(context, k);
                    if (v == 'code') _newCode(context, k);
                    if (v == 'revoke') _revokeSessions(context, k);
                    if (v == 'toggle') _toggleActive(context, k);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text(kEditData)),
                    const PopupMenuItem(value: 'docs', child: Text(kCourierDocs)),
                    const PopupMenuItem(
                      value: 'code',
                      child: Text(kNewActivationCode),
                    ),
                    const PopupMenuItem(
                      value: 'revoke',
                      child: Text(kCourierRevokeSessions),
                    ),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(active ? kCourierStop : kCourierActivate),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// «آخر موقع: 2026/12/07 09:12 (قبل يومين)» — العمر هو اللى بيوضّح إن الموقع بايت.
  String _lastLocationLine(Map<String, dynamic> k) {
    final raw = k['last_location_at'];
    final at = DateTime.tryParse('${raw ?? ''}');
    if (raw == null || at == null) return kNone;
    return '${dt(raw)} (${ageLabel(_now().difference(at))})';
  }

  Widget _chip(String t, Color c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
    decoration: BoxDecoration(
      color: c.withValues(alpha: .13),
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
    child: Text(
      t,
      style: TextStyle(fontSize: AppText.sizeXs, fontWeight: FontWeight.w700, color: c),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CouriersCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          kNavCouriers,
          actions: [
            SearchBox(hint: kCourierSearchHint, onChanged: cubit.setQuery),
            IconButton(
              onPressed: cubit.reload,
              icon: const Icon(Icons.refresh),
            ),
            FilledButton.icon(
              onPressed: () => _edit(context),
              icon: const Icon(Icons.add),
              label: const Text(kCourierNew),
            ),
          ],
        ),
        Expanded(
          child: BlocBuilder<CouriersCubit, CouriersState>(
            builder: (context, s) => Loader<dynamic>(
              future: s.future,
              onRetry: cubit.reload,
              builder: (j) {
                final all = ((j as Map)['couriers'] as List)
                    .cast<Map<String, dynamic>>();
                final enabled = j['enabled'] == true;
                final rows = CouriersCubit.filter(all, s.query);
                // تنبيه المستندات: منتهية أو قرب تنتهي (١٤ يوم). عرض بس — مفيش أي بلوك.
                final attention = <Map<String, dynamic>>[
                  for (final k in all)
                    for (final d in docsNeedingAttention(
                      (k['documents'] as List?) ?? const [],
                      today: _now(),
                    ))
                      {...d, 'courier': '${k['name']}'},
                ];
                return ListView(
                  padding: pagePad(context, top: 8),
                  children: [
                    Card(
                      child: SwitchListTile(
                        value: enabled,
                        onChanged: (v) => _setEnabled(context, v),
                        title: Row(
                          children: [
                            const Text(
                              kCourierSystemEnable,
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            infoTip(kCourierSystemTip),
                          ],
                        ),
                        subtitle: Text(enabled ? kOn : kDisabled),
                      ),
                    ),
                    if (attention.isNotEmpty)
                      Card(
                        color: kWarnSoft,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.badge_outlined, color: kWarn, size: 20),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    '$kCourierDocsAlert (${attention.length})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: kWarn,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                kCourierDocsAlertBody,
                                style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              for (final d in attention.take(6))
                                Text(
                                  '${d['courier']} — ${docTypeLabel('${d['type']}')}: '
                                  '${docStatusLabel(docStatus(d['expires_on'], today: _now()) ?? DocStatus.valid)}'
                                  '${d['expires_on'] == null ? '' : ' (${dOnly(d['expires_on'])})'}',
                                  style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
                                ),
                              if (attention.length > 6)
                                Text(
                                  '+${attention.length - 6}',
                                  style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
                                ),
                            ],
                          ),
                        ),
                      ),
                    if (rows.isEmpty)
                      emptyState(all.isEmpty ? kCouriersEmptyAdd : kNoResults),
                    for (final k in rows) _card(context, k),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
