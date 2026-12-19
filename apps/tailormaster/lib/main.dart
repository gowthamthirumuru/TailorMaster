import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

void main() {
  runApp(const TailorMasterApp());
}

/// Phase 0 starter shell verifying workspace wiring to [pattern_core]
/// and applying the Royal Navy & Gold design baseline from DESIGN_PLAN.md.
class TailorMasterApp extends StatelessWidget {
  const TailorMasterApp({super.key});

  static const Color navyPrimary = Color(0xFF162A46);
  static const Color goldAccent = Color(0xFFB88A2E);
  static const Color paperCanvas = Color(0xFFF7F5F0);

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: navyPrimary,
      primary: navyPrimary,
      secondary: goldAccent,
      surface: Colors.white,
    );

    return MaterialApp(
      title: 'TailorMaster',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'PlusJakartaSans',
        colorScheme: scheme,
        scaffoldBackgroundColor: paperCanvas,
        appBarTheme: const AppBarTheme(
          backgroundColor: navyPrimary,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const _PhaseZeroHomePage(),
    );
  }
}

class _PhaseZeroHomePage extends StatelessWidget {
  const _PhaseZeroHomePage();

  @override
  Widget build(BuildContext context) {
    final sampleMm = inchToMm(40.0);
    final formatted = formatMeasurement(sampleMm, DisplayUnit.inches);
    final metric = formatMeasurement(sampleMm, DisplayUnit.centimeters);

    return Scaffold(
      appBar: AppBar(title: const Text('TailorMaster')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2DDD3)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7EED7),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'PHASE 0 · WORKSPACE READY',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF8C671C),
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Precision Pattern Studio',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: TailorMasterApp.navyPrimary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Blouse pattern drafting and true-scale cutting markings '
                      'built on a pure Dart CAD core.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF4A5568)),
                    ),
                    const Divider(height: 32, color: Color(0xFFE2DDD3)),
                    Text(
                      'CAD Engine Check (Size 40): $formatted  /  $metric',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: TailorMasterApp.navyPrimary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
