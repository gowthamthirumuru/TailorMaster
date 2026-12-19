import 'package:meta/meta.dart';

/// Severity level for measurement and geometry diagnostics.
enum DiagnosticSeverity { info, warning, error }

/// Structured validation message surfaced in Measurement & Pattern Canvas UIs.
@immutable
class PatternDiagnostic {
  const PatternDiagnostic({
    required this.code,
    required this.severity,
    required this.message,
    this.field,
    this.suggestion,
  });

  final String code;
  final DiagnosticSeverity severity;
  final String? field;
  final String message;
  final String? suggestion;

  @override
  String toString() =>
      '[${severity.name.toUpperCase()}] $code${field == null ? '' : ' ($field)'}: $message';
}
