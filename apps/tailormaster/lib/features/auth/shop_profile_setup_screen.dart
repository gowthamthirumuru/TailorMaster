import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/shop_profile_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/widgets.dart';

/// Post-auth Boutique & Tailor Profile Setup screen.
///
/// Shown ONCE to newly signed-in tailors (completely skipped for Guest login),
/// and reused as `/settings/shop-profile` whenever a tailor edits their details.
class ShopProfileSetupScreen extends ConsumerStatefulWidget {
  const ShopProfileSetupScreen({super.key, this.isInitialSetup = true});

  final bool isInitialSetup;

  @override
  ConsumerState<ShopProfileSetupScreen> createState() =>
      _ShopProfileSetupScreenState();
}

class _ShopProfileSetupScreenState
    extends ConsumerState<ShopProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _shopNameCtrl;
  late final TextEditingController _ownerNameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _whatsappCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _pincodeCtrl;
  late final TextEditingController _gstCtrl;
  late final TextEditingController _taglineCtrl;

  bool _sameWhatsapp = true;
  String _currency = '₹';
  bool _saving = false;

  static const _currencies = ['₹', '\$', '£', '€', 'AED'];

  @override
  void initState() {
    super.initState();
    final p = ref.read(shopProfileProvider);
    _shopNameCtrl = TextEditingController(text: p.shopName);
    _ownerNameCtrl = TextEditingController(text: p.ownerName);
    _phoneCtrl = TextEditingController(text: p.phone);
    _whatsappCtrl = TextEditingController(
      text: p.whatsapp.isEmpty ? p.phone : p.whatsapp,
    );
    _addressCtrl = TextEditingController(text: p.addressLine);
    _cityCtrl = TextEditingController(text: p.city);
    _stateCtrl = TextEditingController(text: p.stateName);
    _pincodeCtrl = TextEditingController(text: p.pincode);
    _gstCtrl = TextEditingController(text: p.gstNumber);
    _taglineCtrl = TextEditingController(text: p.receiptTagline);
    _sameWhatsapp = p.whatsapp.isEmpty || p.whatsapp == p.phone;
    _currency = _currencies.contains(p.currencySymbol) ? p.currencySymbol : '₹';
  }

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _ownerNameCtrl.dispose();
    _phoneCtrl.dispose();
    _whatsappCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _gstCtrl.dispose();
    _taglineCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final phone = _phoneCtrl.text.trim();
      final profile = TailorShopProfile(
        shopName: _shopNameCtrl.text.trim(),
        ownerName: _ownerNameCtrl.text.trim(),
        phone: phone,
        whatsapp: _sameWhatsapp ? phone : _whatsappCtrl.text.trim(),
        addressLine: _addressCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        stateName: _stateCtrl.text.trim(),
        pincode: _pincodeCtrl.text.trim(),
        gstNumber: _gstCtrl.text.trim(),
        receiptTagline: _taglineCtrl.text.trim(),
        currencySymbol: _currency,
        isCompleted: true,
      );
      await ref.read(shopProfileProvider.notifier).saveProfile(profile);
      if (!mounted) return;
      if (widget.isInitialSetup) {
        context.go('/');
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Shop profile saved.')));
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isInitialSetup ? 'Set Up Your Shop Profile' : 'Shop Profile',
        ),
        automaticallyImplyLeading: !widget.isInitialSetup,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(TmSpace.md),
                children: [
                  if (widget.isInitialSetup) ...[
                    Text(
                      'Tell us about your boutique',
                      style: context.tmText.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'These details brand your Customer Order Cards, receipts, and printed PDFs automatically.',
                      style: context.tmText.bodyMedium?.copyWith(
                        color: c.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: TmSpace.md),
                  ],

                  Text(
                    'Business & Contact',
                    style: context.tmText.titleMedium,
                  ),
                  const SizedBox(height: TmSpace.xs),
                  TextFormField(
                    controller: _shopNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Shop / Boutique Name *',
                      hintText: 'e.g. Lakshmi Designer Boutique',
                      prefixIcon: Icon(Icons.storefront_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? 'Enter your shop or boutique name'
                        : null,
                  ),
                  const SizedBox(height: TmSpace.sm),
                  TextFormField(
                    controller: _ownerNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Master Tailor / Owner Name *',
                      hintText: 'e.g. Lakshmi Devi',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: TmSpace.sm),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Mobile Number *',
                      prefixIcon: Icon(Icons.call_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                      return digits.length < 8
                          ? 'Enter a valid mobile number'
                          : null;
                    },
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _sameWhatsapp,
                    title: const Text('WhatsApp number is same as Mobile'),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (v) =>
                        setState(() => _sameWhatsapp = v ?? true),
                  ),
                  if (!_sameWhatsapp) ...[
                    TextFormField(
                      controller: _whatsappCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'WhatsApp Number',
                        prefixIcon: Icon(Icons.chat_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: TmSpace.sm),
                  ],

                  const SizedBox(height: TmSpace.md),
                  Text(
                    'Shop Address (Optional)',
                    style: context.tmText.titleMedium,
                  ),
                  const SizedBox(height: TmSpace.xs),
                  TextFormField(
                    controller: _addressCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Street / Shop No.',
                      prefixIcon: Icon(Icons.location_on_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: TmSpace.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cityCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'City / Town',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: TmSpace.sm),
                      Expanded(
                        child: TextFormField(
                          controller: _stateCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'State',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TmSpace.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _pincodeCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'PIN / ZIP Code',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: TmSpace.sm),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _currency,
                          decoration: const InputDecoration(
                            labelText: 'Currency',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            for (final sym in _currencies)
                              DropdownMenuItem(value: sym, child: Text(sym)),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _currency = v);
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: TmSpace.md),
                  Text(
                    'Branding & Receipts (Optional)',
                    style: context.tmText.titleMedium,
                  ),
                  const SizedBox(height: TmSpace.xs),
                  TextFormField(
                    controller: _gstCtrl,
                    decoration: const InputDecoration(
                      labelText: 'GST / Business Reg. No.',
                      prefixIcon: Icon(Icons.receipt_long_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: TmSpace.sm),
                  TextFormField(
                    controller: _taglineCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Order Card Footer / Note',
                      hintText: 'e.g. Free fitting adjustments within 7 days',
                      prefixIcon: Icon(Icons.notes_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: TmSpace.lg),
                  TmButton(
                    label: widget.isInitialSetup
                        ? 'Save & Enter TailorMaster'
                        : 'Save Shop Profile',
                    icon: Icons.check_rounded,
                    isLoading: _saving,
                    fullWidth: true,
                    onPressed: _saving ? null : _save,
                  ),
                  const SizedBox(height: TmSpace.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
