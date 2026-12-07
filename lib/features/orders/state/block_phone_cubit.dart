import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/core.dart';
import '../domain/block_phone_repo.dart';

const Object _unset = Object();

/// حالة زرار حجب/فك حجب رقم العميل.
class BlockPhoneState extends Equatable {
  final String? blockId;
  final bool loaded;
  final bool busy;
  final bool confirm;

  const BlockPhoneState({this.blockId, this.loaded = false, this.busy = false, this.confirm = false});

  bool get blocked => blockId != null;

  BlockPhoneState copyWith({Object? blockId = _unset, bool? loaded, bool? busy, bool? confirm}) => BlockPhoneState(
        blockId: identical(blockId, _unset) ? this.blockId : blockId as String?,
        loaded: loaded ?? this.loaded,
        busy: busy ?? this.busy,
        confirm: confirm ?? this.confirm,
      );

  @override
  List<Object?> get props => [blockId, loaded, busy, confirm];
}

/// منطق الحجب: بيقرا حالة الرقم، وبيحجب/بيفك الحجب بتأكيد جوه نفس السطح.
class BlockPhoneCubit extends Cubit<BlockPhoneState> {
  final String restaurantId;
  final String phone;
  final BlockPhoneRepo _repo;

  BlockPhoneCubit(this.restaurantId, this.phone, {BlockPhoneRepo? repo})
      : _repo = repo ?? const ApiBlockPhoneRepo(),
        super(const BlockPhoneState());

  Future<void> init() async {
    try {
      final rows = await _repo.blocked(restaurantId);
      String? id;
      for (final r in rows) {
        if (r['phone'] == phone) id = r['id'] as String?;
      }
      emit(state.copyWith(blockId: id, loaded: true));
    } catch (_) {
      emit(state.copyWith(loaded: true));
    }
  }

  void cancelConfirm() => emit(state.copyWith(confirm: false));

  /// (رسالة، هل هى خطأ؟) — أو null لو محتاج تأكيد الأول.
  Future<(String, bool)?> toggle() async {
    final blocked = state.blocked;
    // واحد في المرة: التأكيد بيتفتح جوه نفس السطح، مش dialog فوق اللي مفتوح.
    if (!blocked && !state.confirm) {
      emit(state.copyWith(confirm: true));
      return null;
    }
    emit(state.copyWith(busy: true, confirm: false));
    try {
      if (blocked) {
        await _repo.unblock(state.blockId!);
      } else {
        await _repo.block(restaurantId, phone);
      }
      await init();
      return (blocked ? phoneUnblockedDone : phoneBlockedDone, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      emit(state.copyWith(busy: false));
    }
  }
}
