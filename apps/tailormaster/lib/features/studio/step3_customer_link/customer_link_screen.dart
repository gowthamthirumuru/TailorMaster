import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/database_providers.dart';
import '../state/studio_session_provider.dart';

enum _LinkMode { quick, newCustomer, existing }

/// Studio Step 3: Lean customer link (`Quick Draft` skip, `New`, or `Existing`).
class CustomerLinkScreen extends ConsumerStatefulWidget {
  const CustomerLinkScreen({super.key});

  @override
  ConsumerState<CustomerLinkScreen> createState() => _CustomerLinkScreenState();
}

class _CustomerLinkScreenState extends ConsumerState<CustomerLinkScreen> {
  _LinkMode _mode = _LinkMode.quick;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final notifier = ref.read(studioSessionProvider.notifier);
    if (_mode == _LinkMode.quick) {
      notifier.setCustomer();
      context.push('/studio/measurements');
      return;
    }

    if (_mode == _LinkMode.newCustomer) {
      if (_nameCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a customer name.')),
        );
        return;
      }
      try {
        final created = await ref
            .read(tailorRepositoryProvider)
            .createCustomer(
              name: _nameCtrl.text,
              phone: _phoneCtrl.text,
              notes: _notesCtrl.text,
            );
        if (!mounted) return;
        notifier.setCustomer(
          customerId: created.id,
          customerName: created.name,
        );
        context.push('/studio/measurements');
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save customer. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final customersAsync = ref.watch(customersStreamProvider(_search));

    return Scaffold(
      appBar: AppBar(title: const Text('Customer')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(TmSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<_LinkMode>(
                  segments: const [
                    ButtonSegment(value: _LinkMode.quick, label: Text('Quick')),
                    ButtonSegment(
                      value: _LinkMode.newCustomer,
                      label: Text('New'),
                    ),
                    ButtonSegment(
                      value: _LinkMode.existing,
                      label: Text('Existing'),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
                const SizedBox(height: TmSpace.md),
                Expanded(
                  child: switch (_mode) {
                    _LinkMode.quick => Center(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(TmSpace.lg),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.bolt, size: 40, color: c.accent),
                              const SizedBox(height: TmSpace.sm),
                              Text(
                                'Quick Draft (No Customer)',
                                style: context.tmText.titleLarge,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Jump straight to measurements and generate your '
                                'cutting pattern in seconds.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: c.inkSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _LinkMode.newCustomer => ListView(
                      children: [
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Full Name *',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: TmSpace.sm),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: TmSpace.sm),
                        TextField(
                          controller: _notesCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Fit Notes (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                    _LinkMode.existing => Column(
                      children: [
                        TextField(
                          onChanged: (v) => setState(() => _search = v),
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search),
                            hintText: 'Search by name, code, or phone...',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: TmSpace.sm),
                        Expanded(
                          child: customersAsync.when(
                            data: (list) => list.isEmpty
                                ? Center(
                                    child: Text(
                                      'No matching customers yet.',
                                      style: TextStyle(color: c.inkMuted),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: list.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: TmSpace.xs),
                                    itemBuilder: (_, i) {
                                      final cust = list[i];
                                      return Card(
                                        child: ListTile(
                                          leading: CircleAvatar(
                                            backgroundColor: c.selectedTint,
                                            child: Text(
                                              cust.name.trim().isEmpty
                                                  ? '?'
                                                  : String.fromCharCode(
                                                      cust.name
                                                          .trim()
                                                          .runes
                                                          .first,
                                                    ).toUpperCase(),
                                              style: TextStyle(
                                                color: c.primary,
                                              ),
                                            ),
                                          ),
                                          title: Text(cust.name),
                                          subtitle: Text(
                                            (cust.phone != null &&
                                                    cust.phone!.isNotEmpty)
                                                ? cust.phone!
                                                : cust.customerCode,
                                          ),
                                          trailing: const Icon(
                                            Icons.arrow_forward_ios,
                                            size: 14,
                                          ),
                                          onTap: () {
                                            ref
                                                .read(
                                                  studioSessionProvider
                                                      .notifier,
                                                )
                                                .setCustomer(
                                                  customerId: cust.id,
                                                  customerName: cust.name,
                                                );
                                            context.push(
                                              '/studio/measurements',
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (e, _) => Center(child: Text('Error: $e')),
                          ),
                        ),
                      ],
                    ),
                  },
                ),
                if (_mode != _LinkMode.existing)
                  TmButton(
                    label: 'Next: Measurements',
                    trailingIcon: Icons.arrow_forward,
                    fullWidth: true,
                    onPressed: _continue,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
