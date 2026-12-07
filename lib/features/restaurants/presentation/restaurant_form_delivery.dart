import '../../../core/theme/app_colors.dart';

part of 'restaurant_form.dart';

/// قسم "التوصيل والفلوس" في فورم المتجر: كل اللي ليه علاقة بفلوس المتجر في مكان واحد -
/// شريك ولا عادي، مين بيوصّل، نقطة المتجر على الخريطة (لصق رابط جوجل ماب أو تحريك الدبوس)،
/// سعر التوصيل (مبلغ ثابت + سعر الكيلو) وأقصى مسافة توصيل، وقت التوصيل، وأقل مبلغ للطلب.
/// المسافة بتتحسب بالخط المستقيم بين نقطة المتجر ونقطة العميل في قاعدة البيانات، والعميل بيشوف سعر واحد نهائي.
extension on _RestaurantFormState {
  LatLng get _pinOrDefault => _pin ?? const LatLng(31.2001, 29.9187); // وسط الإسكندرية

  Future<void> _resolveLink() async {
    final text = _mapLink.text.trim();
    if (text.isEmpty) return;
    _setState(() => _linkBusy = true);
    try {
      final j = await Api.i.post('geo/resolve', {'url': text}) as Map;
      final p = LatLng((j['lat'] as num).toDouble(), (j['lng'] as num).toDouble());
      _setState(() => _pin = p);
      _mapKey.currentState?.moveTo(p);
      if (mounted) toast(context, 'تم تحديد الموقع من الرابط');
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) _setState(() => _linkBusy = false);
    }
  }

  String _feePreview() {
    final base = num.tryParse(_feeBase.text.trim()) ?? 0;
    final per = num.tryParse(_feePerKm.text.trim()) ?? 0;
    String f(num km) => '${(base + per * km).round()} ج.م لو العميل على ${km == 1 ? 'كيلو' : '$km كيلو'}';
    return 'مثال: ${f(1)}، ${f(3)}، ${f(5)}';
  }

  Widget _deliverySection({bool collapsed = false}) => _Section('التوصيل والفلوس', Icons.payments_outlined, [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: fieldLabel('متجر شريك',
              'سحابة بتقبض كل حاجة من العميل (الأكل + التوصيل) ومبتدفعش للمتجر حاجة وقت الطلب. فلوس الأكل بتتجمع للمتجر عندنا وآخر الشهر كشف الحساب بيطلع المستحق للمتجر: مبيعات الأكل ناقص العمولة.'),
          value: _isPartner,
          onChanged: _busy ? null : (v) => _setState(() { _isPartner = v; if (v) _deliveryBy = 'sahaba'; }),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: fieldLabel('إخفاء كارت الحسابات عن المتجر',
              'لو شغّال: كارت الحسابات مش بيظهر في إعدادات تطبيق الاستقبال لهذا المتجر. الحسابات نفسها بتفضل شغالة عندنا.'),
          value: _hideAccounts,
          onChanged: _busy ? null : (v) => _setState(() => _hideAccounts = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: fieldLabel('إخفاء كارت الاشتراك عن المتجر',
              'مستقل عن كارت الحسابات: لو شغّال، بيانات الاشتراك بس هي اللي بتختفي من تطبيق الاستقبال. المستحقات والكشف بيفضلوا زي ما هم.'),
          value: _hideSubscription,
          onChanged: _busy ? null : (v) => _setState(() => _hideSubscription = v),
        ),
        _sub('مين بيوصّل'),
        DropdownButtonFormField<String>(
          initialValue: _isPartner ? 'sahaba' : _deliveryBy,
          decoration: const InputDecoration(labelText: 'التوصيل بواسطة'),
          items: const [
            DropdownMenuItem(value: 'restaurant', child: Text('المتجر')),
            DropdownMenuItem(value: 'sahaba', child: Text('سحابة')),
          ],
          onChanged: (_busy || _isPartner) ? null : (v) => _setState(() => _deliveryBy = v ?? 'restaurant'),
        ),
        _h(_isPartner
            ? 'الشريك دايماً بتوصيل سحابة: المندوب مبيدفعش للمتجر حاجة عند الاستلام. الكلمة في صفحة المتجر "التوصيل بواسطة سحابة".'
            : _deliveryBy == 'sahaba'
                ? 'مندوب سحابة بيوصّل الطلب: بيدفع للمتجر ثمن الأكل عند الاستلام (لو الطلب كاش بس، الأونلاين مبيدفعش) وبيقبض من العميل ثمن الأكل + التوصيل. رسوم التوصيل بتاعت سحابة، والعمولة بتتسجل على المتجر عادي. الكلمة في صفحة المتجر هتبقى "التوصيل بواسطة سحابة".'
                : 'المتجر بيوصّل بنفسه وبيقبض من العميل (النظام الحالي). الكلمة في صفحة المتجر "التوصيل بواسطة المكان".'),
        const Divider(),
        const SizedBox(height: 10),
        _sub('نقطة المتجر على الخريطة'),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: _f('رابط الموقع من جوجل ماب', _mapLink, 'الصق رابط الموقع (أو الإحداثيات) واضغط "حدد". أو حرّك الخريطة تحت الدبوس.',
                  ltr: true, hint: 'https://maps.app.goo.gl/...')),
          const SizedBox(width: 8),
          Padding(
              padding: const EdgeInsets.only(top: 6),
              child: FilledButton(onPressed: _busy || _linkBusy ? null : _resolveLink, child: Text(_linkBusy ? '...' : 'حدد'))),
        ]),
        MapPinPicker(key: _mapKey, point: _pinOrDefault, onChanged: (p) => _setState(() => _pin = p)),
        Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 14),
            child: Text(
                _pin == null
                    ? 'لسه ما حددتش موقع المتجر. من غير موقع المتجر مش هيظهر للعملاء.'
                    : 'الموقع: ${_pin!.latitude.toStringAsFixed(5)}, ${_pin!.longitude.toStringAsFixed(5)}',
                style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: _pin == null ? kAmberInk : Colors.black54))),
        _sub('سعر ومدى التوصيل'),
        const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
                'سعر التوصيل بيتحدد تلقائي من محافظة المتجر (25 أو 35 أو 45 ج.م) وهو نفسه أجر المندوب للتوصيل.',
                style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: Colors.black54))),
        _f('أقصى مسافة توصيل (كم)', _maxKm,
            'أبعد من كده المتجر مش بيظهر للعميل ومش بيقدر يطلب منه توصيل. المسافة بالخط المستقيم.',
            kb: const TextInputType.numberWithOptions(decimal: true), ltr: true),
        Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('${_feePreview()}. العميل بيشوف سعر واحد نهائي عند الطلب.',
                style: const TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54))),
        _sub('وقت التوصيل والحد الأدنى'),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: _f('من (دقيقة)', _dtMin, 'أقل وقت متوقع للتوصيل.', kb: TextInputType.number, ltr: true)),
          const SizedBox(width: 12),
          Expanded(
              child: _f('إلى (دقيقة)', _dtMax, 'أكبر وقت متوقع. لازم يكون أكبر من "من".',
                  kb: TextInputType.number, ltr: true)),
        ]),
        _h('سيب الاتنين فاضيين لو مش عايز وقت توصيل يظهر للعميل.'),
        _f('أقل مبلغ للطلب (ج.م) - اختياري', _minOrder,
            'أقل قيمة أصناف يقدر العميل يطلبها من المتجر ده، من غير رسوم الخدمة والتوصيل. بتظهر على الكارت وفي صفحته (زي "أقل طلب 50 ج.م")، والطلب الأقل من كده بيترفض. سيبها فاضية لو مفيش حد أدنى.',
            kb: const TextInputType.numberWithOptions(decimal: true), ltr: true, hint: 'مثال: 50'),
        const Divider(),
        _sub('رسوم الدفع الإلكتروني والضريبة - اختياري'),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: _f('رسوم البوابة %', _gwFeePct, 'نسبة على الطلبات الإلكترونية (فيزا/محفظة).',
                  kb: const TextInputType.numberWithOptions(decimal: true), ltr: true)),
          const SizedBox(width: 12),
          Expanded(
              child: _f('+ مبلغ ثابت (ج.م)', _gwFeeFixed, 'بيتضاف للنسبة على كل طلب إلكتروني.',
                  kb: const TextInputType.numberWithOptions(decimal: true), ltr: true)),
        ]),
        _f('الضريبة %', _taxPct, 'نسبة يدفعها العميل وبتروح للمتجر. 0 = مفيش ضريبة.',
            kb: const TextInputType.numberWithOptions(decimal: true), ltr: true),
        _h('سيبها فاضية = مفيش رسوم بوابة ولا ضريبة على المتجر ده.'),
      ],
          step: 2,
          collapsed: collapsed,
          hint: 'كل اللي ليه علاقة بفلوس المتجر في مكان واحد: شريك ولا عادي، مين بيوصّل، نقطة المتجر على الخريطة، سعر التوصيل وأقصى مسافة، وقت التوصيل، وأقل مبلغ للطلب. العمولة وكشف الحساب من زرار "كشف الحساب" في تفاصيل المتجر.');
}
