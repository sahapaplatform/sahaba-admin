
import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/network/concurrency_gate.dart';

/// السيرفر عنده ٨ اتصالات داتابيز، والشاشة كانت بتضرب ٩ نداءات متوازية
/// فبعضها كان بيعلّق. السقف في الكلاينت لازم يتحقق فعلًا تحت حمل.
void main() {
  test('مايعديش السقف مهما كان عدد النداءات المتوازية', () async {
    final g = ConcurrencyGate(4);
    var running = 0;
    var peak = 0;
    final jobs = List<Future<void>>.generate(12, (_) async {
      await g.acquire();
      running++;
      if (running > peak) peak = running;
      await Future<void>.delayed(const Duration(milliseconds: 5));
      running--;
      g.release();
    });
    await Future.wait(jobs);
    expect(peak, 4);
    expect(g.active, 0);
    expect(g.waiting, 0);
  });

  test('المستنيين بيدخلوا بالدور كلهم ومحدش بيتعلق', () async {
    final g = ConcurrencyGate(2);
    final done = <int>[];
    await Future.wait(List<Future<void>>.generate(9, (i) async {
      await g.acquire();
      await Future<void>.delayed(Duration(milliseconds: 1 + (i % 3)));
      done.add(i);
      g.release();
    }));
    expect(done.length, 9);
    expect(g.active, 0);
    expect(g.waiting, 0);
  });

  test('release من غير acquire ما بينزلش العدّاد تحت الصفر', () {
    final g = ConcurrencyGate(2);
    g.release();
    expect(g.active, 0);
  });
}
