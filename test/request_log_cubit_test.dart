import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/request_log/domain/request_log_repo.dart';
import 'package:sahaba_admin/features/request_log/state/request_log_cubit.dart';

class _Repo implements RequestLogRepo {
  final calls = <Map<String, String?>>[];
  bool failFirst = false;
  bool failOlder = false;

  @override
  Future<RequestLogPage> page({String? from, String? to, String? actorId, String? status, String? before}) async {
    calls.add({'from': from, 'to': to, 'actor_id': actorId, 'status': status, 'before': before});
    if (before == null) {
      if (failFirst) throw Exception('x');
      return const RequestLogPage([
        {'id': 'a', 'actor_id': 'u1', 'actor_email': 'one@x.com', 'outcome': 'ok', 'status': 200},
        {'id': 'b', 'actor_id': 'u2', 'actor_email': '', 'outcome': 'error', 'status': 500},
      ], hasMore: true, nextCursor: '2026-12-08T10:00:00.000Z|a');
    }
    if (failOlder) throw Exception('x');
    return const RequestLogPage([
      {'id': 'c', 'actor_id': 'u1', 'actor_email': 'one@x.com', 'outcome': 'in_flight'},
    ]);
  }
}

Future<void> _settle(RequestLogCubit c) async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  test('أول تحميل: الصفوف + hasMore + قايمة الفاعلين من الإيميلات', () async {
    final r = _Repo();
    final c = RequestLogCubit(repo: r);
    await _settle(c);
    expect(c.state.loading, isFalse);
    expect(c.state.rows.map((e) => e['id']), ['a', 'b']);
    expect(c.state.hasMore, isTrue);
    expect(c.state.actors, {'u1': 'one@x.com', 'u2': 'u2'});
    await c.close();
  });

  test('حمّل الأقدم: بيبعت before من next_cursor ويضيف الصفوف ويقفل الزر', () async {
    final r = _Repo();
    final c = RequestLogCubit(repo: r);
    await _settle(c);
    await c.loadOlder();
    expect(r.calls.map((e) => e['before']), [null, '2026-12-08T10:00:00.000Z|a']);
    expect(c.state.rows.map((e) => e['id']), ['a', 'b', 'c']);
    expect(c.state.hasMore, isFalse);
    expect(c.state.loadingMore, isFalse);
    await c.close();
  });

  test('فشل حمّل الأقدم: الصفوف اللي ظاهرة تفضل وerror بيتفعّل', () async {
    final r = _Repo()..failOlder = true;
    final c = RequestLogCubit(repo: r);
    await _settle(c);
    await c.loadOlder();
    expect(c.state.error, isTrue);
    expect(c.state.rows.map((e) => e['id']), ['a', 'b']);
    expect(c.state.hasMore, isTrue);
    await c.close();
  });

  test('فشل أول تحميل: error وصفوف فاضية', () async {
    final r = _Repo()..failFirst = true;
    final c = RequestLogCubit(repo: r);
    await _settle(c);
    expect(c.state.error, isTrue);
    expect(c.state.rows, isEmpty);
    await c.close();
  });

  test('الفلاتر: من/إلى تاريخ UTC ونتيجة وفاعل بيتنقلوا للسيرفر ويعيدوا التحميل', () async {
    final r = _Repo();
    final c = RequestLogCubit(repo: r);
    await _settle(c);
    c.setFrom(DateTime(2026, 12, 1));
    await _settle(c);
    c.setTo(DateTime(2026, 12, 2));
    await _settle(c);
    c.setStatus('500');
    await _settle(c);
    c.setActor('u1');
    await _settle(c);
    final last = r.calls.last;
    expect(last['status'], '500');
    expect(last['actor_id'], 'u1');
    expect(DateTime.parse(last['from']!).isUtc, isTrue);
    expect(DateTime.parse(last['from']!).toLocal().day, 1);
    // إلى تاريخ: آخر لحظة في اليوم المحلي.
    expect(DateTime.parse(last['to']!).toLocal().day, 2);
    expect(DateTime.parse(last['to']!).toLocal().hour, 23);
    // مسح الفلتر يرجّع القيمة null للسيرفر.
    c.setStatus(null);
    await _settle(c);
    expect(r.calls.last['status'], isNull);
    expect(c.state.status, isNull);
    await c.close();
  });
}
