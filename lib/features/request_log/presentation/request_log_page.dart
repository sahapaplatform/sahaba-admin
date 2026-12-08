import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/request_log_repo.dart';
import '../state/request_log_cubit.dart';

/// تدقيق عمليات الأدمن: قراءة بس من admin_request_log، بفلتر تاريخ وفاعل ونتيجة.
class RequestLogPage extends StatelessWidget {
  final RequestLogRepo? repo;
  const RequestLogPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => RequestLogCubit(repo: repo),
        child: const _View(),
      );
}

const _statusCodes = ['200', '201', '204', '400', '401', '403', '404', '409', '422', '429', '500'];

String _outcomeAr(Object? o) => switch ('$o') {
      'ok' => kReqLogOk,
      'error' => kReqLogErr,
      'in_flight' => kReqLogInFlight,
      final x => x,
    };

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) => BlocBuilder<RequestLogCubit, RequestLogState>(
        builder: (context, s) {
          final c = context.read<RequestLogCubit>();
          final actorIds = s.actors.keys.toList()..sort((a, b) => s.actors[a]!.compareTo(s.actors[b]!));
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PageHeader(kNavRequestLog, actions: [
              IconButton(onPressed: c.load, icon: const Icon(Icons.refresh)),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                _DateBtn(label: kReqLogFrom, value: s.from, onPick: c.setFrom),
                _DateBtn(label: kReqLogTo, value: s.to, onPick: c.setTo),
                SizedBox(
                  width: AppSizes.media,
                  child: DropdownButtonFormField<String?>(
                    initialValue: actorIds.contains(s.actorId) ? s.actorId : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: kReqLogActor, isDense: true, border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem<String?>(value: null, child: Text(kReqLogAllActors)),
                      for (final id in actorIds)
                        DropdownMenuItem<String?>(value: id, child: Text(s.actors[id]!, overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: c.setActor,
                  ),
                ),
                SizedBox(
                  width: AppSizes.media,
                  child: DropdownButtonFormField<String?>(
                    initialValue: s.status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: kReqLogResult, isDense: true, border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem<String?>(value: null, child: Text(kReqLogAllResults)),
                      for (final st in _statusCodes) DropdownMenuItem<String?>(value: st, child: Text(st)),
                    ],
                    onChanged: c.setStatus,
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(kReqLogRead, style: const TextStyle(fontSize: 11.5, color: kInkSoft, height: 1.5)),
            ),
            Expanded(child: _Body(s: s, c: c)),
          ]);
        },
      );
}

class _DateBtn extends StatelessWidget {
  const _DateBtn({required this.label, required this.value, required this.onPick});
  final String label;
  final DateTime? value;
  final void Function(DateTime?) onPick;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.event, size: 18),
          label: Text('$label: ${value == null ? '—' : dOnly(value!.toIso8601String())}'),
          onPressed: () async {
            final now = DateTime.now();
            final d = await showDatePicker(
              context: context,
              initialDate: value ?? now,
              firstDate: DateTime(2026, 1, 1),
              lastDate: now,
            );
            if (d != null) onPick(d);
          },
        ),
        if (value != null)
          IconButton(tooltip: kReqLogClearDate, onPressed: () => onPick(null), icon: const Icon(Icons.close, size: 18)),
      ]);
}

class _Body extends StatelessWidget {
  const _Body({required this.s, required this.c});
  final RequestLogState s;
  final RequestLogCubit c;

  @override
  Widget build(BuildContext context) {
    if (s.loading) return const Center(child: CircularProgressIndicator());
    if (s.error && s.rows.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(kReqLogFailed),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(onPressed: c.load, child: const Text(kRetry)),
        ]),
      );
    }
    if (s.rows.isEmpty) return emptyPage(kReqLogEmpty);
    final extra = s.hasMore || s.error ? 1 : 0;
    return ListView.separated(
      padding: pagePad(context, top: 8),
      itemCount: s.rows.length + 1 + extra,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, i) {
        if (i == s.rows.length + extra) {
          return const SizedBox(height: AppSpacing.md);
        }
        if (i == s.rows.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Column(children: [
              if (s.error) const Text(kReqLogFailed, style: TextStyle(fontSize: 12, color: kInkSoft)),
              Text('$kAuditShownRows${s.rows.length}', style: const TextStyle(fontSize: 11.5, color: kInkMuted)),
              const SizedBox(height: AppSpacing.xs),
              s.loadingMore
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : OutlinedButton(onPressed: c.loadOlder, child: const Text(kAuditLoadOlder)),
            ]),
          );
        }
        final r = s.rows[i];
        final mail = '${r['actor_email'] ?? ''}'.trim();
        final ok = '${r['outcome']}' == 'ok';
        return Card(
          child: ListTile(
            dense: true,
            title: Text('${r['method'] ?? ''}  ${r['route'] ?? ''}', textDirection: TextDirection.ltr, textAlign: TextAlign.start),
            subtitle: Text([
              dt(r['created_at']),
              mail.isEmpty ? kReqLogNoActor : mail,
              if ('${r['aal'] ?? ''}'.isNotEmpty) '${r['aal']}',
              if ('${r['ip'] ?? ''}'.isNotEmpty) '${r['ip']}',
            ].join('  •  ')),
            trailing: Text(
              '${r['status'] ?? '—'}  ${_outcomeAr(r['outcome'])}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: ok ? kInkSoft : Colors.red.shade700),
            ),
          ),
        );
      },
    );
  }
}
