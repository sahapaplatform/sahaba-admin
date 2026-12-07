part of 'restaurant_form.dart';

extension on _RestaurantFormState {
  String _fmt(DateTime? t) {
    if (t == null) return '';
    String p(int n) => n.toString().padLeft(2, '0');
    return '${t.year}/${p(t.month)}/${p(t.day)}  ${p(t.hour)}:${p(t.minute)}';
  }

  Future<DateTime?> _pickDT(DateTime? cur) async {
    final base = cur ?? DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (day == null || !mounted) return null;
    final tm = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (tm == null) return null;
    return DateTime(day.year, day.month, day.day, tm.hour, tm.minute);
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      toast(context, kStoreNameEmpty, error: true);
      return;
    }
    if (_gov.text.trim().isEmpty) {
      toast(context, kGovernorateEmpty, error: true);
      return;
    }
    if (_types.isNotEmpty && _storeTypeId == null) {
      toast(context, kPickStoreType, error: true);
      return;
    }
    final tMin = int.tryParse(_dtMin.text.trim());
    final tMax = int.tryParse(_dtMax.text.trim());
    if ((_dtMin.text.trim().isNotEmpty && tMin == null) ||
        (_dtMax.text.trim().isNotEmpty && tMax == null) ||
        (tMin == null) != (tMax == null)) {
      toast(context, kDeliveryTimeInvalid, error: true);
      return;
    }
    if (tMin != null && tMax != null && tMax < tMin) {
      toast(context, kDeliveryTimeMaxInvalid, error: true);
      return;
    }
    final base = num.tryParse(_feeBase.text.trim());
    final per = num.tryParse(
      _feePerKm.text.trim().isEmpty ? '0' : _feePerKm.text.trim(),
    );
    final maxKm = num.tryParse(_maxKm.text.trim());
    if (base == null || base < 0 || per == null || per < 0) {
      toast(context, kDeliveryPriceInvalid, error: true);
      return;
    }
    if (maxKm == null || maxKm <= 0 || maxKm > 100) {
      toast(context, kStoreMaxKmInvalid, error: true);
      return;
    }
    final minO = _minOrder.text.trim().isEmpty
        ? null
        : num.tryParse(_minOrder.text.trim());
    if (_minOrder.text.trim().isNotEmpty && (minO == null || minO < 0)) {
      toast(context, kStoreMinOrderInvalid, error: true);
      return;
    }
    for (final p in [
      [_bStart, _bEnd, kBadge],
      [_chipStart, _chipEnd, kAd],
      [_planStart, _planEnd, kPlanBadge],
    ]) {
      if (p[0] != null &&
          p[1] != null &&
          !(p[1] as DateTime).isAfter(p[0] as DateTime)) {
        toast(
          context,
          '${p[2]}: وقت النهاية لازم يكون بعد وقت البداية',
          error: true,
        );
        return;
      }
    }
    final bcErr = BadgeStyleControls.colorError(_bColor.text, kBadgeColor);
    if (bcErr != null) {
      toast(context, bcErr, error: true);
      return;
    }
    final bFgErr = BadgeStyleControls.colorError(_bFg.text, kBadgeTextColor);
    if (bFgErr != null) {
      toast(context, bFgErr, error: true);
      return;
    }
    final chipFgErr = BadgeStyleControls.colorError(
      _chipColor.text,
      kAdTextColor,
    );
    if (chipFgErr != null) {
      toast(context, chipFgErr, error: true);
      return;
    }
    final chipBgErr = BadgeStyleControls.colorError(_chipBg.text, kAdBgColor);
    if (chipBgErr != null) {
      toast(context, chipBgErr, error: true);
      return;
    }
    final chipFg = BadgeStyleControls.finalFg(_chipColor.text);
    final finalChipBg = BadgeStyleControls.finalBg(
      _chipBg.text,
      _chipBgOpacity,
      _RestaurantFormState._defaultChipBgHex,
    );
    final finalColor = BadgeStyleControls.finalBg(
      _bColor.text,
      _bOpacity,
      _RestaurantFormState._defaultBadgeHex,
    );
    final finalBadgeFg = BadgeStyleControls.finalFg(_bFg.text)?.toUpperCase();
    String? nz(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final body = {
      'badge_enabled': _bOn,
      'show_plan_badge': _showPlan,
      'badge_starts_at': _bStart?.toUtc().toIso8601String(),
      'badge_ends_at': _bEnd?.toUtc().toIso8601String(),
      'branch_chip_starts_at': _chipStart?.toUtc().toIso8601String(),
      'branch_chip_ends_at': _chipEnd?.toUtc().toIso8601String(),
      'plan_badge_starts_at': _planStart?.toUtc().toIso8601String(),
      'plan_badge_ends_at': _planEnd?.toUtc().toIso8601String(),
      'badge_text_ar': nz(_bAr),
      'badge_text_en': nz(_bEn),
      'badge_color': finalColor,
      'badge_text_color': finalBadgeFg,
      'badge_font_weight': _bWeight,
      'branch_name': nz(_branch),
      'branch_chip_text_ar': nz(_chipAr),
      'branch_chip_text_en': nz(_chipEn),
      'branch_chip_font_weight': _chipWeight,
      'branch_chip_text_color': chipFg,
      'branch_chip_bg_color': finalChipBg,
      'store_type_id': _storeTypeId,
      'lat': _pin?.latitude,
      'lng': _pin?.longitude,
      'delivery_base_fee': base,
      'delivery_per_km': per,
      'delivery_max_km': maxKm,
      'delivery_by': _isPartner ? 'sahaba' : _deliveryBy,
      'is_partner': _isPartner,
      'accounts_card_hidden': _hideAccounts,
      'subscription_card_hidden': _hideSubscription,
      'gateway_fee_pct': num.tryParse(_gwFeePct.text.trim()),
      'gateway_fee_fixed': num.tryParse(_gwFeeFixed.text.trim()),
      'tax_pct': num.tryParse(_taxPct.text.trim()),
      'delivery_time_min': tMin,
      'delivery_time_max': tMax,
      'min_order': minO,
      'name': _name.text.trim(),
      'phone': nz(_phone),
      'address': nz(_addr),
      'logo_url': nz(_logo),
      'governorate_text': nz(_gov),
      'area_text': nz(_area),
      'governorate_id': null,
      'area_id': null,
      'cover_url': nz(_cover),
    };
    _setState(() => _busy = true);
    try {
      if (widget.r == null) {
        final created = await Api.i.create('restaurants', body);
        final id = created['id'] as String;
        final up = <String, dynamic>{};
        try {
          if (_logoPend.image != null) {
            up['logo_url'] = await Api.i.uploadImage(
              id,
              'logo',
              _logoPend.image!.ext,
              _logoPend.image!.bytes,
            );
          }
          if (_coverPend.image != null) {
            up['cover_url'] = await Api.i.uploadImage(
              id,
              'cover',
              _coverPend.image!.ext,
              _coverPend.image!.bytes,
            );
          }
          if (up.isNotEmpty) await Api.i.update('restaurants', id, up);
        } catch (e) {
          if (mounted) toast(context, kStoreSavedImageFailed, error: true);
        }
        await _syncCats(id);
      } else {
        await Api.i.update('restaurants', widget.r!['id'] as String, body);
        await _syncCats(widget.r!['id'] as String);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        _setState(() => _busy = false);
      }
    }
  }

  Future<void> _syncCats(String rid) async {
    try {
      for (final cid in _catSel.difference(_catOrig)) {
        await Api.i.linkCategory(rid, cid);
      }
      for (final cid in _catOrig.difference(_catSel)) {
        await Api.i.unlinkCategory(rid, cid);
      }
      _catOrig = Set.of(_catSel);
      Api.i.clearCache();
    } catch (e) {
      if (mounted) toast(context, kStoreSavedCategoriesFailed, error: true);
    }
  }

  // one field: label on the border, the explanation right under it
}
