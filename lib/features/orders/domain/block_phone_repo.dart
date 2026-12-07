import '../../../core/network/api.dart';
import '../presentation/blocked_phones_data.dart';

/// الواجهة اللى زرار حجب الرقم بيتكلم بيها مع البيانات.
abstract class BlockPhoneRepo {
  Future<List<Map<String, dynamic>>> blocked(String restaurantId);
  Future<void> block(String restaurantId, String phone);
  Future<void> unblock(String blockId);
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiBlockPhoneRepo implements BlockPhoneRepo {
  const ApiBlockPhoneRepo();

  @override
  Future<List<Map<String, dynamic>>> blocked(String restaurantId) =>
      loadBlockedPhones(restaurantId: restaurantId);

  @override
  Future<void> block(String restaurantId, String phone) async {
    await Api.i.create('blocked-phones', {'restaurant_id': restaurantId, 'phone': phone});
  }

  @override
  Future<void> unblock(String blockId) async {
    await Api.i.remove('blocked-phones', blockId);
  }
}
