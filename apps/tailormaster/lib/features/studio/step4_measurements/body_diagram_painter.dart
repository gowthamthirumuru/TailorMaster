import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// All 13 core blouse measurement fields with friendly labels, tape hints,
/// and getter/setter indices matching `BlouseMeasurements`.
enum BlouseFieldKey {
  length(
    label: 'Length',
    hint: 'High shoulder point (base of neck) straight down to desired hem.',
  ),
  upperChest(
    label: 'Upper Chest',
    hint:
        'Under armpits above bust mounds — locks shoulders & prevents gaping.',
  ),
  centerChest(
    label: 'Center Chest',
    hint: 'Around fullest bust point on a normal exhale, tape level at back.',
  ),
  waist(
    label: 'Waist Round',
    hint: 'Snug around underbust/waist band where lower blouse edge sits.',
  ),
  fullShoulder(
    label: 'Full Shoulder',
    hint: 'Across upper back from outer shoulder bone tip to tip.',
  ),
  strapWidth(
    label: 'Strap Width',
    hint: 'Finished shoulder strap width resting between neck and armhole.',
  ),
  frontNeckDepth(
    label: 'Front Neck Depth',
    hint: 'From high shoulder point down to bottom of front neckline.',
  ),
  backNeckDepth(
    label: 'Back Neck Depth',
    hint: 'From high shoulder point down to bottom of back neckline.',
  ),
  frontDartPoint(
    label: 'Front Dart Point',
    hint: 'From high shoulder point straight down to bust apex.',
  ),
  armholeRound(
    label: 'Armhole Round',
    hint: 'Full loop around shoulder joint & armpit with arm slightly lifted.',
  ),
  sleeveLength(
    label: 'Sleeve Length',
    hint: 'From outer shoulder tip down to desired sleeve hem.',
  ),
  sleeveRound(
    label: 'Sleeve Round',
    hint: 'Circumference around the arm at the sleeve hem opening.',
  ),
  middleHandRound(
    label: 'Middle Hand Round',
    hint: 'Fullest bicep circumference for comfortable upper-arm ease.',
  );

  const BlouseFieldKey({required this.label, required this.hint});
  final String label;
  final String hint;
}

/// Minimalist dress-form vector guide highlighting the exact tape line for the
/// currently focused blouse measurement field.
class BodyDiagramGuide extends StatelessWidget {
  const BodyDiagramGuide({super.key, required this.activeField});

  final BlouseFieldKey activeField;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Container(
      padding: const EdgeInsets.all(TmSpace.sm),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: TmRadius.cardAll,
        border: Border.all(color: c.borderSubtle),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            height: 88,
            child: CustomPaint(
              painter: _BodyGuidePainter(
                field: activeField,
                outline: c.primary.withValues(alpha: 0.45),
                highlight: c.accent,
              ),
            ),
          ),
          const SizedBox(width: TmSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeField.label,
                  style: context.tmText.titleMedium?.copyWith(color: c.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  activeField.hint,
                  style: context.tmText.bodyMedium?.copyWith(
                    color: c.inkSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyGuidePainter extends CustomPainter {
  const _BodyGuidePainter({
    required this.field,
    required this.outline,
    required this.highlight,
  });

  final BlouseFieldKey field;
  final Color outline;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;

    // Clean simplified blouse silhouette with short sleeves.
    final silhouette = Path()
      ..moveTo(w * 0.34, h * 0.14)
      ..quadraticBezierTo(w * 0.50, h * 0.30, w * 0.66, h * 0.14)
      ..lineTo(w * 0.78, h * 0.18)
      ..lineTo(w * 0.94, h * 0.44)
      ..lineTo(w * 0.80, h * 0.54)
      ..lineTo(w * 0.73, h * 0.40)
      ..lineTo(w * 0.70, h * 0.86)
      ..lineTo(w * 0.30, h * 0.86)
      ..lineTo(w * 0.27, h * 0.40)
      ..lineTo(w * 0.20, h * 0.54)
      ..lineTo(w * 0.06, h * 0.44)
      ..lineTo(w * 0.22, h * 0.18)
      ..close();
    canvas.drawPath(silhouette, bodyPaint);

    final hiPaint = Paint()
      ..color = highlight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    final dotPaint = Paint()..color = highlight;

    switch (field) {
      case BlouseFieldKey.length:
        canvas.drawLine(
          Offset(w * 0.34, h * 0.14),
          Offset(w * 0.34, h * 0.86),
          hiPaint,
        );
      case BlouseFieldKey.upperChest:
        canvas.drawLine(
          Offset(w * 0.26, h * 0.38),
          Offset(w * 0.74, h * 0.38),
          hiPaint,
        );
      case BlouseFieldKey.centerChest:
        canvas.drawLine(
          Offset(w * 0.27, h * 0.54),
          Offset(w * 0.73, h * 0.54),
          hiPaint,
        );
      case BlouseFieldKey.waist:
        canvas.drawLine(
          Offset(w * 0.29, h * 0.84),
          Offset(w * 0.71, h * 0.84),
          hiPaint,
        );
      case BlouseFieldKey.fullShoulder:
        canvas.drawLine(
          Offset(w * 0.22, h * 0.16),
          Offset(w * 0.78, h * 0.16),
          hiPaint,
        );
      case BlouseFieldKey.strapWidth:
        canvas.drawLine(
          Offset(w * 0.66, h * 0.14),
          Offset(w * 0.78, h * 0.18),
          hiPaint,
        );
      case BlouseFieldKey.frontNeckDepth:
      case BlouseFieldKey.backNeckDepth:
        canvas.drawLine(
          Offset(w * 0.50, h * 0.14),
          Offset(w * 0.50, h * 0.30),
          hiPaint,
        );
        canvas.drawCircle(Offset(w * 0.50, h * 0.30), 3.2, dotPaint);
      case BlouseFieldKey.frontDartPoint:
        canvas.drawLine(
          Offset(w * 0.38, h * 0.16),
          Offset(w * 0.38, h * 0.54),
          hiPaint,
        );
        canvas.drawCircle(Offset(w * 0.38, h * 0.54), 3.5, dotPaint);
      case BlouseFieldKey.armholeRound:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.74, h * 0.32),
            width: w * 0.16,
            height: h * 0.28,
          ),
          hiPaint,
        );
      case BlouseFieldKey.sleeveLength:
        canvas.drawLine(
          Offset(w * 0.78, h * 0.18),
          Offset(w * 0.94, h * 0.44),
          hiPaint,
        );
      case BlouseFieldKey.sleeveRound:
        canvas.drawLine(
          Offset(w * 0.80, h * 0.54),
          Offset(w * 0.94, h * 0.44),
          hiPaint,
        );
      case BlouseFieldKey.middleHandRound:
        canvas.drawLine(
          Offset(w * 0.76, h * 0.43),
          Offset(w * 0.88, h * 0.34),
          hiPaint,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _BodyGuidePainter oldDelegate) =>
      oldDelegate.field != field ||
      oldDelegate.outline != outline ||
      oldDelegate.highlight != highlight;
}
