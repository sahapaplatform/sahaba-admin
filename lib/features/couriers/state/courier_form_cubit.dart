import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';

/// النصوص اللى حوار المندوب بيقراها من الـcontrollers وقت التحقق والحفظ.
class CourierFormInputs {
  const CourierFormInputs({
    required this.name,
    required this.phone,
    required this.email,
    required this.notes,
  });

  final String name;
  final String phone;
  final String email;
  final String notes;
}

class CourierFormState extends Equatable {
  const CourierFormState({this.busy = false});

  final bool busy;

  @override
  List<Object?> get props => [busy];
}

/// تحقق وحفظ بيانات المندوب (اسم، تليفون، إيميل، ملاحظات).
class CourierFormCubit extends Cubit<CourierFormState> {
  CourierFormCubit() : super(const CourierFormState());

  /// التليفون لازم ٨ أرقام على الأقل بعد شيل المسافات والرموز.
  String? validate(CourierFormInputs i) {
    if (i.name.trim().isEmpty ||
        i.phone.replaceAll(RegExp(r'[^0-9]'), '').length < 8) {
      return kCourierNamePhoneInvalid;
    }
    return null;
  }

  Map<String, dynamic> body(CourierFormInputs i) => {
    'name': i.name.trim(),
    'phone': i.phone.trim(),
    'notes': i.notes.trim(),
    'email': i.email.trim(),
  };
}
