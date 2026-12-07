import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/courier_location_repo.dart';

/// حالة لوحة «مكان المندوب»: البيانات (Future للـLoader).
class CourierLocationState extends Equatable {
  const CourierLocationState({this.data});

  final Future<dynamic>? data;

  @override
  List<Object?> get props => [data];
}

/// منطق اللوحة: تحميل آخر موقع معروف للمندوب للطلب.
class CourierLocationCubit extends Cubit<CourierLocationState> {
  final CourierLocationRepo _repo;
  final String orderId;

  CourierLocationCubit(this.orderId, {CourierLocationRepo? repo})
    : _repo = repo ?? const ApiCourierLocationRepo(),
      super(const CourierLocationState()) {
    load();
  }

  void load() => emit(CourierLocationState(data: _repo.location(orderId)));
}
