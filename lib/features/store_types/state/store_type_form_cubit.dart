import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../../../core/utils/compress.dart';
import '../domain/store_types_repo.dart';

/// النصوص اللى الحوار بيقراها من الـcontrollers وقت التحقق والحفظ.
class StoreTypeFormInputs {
  const StoreTypeFormInputs({
    required this.nameAr,
    required this.nameEn,
    required this.color,
    required this.sort,
  });

  final String nameAr;
  final String nameEn;
  final String color;
  final String sort;
}

/// حالة حوار التصنيف: الصورة المرفوعة، التفعيل، والانتظار.
class StoreTypeFormState extends Equatable {
  const StoreTypeFormState({
    this.imageUrl = '',
    this.active = true,
    this.uploading = false,
    this.busy = false,
  });

  final String imageUrl;
  final bool active;
  final bool uploading;
  final bool busy;

  bool get hasImage => imageUrl.startsWith('http');

  StoreTypeFormState copyWith({
    String? imageUrl,
    bool? active,
    bool? uploading,
    bool? busy,
  }) => StoreTypeFormState(
    imageUrl: imageUrl ?? this.imageUrl,
    active: active ?? this.active,
    uploading: uploading ?? this.uploading,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [imageUrl, active, uploading, busy];
}

/// منطق فورم التصنيف الرئيسي: الصورة، التحقق، وبناء الجسم والحفظ.
class StoreTypeFormCubit extends Cubit<StoreTypeFormState> {
  /// null = تصنيف جديد.
  final String? typeId;
  final StoreTypesRepo _repo;

  StoreTypeFormCubit({
    this.typeId,
    Map<String, dynamic>? type,
    StoreTypesRepo? repo,
  }) : _repo = repo ?? const ApiStoreTypesRepo(),
       super(
         StoreTypeFormState(
           imageUrl: '${type?['image_url'] ?? ''}',
           active: type?['is_active'] != false,
         ),
       );

  void setActive(bool v) => emit(state.copyWith(active: v));

  void clearImage() => emit(state.copyWith(imageUrl: ''));

  /// بيجهّز الصورة ويرفعها؛ بيرجّع رسالة للمستخدم.
  Future<(String, bool)?> upload(Uint8List bytes) async {
    if (state.uploading) return null;
    if (bytes.length > 20 * 1024 * 1024) return (kImageTooLarge, true);
    final prepared = await prepareImage(bytes, maxDim: 512);
    if (prepared == null) return (kNotAnImage, true);
    emit(state.copyWith(uploading: true));
    try {
      final url = await _repo.uploadImage(prepared.bytes, prepared.ext);
      emit(state.copyWith(imageUrl: url));
      return ('اترفعت: ${prepared.summary}', false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(uploading: false));
    }
  }

  String? validate(StoreTypeFormInputs i) {
    if (i.nameAr.trim().isEmpty) return kStoreTypeNameEmpty;
    final cErr = BadgeStyleControls.colorError(i.color, kColor);
    if (cErr != null) return cErr;
    if (int.tryParse(i.sort.trim()) == null) return kSortMustBeNumber;
    return null;
  }

  Map<String, dynamic> body(StoreTypeFormInputs i) => {
    'name_ar': i.nameAr.trim(),
    'name_en': i.nameEn.trim().isEmpty ? null : i.nameEn.trim(),
    'image_url': state.hasImage ? state.imageUrl : null,
    'color': i.color.trim().isEmpty ? null : i.color.trim().toUpperCase(),
    'sort_order': int.tryParse(i.sort.trim()) ?? 0,
    'is_active': state.active,
  };

  Future<(String, bool)?> save(StoreTypeFormInputs i) async {
    if (state.busy) return null;
    final err = validate(i);
    if (err != null) return (err, true);
    emit(state.copyWith(busy: true));
    try {
      await _repo.save(id: typeId, body: body(i));
      _repo.clearCache();
      return (kSaved, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }
}
