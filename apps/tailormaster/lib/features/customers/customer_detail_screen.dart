import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../core/state/app_settings_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/widgets.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/database_providers.dart';
import '../../data/repositories/serialization.dart';
import '../studio/state/studio_session_provider.dart';

/// Customer detail screen displaying saved Measurement Profiles (Trial versions)
/// and past Pattern Drafts with 1-tap re-drafting.
class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.tmColors;
    final unit = ref.watch(appSettingsProvider).displayUnit;
    final profilesAsync = ref.watch(customerProfilesProvider(customerId));
    final draftsAsync = ref.watch(customerDraftsProvider(customerId));

    return FutureBuilder<Customer?>(
      future: ref.read(tailorRepositoryProvider).getCustomer(customerId),
      builder: (context, snap) {
        final cust = snap.data;
        if (snap.connectionState == ConnectionState.waiting && cust == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (cust == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Customer')),
            body: const Center(child: Text('Customer not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(cust.name),
            actions: [
              IconButton(
                tooltip: 'Delete customer',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  await ref
                      .read(tailorRepositoryProvider)
                      .deleteCustomer(cust.id);
                  if (context.mounted) context.pop();
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(TmSpace.md),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TmSpace.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: c.selectedTint,
                            child: Text(
                              cust.name[0].toUpperCase(),
                              style: TextStyle(
                                color: c.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: TmSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cust.name,
                                  style: context.tmText.titleLarge,
                                ),
                                Text(
                                  [
                                    cust.customerCode,
                                    if (cust.phone != null) cust.phone!,
                                  ].join(' · '),
                                  style: TextStyle(color: c.inkSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (cust.notes != null) ...[
                        const SizedBox(height: TmSpace.sm),
                        Text(
                          cust.notes!,
                          style: TextStyle(color: c.inkSecondary),
                        ),
                      ],
                      const SizedBox(height: TmSpace.md),
                      TmButton(
                        label: 'New Blouse Draft for ${cust.name}',
                        icon: Icons.add,
                        fullWidth: true,
                        onPressed: () {
                          ref
                              .read(studioSessionProvider.notifier)
                              .startNew(
                                customerId: cust.id,
                                customerName: cust.name,
                              );
                          context.push('/studio/measurements');
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: TmSpace.lg),
              Text('Measurement Profiles', style: context.tmText.titleLarge),
              const SizedBox(height: TmSpace.xs),
              profilesAsync.when(
                data: (profiles) => profiles.isEmpty
                    ? Card(
                        child: Padding(
                          padding: const EdgeInsets.all(TmSpace.md),
                          child: Text(
                            'No saved profiles yet. Tap "Save Profile" on the '
                            'Measurements screen to store Trial revisions.',
                            style: TextStyle(color: c.inkSecondary),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (final p in profiles) ...[
                            Card(
                              margin: const EdgeInsets.only(bottom: TmSpace.xs),
                              child: ListTile(
                                title: Text(p.label),
                                subtitle: Text(
                                  '${p.source == "stitchedGarment" ? "Old Blouse" : "Body"}'
                                  '${p.presetSize == null ? "" : " · Size ${p.presetSize}\""}'
                                  ' · Bust ${formatMeasurement(decodeBlouseMeasurements(p.measurementsJson).centerChestMm, unit)}',
                                ),
                                trailing: TextButton(
                                  onPressed: () {
                                    ref
                                        .read(studioSessionProvider.notifier)
                                        .startNew(
                                          customerId: cust.id,
                                          customerName: cust.name,
                                          initialMeasurements:
                                              decodeBlouseMeasurements(
                                                p.measurementsJson,
                                              ),
                                          profileId: p.id,
                                        );
                                    context.push('/studio/measurements');
                                  },
                                  child: const Text('Use'),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Error: $e'),
              ),
              const SizedBox(height: TmSpace.lg),
              Text('Past Drafts', style: context.tmText.titleLarge),
              const SizedBox(height: TmSpace.xs),
              draftsAsync.when(
                data: (drafts) => drafts.isEmpty
                    ? Card(
                        child: Padding(
                          padding: const EdgeInsets.all(TmSpace.md),
                          child: Text(
                            'No drafts linked to this customer yet.',
                            style: TextStyle(color: c.inkSecondary),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (final d in drafts)
                            Card(
                              margin: const EdgeInsets.only(bottom: TmSpace.xs),
                              child: ListTile(
                                leading: Icon(
                                  Icons.architecture_outlined,
                                  color: c.primary,
                                ),
                                title: Text(d.title),
                                subtitle: Text(d.templateId),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 14,
                                ),
                                onTap: () {
                                  ref
                                      .read(studioSessionProvider.notifier)
                                      .loadFromDraft(
                                        d,
                                        customerName: cust.name,
                                      );
                                  context.push('/studio/canvas');
                                },
                              ),
                            ),
                        ],
                      ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Error: $e'),
              ),
            ],
          ),
        );
      },
    );
  }
}
