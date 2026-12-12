part of 'restaurant_form.dart';

/// قسم "التوصيل والفلوس" في فورم المتجر: كل اللي ليه علاقة بفلوس المتجر في مكان واحد -
/// شريك ولا عادي، مين بيوصّل، نقطة المتجر على الخريطة (لصق رابط جوجل ماب أو تحريك الدبوس)،
/// سعر التوصيل (مبلغ ثابت + سعر الكيلو) وأقصى مسافة توصيل، وقت التوصيل، وأقل مبلغ للطلب.
/// المسافة بتتحسب بالخط المستقيم بين نقطة المتجر ونقطة العميل في قاعدة البيانات، والعميل بيشوف سعر واحد نهائي.
extension on _FormBodyState {
  LatLng get _pinOrDefault => const LatLng(31.2001, 29.9187); // وسط الإسكندرية

  Future<void> _resolveLink() async {
    final c = context.read<RestaurantFormCubit>();
    final res = await c.resolveLink(_mapLink.text);
    if (!mounted || res == null) return;
    if (res.$1) {
      final p = c.state.pin;
      if (p != null) _mapKey.currentState?.moveTo(p);
      toast(context, res.$2);
    } else {
      toast(context, res.$2, error: true);
    }
  }

  String _feePreview() {
    final base = num.tryParse(_feeBase.text.trim()) ?? 0;
    final per = num.tryParse(_feePerKm.text.trim()) ?? 0;
    String f(num km) => '${(base + per * km).round()} ج.م لو العميل على ${km == 1 ? kKilometer : '$km كيلو'}';
    return 'مثال: ${f(1)}، ${f(3)}، ${f(5)}';
  }

  Widget _deliverySection(RestaurantFormState s, {bool collapsed = false}) {
    final c = context.read<RestaurantFormCubit>();
    final pin = s.pin;
    return _Section(kDeliveryAndMoney, Icons.payments_outlined, [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: fieldLabel(kPartnerStore, kSahabaCollectsTip),
        value: s.isPartner,
        onChanged: s.busy ? null : c.setPartner,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: fieldLabel(kHideAccountsCardTip, kHideAccountsCardLongTip),
        value: s.hideAccounts,
        onChanged: s.busy ? null : c.setHideAccounts,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: fieldLabel(kHideSubscriptionCardTip, kHideSubscriptionCardLongTip),
        value: s.hideSubscription,
        onChanged: s.busy ? null : c.setHideSubscription,
      ),
      _sub(kWhoDelivers),
      DropdownButtonFormField<String>(
        initialValue: s.isPartner ? 'sahaba' : s.deliveryBy,
        decoration: const InputDecoration(labelText: kDeliveryBy),
        items: const [
          DropdownMenuItem(value: 'restaurant', child: Text(kStore)),
          DropdownMenuItem(value: 'sahaba', child: Text(kAppName)),
        ],
        onChanged: (s.busy || s.isPartner) ? null : c.setDeliveryBy,
      ),
      // السويتش ده «المتجر بيقبل توصيل؟ false = استلام فقط» وده مستقل عن
      // «مين بيوصّل» (قرار أحمد 2026-12-07، والعمود في الداتابيز معلَّم كده:
      // `accepts_delivery` مستقل عن `delivery_by`). كان بيتخفي لما التوصيل
      // يكون بسحابة/شراكة، فكان بيبان كأن المتجر ملوش إعداد توصيل أصلًا.
      SwitchListTile(
        value: s.acceptsDelivery,
        onChanged: s.busy ? null : c.setAcceptsDelivery,
        contentPadding: EdgeInsets.zero,
        title: Text(kStoreAcceptsDelivery),
        subtitle: Text(kStoreAcceptsDeliveryTip),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(kShowDeliveryToMerchant),
        subtitle: Text(kShowDeliveryToMerchantTip),
        value: s.showDeliveryToMerchant,
        onChanged: s.busy ? null : c.setShowDeliveryToMerchant,
      ),
      Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Text(kShowDeliveryToMerchantAdminNote,
              style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft))),
      _h(s.isPartner
          ? kPartnerTip
          : s.deliveryBy == 'sahaba'
              ? kDeliveryByCourierTip
              : kDeliveryByStoreTip),
      const Divider(),
      const SizedBox(height: AppSpacing.md),
      _sub(kStoreMapPin),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            child: _f(kMapsLinkLabel, _mapLink, kMapPinTip, ltr: true, hint: 'https://maps.app.goo.gl/...')),
        const SizedBox(width: AppSpacing.sm),
        Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: FilledButton(onPressed: (s.busy || s.linkBusy) ? null : _resolveLink, child: Text(s.linkBusy ? '...' : kLocate))),
      ]),
      MapPinPicker(key: _mapKey, point: pin ?? _pinOrDefault, onChanged: c.setPin),
      Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.lg),
          child: Text(
              pin == null ? kStoreNoLocationYet : 'الموقع: ${pin.latitude.toStringAsFixed(5)}, ${pin.longitude.toStringAsFixed(5)}',
              style: TextStyle(
                  fontSize: AppText.sizeXs,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: pin == null ? kAmberInk : kInkSoft))),
      // الحقول التلاتة دي بتظهر للتاجر في تطبيقه لما show_delivery_to_merchant
      // مفتوح، والـAPI بيرد 403 ADMIN_ONLY_FIELD لما يكون مقفول. السويتش ده
      // بيتحكم في تطبيق التاجر بس — الأدمن هو اللي بيضبط الأرقام دي، فبتظهر
      // هنا في كل الحالات. (كانت متخبية ورا السويتش، فمتجر زي #11 كان الأدمن
      // نفسه مش شايف الحقول اللي بيضبطها.)
      ...[
        _sub(kDeliveryPriceAndRange),
        const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(kDeliveryPriceByGovernorate,
                style: TextStyle(fontSize: AppText.sizeXs, height: 1.5, fontWeight: FontWeight.w600, color: kInkSoft))),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: _f(kStoreFixedFeeLabel, _feeBase, kStoreFixedFeeTip,
                  kb: const TextInputType.numberWithOptions(decimal: true), ltr: true)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
              child: _f(kStorePerKmLabel, _feePerKm, kStorePerKmTip,
                  kb: const TextInputType.numberWithOptions(decimal: true), ltr: true)),
        ]),
        _f(kStoreMaxKmLabel, _maxKm, kStoreMaxKmTip, kb: const TextInputType.numberWithOptions(decimal: true), ltr: true),
        Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text('${_feePreview()}. العميل بيشوف سعر واحد نهائي عند الطلب.',
                style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft))),
      ],
      _sub(kDeliveryTimeAndMin),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: _f(kFromMinutes, _dtMin, kStoreDeliveryMinTip, kb: TextInputType.number, ltr: true)),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _f(kToMinutes, _dtMax, kStoreDeliveryMaxTip, kb: TextInputType.number, ltr: true)),
      ]),
      _h(kDeliveryTimeOptionalTip),
      _f(kStoreMinOrderLabel, _minOrder, kStoreMinOrderTip,
          kb: const TextInputType.numberWithOptions(decimal: true), ltr: true, hint: kExample50),
      const Divider(),
      _sub(kFeesSectionOptional),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            child: _f(kGatewayFeePercent, _gwFeePct, kGatewayFeeTipShort,
                kb: const TextInputType.numberWithOptions(decimal: true), ltr: true)),
        const SizedBox(width: AppSpacing.md),
        Expanded(
            child: _f(kFixedAmountPlus, _gwFeeFixed, kGatewayFixedTip,
                kb: const TextInputType.numberWithOptions(decimal: true), ltr: true)),
      ]),
      _f(kTaxPercent, _taxPct, kTaxTip, kb: const TextInputType.numberWithOptions(decimal: true), ltr: true),
      _h(kGatewayFeeEmptyTip),
    ],
        step: 2,
        hint: kDeliveryMoneySectionTip,
        open: s.isOpen(kDeliveryAndMoney, collapsed: collapsed),
        onToggle: () => c.toggleSection(kDeliveryAndMoney, collapsed: collapsed));
  }
}
