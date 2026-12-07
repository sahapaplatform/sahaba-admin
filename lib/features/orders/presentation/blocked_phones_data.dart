import '../../../core/core.dart';

/// Blocked phone numbers: a blocked number cannot place orders at that restaurant.
/// Data lives in the backend (`blocked-phones`); nothing is hard-coded here.
Future<List<Map<String, dynamic>>> loadBlockedPhones({String? restaurantId}) {
  Api.i.clearCache();
  return Api.i.list('blocked-phones', query: {if (restaurantId != null) 'restaurant_id': restaurantId});
}
