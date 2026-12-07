part of 'restaurant_form.dart';

/// قسم "التوصيل والفلوس" في فورم المتجر: كل اللي ليه علاقة بفلوس المتجر في مكان واحد -
/// شريك ولا عادي، مين بيوصّل، نقطة المتجر على الخريطة (لصق رابط جوجل ماب أو تحريك الدبوس)،
/// سعر التوصيل (مبلغ ثابت + سعر الكيلو) وأقصى مسافة توصيل، وقت التوصيل، وأقل مبلغ للطلب.
/// المسافة بتتحسب بالخط المستقيم بين نقطة المتجر ونقطة العميل في قاعدة البيانات، والعميل بيشوف سعر واحد نهائي.
extension on _RestaurantFormState {
  LatLng get _pinOrDefault =>
      _pin ?? const LatLng(31.2001, 29.9187); // وسط الإسكندرية

  Future<void> _resolveLink() async {
    final text = _mapLink.text.trim();
    if (text.isEmpty) return;
    _setState(() => _linkBusy = true);
    try {
      final j = await Api.i.post('geo/resolve', {'url': text}) as Map;
      final p = LatLng(
        (j['lat'] as num).toDouble(),
        (j['lng'] as num).toDouble(),
      );
      _setState(() => _pin = p);
      _mapKey.currentState?.moveTo(p);
      if (mounted) toast(context, kLocationResolved);
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) _setState(() => _linkBusy = false);
    }
  }

  String _feePreview() {
    final base = num.tryParse(_feeBase.text.trim()) ?? 0;
    final per = num.tryParse(_feePerKm.text.trim()) ?? 0;
    String f(num km) =>
        '${(base + per * km).round()} ج.م لو العميل على ${km == 1 ? kKilometer : '$km كيلو'}';
    return 'مثال: ${f(1)}، ${f(3)}، ${f(5)}';
  }

  Widget _deliverySection({bool collapsed = false}) => _Section(
    kDeliveryAndMoney,
    Icons.payments_outlined,
    [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: fieldLabel(kPartnerStore, kSahabaCollectsTip),
        value: _isPartner,
        onChanged: _busy
            ? null
            : (v) => _setState(() {
                _isPartner = v;
                if (v) _deliveryBy = 'sahaba';
              }),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: fieldLabel(kHideAccountsCardTip, kHideAccountsCardLongTip),
        value: _hideAccounts,
        onChanged: _busy ? null : (v) => _setState(() => _hideAccounts = v),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: fieldLabel(
          kHideSubscriptionCardTip,
          kHideSubscriptionCardLongTip,
        ),
        value: _hideSubscription,
        onChanged: _busy ? null : (v) => _setState(() => _hideSubscription = v),
      ),
      _sub(kWhoDelivers),
      DropdownButtonFormField<String>(
        initialValue: _isPartner ? 'sahaba' : _deliveryBy,
        decoration: const InputDecoration(labelText: kDeliveryBy),
        items: const [
          DropdownMenuItem(value: 'restaurant', child: Text(kStore)),
          DropdownMenuItem(value: 'sahaba', child: Text(kAppName)),
        ],
        onChanged: (_busy || _isPartner)
            ? null
            : (v) => _setState(() => _deliveryBy = v ?? 'restaurant'),
      ),
      _h(
        _isPartner
            ? kPartnerTip
            : _deliveryBy == 'sahaba'
            ? kDeliveryByCourierTip
            : kDeliveryByStoreTip,
      ),
      const Divider(),
      const SizedBox(height: 10),
      _sub(kStoreMapPin),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _f(
              kMapsLinkLabel,
              _mapLink,
              kMapPinTip,
              ltr: true,
              hint: 'https://maps.app.goo.gl/...',
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: FilledButton(
              onPressed: _busy || _linkBusy ? null : _resolveLink,
              child: Text(_linkBusy ? '...' : kLocate),
            ),
          ),
        ],
      ),
      MapPinPicker(
        key: _mapKey,
        point: _pinOrDefault,
        onChanged: (p) => _setState(() => _pin = p),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 14),
        child: Text(
          _pin == null
              ? kStoreNoLocationYet
              : 'الموقع: ${_pin!.latitude.toStringAsFixed(5)}, ${_pin!.longitude.toStringAsFixed(5)}',
          style: TextStyle(
            fontSize: 12.5,
            height: 1.5,
            fontWeight: FontWeight.w600,
            color: _pin == null ? kAmberInk : Colors.black54,
          ),
        ),
      ),
      _sub(kDeliveryPriceAndRange),
      const Padding(
        padding: EdgeInsets.only(bottom: 10),
        child: Text(
          kDeliveryPriceByGovernorate,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.5,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
      ),
      _f(
        kStoreMaxKmLabel,
        _maxKm,
        kStoreMaxKmTip,
        kb: const TextInputType.numberWithOptions(decimal: true),
        ltr: true,
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          '${_feePreview()}. العميل بيشوف سعر واحد نهائي عند الطلب.',
          style: const TextStyle(
            fontSize: 12.5,
            height: 1.5,
            color: Colors.black54,
          ),
        ),
      ),
      _sub(kDeliveryTimeAndMin),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _f(
              kFromMinutes,
              _dtMin,
              kStoreDeliveryMinTip,
              kb: TextInputType.number,
              ltr: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _f(
              kToMinutes,
              _dtMax,
              kStoreDeliveryMaxTip,
              kb: TextInputType.number,
              ltr: true,
            ),
          ),
        ],
      ),
      _h(kDeliveryTimeOptionalTip),
      _f(
        kStoreMinOrderLabel,
        _minOrder,
        kStoreMinOrderTip,
        kb: const TextInputType.numberWithOptions(decimal: true),
        ltr: true,
        hint: kExample50,
      ),
      const Divider(),
      _sub(kFeesSectionOptional),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _f(
              kGatewayFeePercent,
              _gwFeePct,
              kGatewayFeeTipShort,
              kb: const TextInputType.numberWithOptions(decimal: true),
              ltr: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _f(
              kFixedAmountPlus,
              _gwFeeFixed,
              kGatewayFixedTip,
              kb: const TextInputType.numberWithOptions(decimal: true),
              ltr: true,
            ),
          ),
        ],
      ),
      _f(
        kTaxPercent,
        _taxPct,
        kTaxTip,
        kb: const TextInputType.numberWithOptions(decimal: true),
        ltr: true,
      ),
      _h(kGatewayFeeEmptyTip),
    ],
    step: 2,
    collapsed: collapsed,
    hint: kDeliveryMoneySectionTip,
  );
}
