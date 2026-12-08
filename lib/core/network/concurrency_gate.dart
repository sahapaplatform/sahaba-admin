import 'dart:async';

/// سقف النداءات المتوازية على الـAPI.
///
/// پول اتصالات الداتابيز في السيرفر ٨ اتصالات، وشاشة المتاجر كانت بتضرب ٩
/// نداءات في نفس اللحظة (bundle + ٦ قوايم مرجعية + الاشتراكات + الإعلانات).
/// النداء اللي مايلاقيش اتصال كان بيعلّق لحد ما الـinvocation يموت: السجل
/// السيرفر بيوري `in_flight` ومفيش `finished_at`، والعميل بيشوف 546 أو مهلة.
/// ٤ هو نفس الرقم اللي الـbundle نفسه بيمشي بيه جوه السيرفر.
class ConcurrencyGate {
  ConcurrencyGate(this.max) : assert(max > 0);

  final int max;
  int _active = 0;
  final List<Completer<void>> _waiting = [];

  /// كام نداء شغال دلوقتي.
  int get active => _active;

  /// كام نداء مستني دوره.
  int get waiting => _waiting.length;

  /// بتستنى لحد ما يبقى فيه مكان، وبعدها لازم `release()` في finally.
  Future<void> acquire() {
    if (_active < max) {
      _active++;
      return Future<void>.value();
    }
    final c = Completer<void>();
    _waiting.add(c);
    return c.future;
  }

  /// بتفضّي المكان. لو فيه مستنيين، اللي بعدهم بياخد المكان على طول من غير
  /// ما العدّاد ينزل ويطلع (وإلا حد تاني ياخد نفس المكان).
  void release() {
    if (_waiting.isNotEmpty) {
      _waiting.removeAt(0).complete();
      return;
    }
    if (_active > 0) _active--;
  }
}
