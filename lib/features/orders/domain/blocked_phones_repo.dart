import '../presentation/blocked_phones_data.dart';
import '../../../core/network/api.dart';

/// الواجهة اللى حوار «الأرقام المحجوبة» بيتكلم بيها مع البيانات.
abstract class BlockedPhonesRepo {
  Future<List<Map<String, dynamic>>> list({String? restaurantId});
  Future<void> unblock(String blockId);
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiBlockedPhonesRepo implements BlockedPhonesRepo {
  const ApiBlockedPhonesRepo();

  @override
  Future<List<Map<String, dynamic>>> list({String? restaurantId}) =>
      loadBlockedPhones(restaurantId: restaurantId);

  @override
  Future<void> unblock(String blockId) async {
    await Api.i.remove('blocked-phones', blockId);
  }
}
