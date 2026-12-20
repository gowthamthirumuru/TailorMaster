import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/widgets.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/database_providers.dart';
import '../../l10n/app_localizations.dart';

/// Alphabetical searchable directory of saved customers.
class CustomersListScreen extends ConsumerStatefulWidget {
  const CustomersListScreen({super.key});

  @override
  ConsumerState<CustomersListScreen> createState() =>
      _CustomersListScreenState();
}

class _CustomersListScreenState extends ConsumerState<CustomersListScreen> {
  String _query = '';

  Future<void> _addCustomer() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    try {
      final ok = await showTmBottomSheet<bool>(
        context: context,
        title: 'New Customer',
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(TmSpace.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: TmSpace.sm),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: TmSpace.sm),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: TmSpace.md),
              TmButton(
                label: 'Save Customer',
                fullWidth: true,
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  Navigator.of(ctx).pop(true);
                },
              ),
            ],
          ),
        ),
      );

      if (ok != true || !mounted) return;
      final created = await ref
          .read(tailorRepositoryProvider)
          .createCustomer(
            name: nameCtrl.text,
            phone: phoneCtrl.text,
            notes: notesCtrl.text,
          );
      if (mounted) context.push('/customers/${created.id}');
    } finally {
      nameCtrl.dispose();
      phoneCtrl.dispose();
      notesCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.tmColors;
    final customersAsync = ref.watch(customersStreamProvider(_query));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navCustomers)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCustomer,
        backgroundColor: c.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: EdgeInsets.all(context.horizontalPadding),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search customers...',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: TmSpace.md),
                Expanded(
                  child: customersAsync.when(
                    data: (customers) {
                      if (customers.isEmpty) {
                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 360),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.people_outline,
                                  size: 48,
                                  color: c.inkMuted,
                                ),
                                const SizedBox(height: TmSpace.sm),
                                Text(
                                  l10n.customersEmptyTitle,
                                  style: context.tmText.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.customersEmptyBody,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: c.inkSecondary),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = responsiveGridColumns(
                            constraints.maxWidth,
                          );
                          if (cols <= 1) {
                            return ListView.separated(
                              itemCount: customers.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: TmSpace.xs),
                              itemBuilder: (_, i) =>
                                  _buildCustomerCard(context, customers[i], c),
                            );
                          }
                          return GridView.builder(
                            itemCount: customers.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  mainAxisSpacing: TmSpace.sm,
                                  crossAxisSpacing: TmSpace.sm,
                                  mainAxisExtent: 82,
                                ),
                            itemBuilder: (_, i) =>
                                _buildCustomerCard(context, customers[i], c),
                          );
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerCard(BuildContext context, Customer cust, TmColors c) {
    final name = cust.name.trim();
    final phone = cust.phone;
    return Card(
      margin: EdgeInsets.zero,
      child: Center(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: c.selectedTint,
            child: Text(
              name.isEmpty
                  ? '?'
                  : String.fromCharCode(name.runes.first).toUpperCase(),
              style: TextStyle(color: c.primary, fontWeight: FontWeight.w700),
            ),
          ),
          title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            [
              cust.customerCode,
              if (phone != null && phone.isNotEmpty) phone,
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
          onTap: () => context.push('/customers/${cust.id}'),
        ),
      ),
    );
  }
}
