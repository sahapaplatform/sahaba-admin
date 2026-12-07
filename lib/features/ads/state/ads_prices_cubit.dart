import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/ads_prices_repo.dart';

/// حالة شاشة أسعار الإعلانات: الـfuture اللى الـLoader بيرسمه، ومين بيتحفظ دلوقتى.
class AdsPricesState extends Equatable {
  const AdsPricesState({this.future, this.savingId});

  final Future<Map<String, dynamic>>? future;

  /// 'all' لسعر «كل التصنيفات»، أو id التصنيف اللى بيتحفظ.
  final String? savingId;

  AdsPricesState copyWith({Future<Map<String, dynamic>>? future, String? savingId, bool clearSaving = false}) =>
      AdsPricesState(
        future: future ?? this.future,
        savingId: clearSaving ? null : (savingId ?? this.savingId),
      );

  @override
  List<Object?> get props => [future, savingId];
}

/// منطق أسعار الإعلانات: القراءة، تعديل سعر تصنيف فى مكانه، وسعر «كل التصنيفات».
/// الويدجت بيرسم AdsPricesState بس.
class AdsPricesCubit extends Cubit<AdsPricesState> {
  final AdsPricesRepo _repo;

  AdsPricesCubit({AdsPricesRepo? repo})
    : _repo = repo ?? const ApiAdsPricesRepo(),
      super(const AdsPricesState()) {
    load();
  }

  AdsPricesRepo get repo => _repo;

  void load() {
    emit(state.copyWith(future: _repo.prices()));
  }

  void reload() {
    _repo.clearCache();
    load();
  }

  /// السعر من الخانة: فاضية = مسح السعر الخاص (يرجع للسعر العام)، وغير كده لازم رقم موجب.
  /// بيرجّع (السعر، رسالة خطأ أو null).
  (num?, String?) _parse(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return (null, null);
    final v = num.tryParse(t);
    if (v == null || v <= 0 || v > 100000) return (null, kAdsPriceInvalid);
    return (v, null);
  }

  /// حفظ سعر تصنيف واحد فى مكانه. بيرجّع (رسالة، فيه خطأ؟).
  Future<(String, bool)> saveCategory(Map<String, dynamic> cat, String raw) async {
    if (state.savingId != null) return ('', false);
    final (price, err) = _parse(raw);
    if (err != null) return (err, true);
    final id = '${cat['category_id'] ?? cat['id']}';
    emit(state.copyWith(savingId: id));
    try {
      await _repo.setCategoryPrice(id, price);
      reload();
      return (price == null ? kAdsPriceCleared : kAdsPriceSaved, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(clearSaving: true));
    }
  }

  /// حفظ سعر «كل التصنيفات» (platform_settings → ads.all_daily_price).
  Future<(String, bool)> saveAll(String raw) async {
    if (state.savingId != null) return ('', false);
    final (price, err) = _parse(raw);
    if (err != null) return (err, true);
    emit(state.copyWith(savingId: 'all'));
    try {
      await _repo.setAllPrice(price);
      reload();
      return (price == null ? kAdsPriceCleared : kAdsPriceSaved, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(clearSaving: true));
    }
  }
}
