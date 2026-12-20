import 'package:flutter/widgets.dart';

/// Computes a safe `sharePositionOrigin` popover anchor rectangle for iPadOS /
/// macOS share sheets (prevents `PlatformException` / crash on `share_plus`).
Rect? shareOriginFor(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  if (box != null && box.hasSize && box.size.width > 0 && box.size.height > 0) {
    final origin = box.localToGlobal(Offset.zero);
    return origin & box.size;
  }
  final size = MediaQuery.maybeSizeOf(context);
  if (size == null) return null;
  return Rect.fromCenter(
    center: Offset(size.width * 0.5, size.height * 0.5),
    width: 1,
    height: 1,
  );
}

/// Sanitizes a draft title or ID into a filesystem- and share-safe ASCII stem
/// (falls back to [fallback] for empty or non-ASCII-only titles).
String sanitizeExportFilename(
  String raw, {
  String fallback = 'TailorMaster_Pattern',
}) {
  final cleaned = raw
      .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  if (cleaned.isEmpty) return fallback;
  return cleaned.length > 64 ? cleaned.substring(0, 64) : cleaned;
}
