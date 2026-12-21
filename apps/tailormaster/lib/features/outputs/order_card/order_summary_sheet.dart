import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/state/app_settings_provider.dart';
import '../../../core/state/shop_profile_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/export_helpers.dart';
import '../../studio/catalog_visuals/composite_blouse_preview.dart';
import '../../studio/state/studio_session_provider.dart';
import 'order_card_pdf_renderer.dart';

/// Boutique order progression status persisted locally per draft ID.
enum BlouseOrderStatus {
  measured('Measured', Icons.straighten_rounded, Color(0xFF0284C7)),
  cut('Cut', Icons.content_cut_rounded, Color(0xFFB45309)),
  stitched('Stitched', Icons.checkroom_rounded, Color(0xFF7C3AED)),
  trial('Trial', Icons.accessibility_new_rounded, Color(0xFFDB2777)),
  delivered('Delivered', Icons.verified_rounded, Color(0xFF059669));

  const BlouseOrderStatus(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

/// Shareable boutique **Customer Order Card** bottom sheet displaying the live
/// composite blouse visual, measurements, meterage, and order status badge.
Future<void> showOrderSummarySheet(
  BuildContext context, {
  required PatternDocument doc,
  required String draftId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => _OrderSummaryContent(doc: doc, draftId: draftId),
  );
}

class _OrderSummaryContent extends ConsumerStatefulWidget {
  const _OrderSummaryContent({required this.doc, required this.draftId});

  final PatternDocument doc;
  final String draftId;

  @override
  ConsumerState<_OrderSummaryContent> createState() =>
      _OrderSummaryContentState();
}

class _OrderSummaryContentState extends ConsumerState<_OrderSummaryContent> {
  final GlobalKey _cardKey = GlobalKey();
  BlouseOrderStatus _status = BlouseOrderStatus.measured;
  bool _busy = false;

  String get _prefKey => 'tm_order_status_${widget.draftId}';

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(sharedPreferencesProvider);
    final saved = prefs?.getString(_prefKey);
    if (saved != null) {
      _status = BlouseOrderStatus.values.firstWhere(
        (s) => s.name == saved,
        orElse: () => BlouseOrderStatus.measured,
      );
    }
  }

  Future<void> _setStatus(BlouseOrderStatus next) async {
    setState(() => _status = next);
    await ref.read(sharedPreferencesProvider)?.setString(_prefKey, next.name);
  }

  Future<void> _shareTextSummary(
    StudioSessionState session,
    MeasurementDisplayFormat fmt,
    NestedLayout lay36,
    NestedLayout lay44,
  ) async {
    String f(double mm) => formatWithDisplayFormat(mm, fmt);
    final m = session.measurements;
    final customer = session.customerName?.trim().isNotEmpty == true
        ? session.customerName!.trim()
        : 'Walk-in Customer';
    final buf = StringBuffer()
      ..writeln('TAILORMASTER — BLOUSE ORDER CARD')
      ..writeln('Customer: $customer')
      ..writeln('Status: ${_status.label}')
      ..writeln('Style: ${session.family.label} (${session.opening.label})')
      ..writeln('Sleeve: ${session.sleeveStyle.label}')
      ..writeln(
        'Neck: F ${session.frontNeckStyle.label} / B ${session.backNeckStyle.label}',
      )
      ..writeln(
        'Fabric Est.: ${lay36.estimatedMainMeters.toStringAsFixed(2)} m (36") · '
        '${lay44.estimatedMainMeters.toStringAsFixed(2)} m (44")',
      )
      ..writeln('--- Measurements (${fmt.label}) ---')
      ..writeln('Length: ${f(m.lengthMm)} | Bust: ${f(m.centerChestMm)}')
      ..writeln(
        'Upper Chest: ${f(m.upperChestMm)} | Waist: ${f(m.waistMm)}',
      )
      ..writeln(
        'Shoulder: ${f(m.fullShoulderMm)} | Strap: ${f(m.strapWidthMm)}',
      )
      ..writeln(
        'F.Neck: ${f(m.frontNeckDepthMm)} | B.Neck: ${f(m.backNeckDepthMm)}',
      )
      ..writeln('Armhole: ${f(m.armholeRoundMm)} | Apex: ${f(m.frontDartPointMm)}')
      ..writeln(
        'Sleeve L: ${f(m.sleeveLengthMm)} | Round: ${f(m.sleeveRoundMm)}',
      );
    await SharePlus.instance.share(
      ShareParams(
        sharePositionOrigin: shareOriginFor(context),
        text: buf.toString(),
        subject: 'Blouse Order — $customer',
      ),
    );
  }

  Future<void> _sharePngCard(StudioSessionState session) async {
    setState(() => _busy = true);
    try {
      final shareOrigin = shareOriginFor(context);
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final img = await boundary.toImage(pixelRatio: 2.5);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return;
      final customer = session.customerName?.trim().isNotEmpty == true
          ? session.customerName!.trim()
          : 'Customer';
      await SharePlus.instance.share(
        ShareParams(
          sharePositionOrigin: shareOrigin,
          files: [
            XFile.fromData(
              data.buffer.asUint8List(),
              mimeType: 'image/png',
              name:
                  'TailorMaster_Order_${sanitizeExportFilename(customer)}.png',
            ),
          ],
          text: 'Blouse Order Card — $customer (${_status.label})',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not export PNG: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _printOrderPdf(
    StudioSessionState session,
    DisplayUnit unit,
    NestedLayout lay36,
    NestedLayout lay44,
  ) async {
    setState(() => _busy = true);
    try {
      final customer = session.customerName?.trim().isNotEmpty == true
          ? session.customerName!.trim()
          : 'Walk-in Customer';
      final settings = ref.read(appSettingsProvider);
      final shop = ref.read(shopProfileProvider);
      final useBranding =
          settings.showShopBrandingOnExports && shop.hasBranding;
      await Printing.layoutPdf(
        name: 'OrderCard_${sanitizeExportFilename(customer)}.pdf',
        onLayout: (_) => generateOrderCardPdf(
          customerName: customer,
          statusLabel: _status.label,
          familyLabel: session.family.label.replaceFirst('★ ', ''),
          openingLabel: session.opening.label,
          sleeveLabel: session.sleeveStyle.label,
          frontNeckLabel: session.frontNeckStyle.label,
          backNeckLabel: session.backNeckStyle.label,
          measurements: session.measurements,
          meters36: lay36.estimatedMainMeters,
          meters44: lay44.estimatedMainMeters,
          pieceCount: widget.doc.pieces.length,
          shopName: useBranding ? shop.shopName : null,
          shopPhone: useBranding ? shop.phone : null,
          shopAddress: useBranding ? shop.displayAddress : null,
          receiptFooter: useBranding ? shop.receiptTagline : null,
          unit: unit,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not open PDF: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(studioSessionProvider);
    final fmt = ref.watch(appSettingsProvider).displayFormat;
    final c = context.tmColors;
    final lay36 = nestPatternForRoll(
      widget.doc,
      rollWidthMm: FabricRollWidth.cloth36In.widthMm,
    );
    final lay44 = nestPatternForRoll(
      widget.doc,
      rollWidthMm: FabricRollWidth.cloth44In.widthMm,
    );
    final m = session.measurements;
    String f(double mm) => formatWithDisplayFormat(mm, fmt);
    final customer = session.customerName?.trim().isNotEmpty == true
        ? session.customerName!.trim()
        : 'Walk-in Customer';

    final rows = <(String, String)>[
      ('Length', f(m.lengthMm)),
      ('Center Bust', f(m.centerChestMm)),
      ('Upper Chest', f(m.upperChestMm)),
      ('Waist', f(m.waistMm)),
      ('Shoulder', f(m.fullShoulderMm)),
      ('Strap Width', f(m.strapWidthMm)),
      ('Front Neck', f(m.frontNeckDepthMm)),
      ('Back Neck', f(m.backNeckDepthMm)),
      ('Armhole', f(m.armholeRoundMm)),
      ('Bust Apex', f(m.frontDartPointMm)),
      ('Sleeve Len', f(m.sleeveLengthMm)),
      ('Sleeve Rnd', f(m.sleeveRoundMm)),
    ];

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          TmSpace.md,
          0,
          TmSpace.md,
          TmSpace.lg,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer Order Card',
                      style: context.tmText.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$customer · ${session.family.label}',
                      style: context.tmText.bodySmall?.copyWith(
                        color: c.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _status.color.withValues(alpha: 0.14),
                  borderRadius: TmRadius.pillAll,
                  border: Border.all(
                    color: _status.color.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_status.icon, size: 14, color: _status.color),
                    const SizedBox(width: 4),
                    Text(
                      _status.label,
                      style: context.tmText.labelSmall?.copyWith(
                        color: _status.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: TmSpace.sm),

          // Capturable PNG Order Card surface
          RepaintBoundary(
            key: _cardKey,
            child: Container(
              color: c.surface,
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: TmRadius.cardAll,
                    child: CompositeBlousePreview(
                      session: session,
                      viewMode: CompositePaneSelection.both,
                      compact: true,
                      onViewModeChanged: (_) {},
                      onColorChanged: (_) {},
                    ),
                  ),
                  const SizedBox(height: TmSpace.sm),
                  // Fabric Meterage strip
                  Container(
                    padding: const EdgeInsets.all(TmSpace.sm),
                    decoration: BoxDecoration(
                      color: c.surfaceMuted,
                      borderRadius: TmRadius.inputAll,
                      border: Border.all(color: c.borderSubtle),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text('36" Cotton', style: context.tmText.labelSmall),
                            Text(
                              '${lay36.estimatedMainMeters.toStringAsFixed(2)} m',
                              style: tmMetricStyle(
                                color: c.primary,
                                fontSize: 16,
                                mono: true,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              '44" Silk / Saree',
                              style: context.tmText.labelSmall,
                            ),
                            Text(
                              '${lay44.estimatedMainMeters.toStringAsFixed(2)} m',
                              style: tmMetricStyle(
                                color: c.accentText,
                                fontSize: 16,
                                mono: true,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text('Pieces', style: context.tmText.labelSmall),
                            Text(
                              '${widget.doc.pieces.length}',
                              style: tmMetricStyle(
                                color: c.inkPrimary,
                                fontSize: 16,
                                mono: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: TmSpace.sm),
                  // Compact measurement summary grid
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final row in rows)
                        Container(
                          width: 112,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: TmRadius.inputAll,
                            border: Border.all(color: c.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.$1,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.tmText.labelSmall?.copyWith(
                                  color: c.inkMuted,
                                  fontSize: 10,
                                ),
                              ),
                              Text(
                                row.$2,
                                style: tmMetricStyle(
                                  color: c.inkPrimary,
                                  fontSize: 13,
                                  mono: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: TmSpace.sm),
          // Status progression chips
          Text(
            'Order Status',
            style: context.tmText.labelMedium?.copyWith(
              color: c.inkSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in BlouseOrderStatus.values)
                ChoiceChip(
                  avatar: Icon(s.icon, size: 14, color: s.color),
                  label: Text(s.label),
                  selected: _status == s,
                  onSelected: (_) => _setStatus(s),
                ),
            ],
          ),
          const SizedBox(height: TmSpace.md),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _sharePngCard(session),
                  icon: const Icon(Icons.image_outlined, size: 18),
                  label: const Text('Share PNG Card'),
                ),
              ),
              const SizedBox(width: TmSpace.xs),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _printOrderPdf(
                          session,
                          fmt.displayUnit,
                          lay36,
                          lay44,
                        ),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('PDF Receipt'),
                ),
              ),
              IconButton(
                tooltip: 'Share Text Summary',
                onPressed: () => _shareTextSummary(session, fmt, lay36, lay44),
                icon: const Icon(Icons.chat_outlined),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
