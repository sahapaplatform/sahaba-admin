import 'package:sahaba_admin/features/zones/domain/zones_repo.dart';

import 'old_zones_page.dart' show kZonesSample;

export 'old_zones_page.dart' show kZonesSample;

/// fake مشترك لشاشة مناطق التشغيل: بيسجّل كل نداء وبيسمح بفشل متعمّد.
class FakeZonesRepo implements ZonesRepo {
  FakeZonesRepo({List<Map<String, dynamic>>? zones}) : zones = zones ?? kZonesSample;

  final List<Map<String, dynamic>> zones;
  final List<String> calls = [];
  Object? failWith;

  @override
  Future<List<Map<String, dynamic>>> list() async {
    calls.add('list');
    if (failWith != null) throw failWith!;
    return zones.map((z) => Map<String, dynamic>.from(z)).toList();
  }

  @override
  Future<void> save({String? id, required Map<String, dynamic> body}) async {
    calls.add('save ${id ?? 'new'} $body');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> setOpen(String id, bool open) async {
    calls.add('setOpen $id $open');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> remove(String id) async {
    calls.add('remove $id');
    if (failWith != null) throw failWith!;
  }

  @override
  void clearCache() => calls.add('clear');
}
