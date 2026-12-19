import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

class CustomersPlaceholderScreen extends StatelessWidget {
  const CustomersPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.tmColors;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navCustomers)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(TmSpace.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.people_outline, size: 48, color: c.primary),
                const SizedBox(height: TmSpace.md),
                Text(
                  l10n.customersEmptyTitle,
                  style: context.tmText.titleLarge,
                ),
                const SizedBox(height: TmSpace.xs),
                Text(
                  l10n.customersEmptyBody,
                  textAlign: TextAlign.center,
                  style: context.tmText.bodyMedium?.copyWith(
                    color: c.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
