import 'package:sahaba_admin/features/zones/domain/zones_repo.dart';

import 'old_zones_page.dart' show kZonesSample;

export 'old_zones_page.dart' show kZonesSample;

/// داتا فيك لشاشة المفتاحين (2026-12-09): محافظات، وتحت كل واحدة أحياؤها.
/// الشكل نفسه اللى `GET /admin/coverage` بيرجّعه.
const kCoverageSample = <Map<String, dynamic>>[
  {
    'governorate_id': 3,
    'governorate_name': 'الإسكندرية',
    'governorate_open': true,
    'stores_visible': 17,
    'stores_total': 37,
    'areas': [
      {
        'id': 'a1',
        'name_ar': 'سموحة',
        'is_active': true,
        'is_open': true,
        'polygon': [
          [31.20, 29.92],
          [31.26, 29.99],
          [31.15, 30.02],
        ],
      },
      {'id': 'a2', 'name_ar': 'سيدي بشر', 'is_active': true, 'is_open': false, 'polygon': []},
    ],
  },
  {
    'governorate_id': 1,
    'governorate_name': 'القاهرة',
    'governorate_open': false,
    'stores_visible': 0,
    'stores_total': 5,
    'areas': [],
  },
];

/// fake مشترك لشاشة مناطق التشغيل: بيسجّل كل نداء وبيسمح بفشل متعمّد.
class FakeZonesRepo implements ZonesRepo {
  FakeZonesRepo({List<Map<String, dynamic>>? governorates})
    : governorates = governorates ?? kCoverageSample;

  final List<Map<String, dynamic>> governorates;
  final List<String> calls = [];
  Object? failWith;

  @override
  Future<List<Map<String, dynamic>>> list() async {
    calls.add('list');
    if (failWith != null) throw failWith!;
    return governorates.map((g) => Map<String, dynamic>.from(g)).toList();
  }

  @override
  Future<void> setGovernorateOpen(int id, bool open) async {
    calls.add('gov $id $open');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> setAreaOpen(String id, bool open) async {
    calls.add('area $id $open');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> save({String? id, required Map<String, dynamic> body}) async {
    calls.add('save ${id ?? 'new'} $body');
    if (failWith != null) throw failWith!;
  }

  @override
  void clearCache() => calls.add('clear');
}
