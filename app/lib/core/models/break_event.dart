import 'break_kind.dart';

/// One entry of the break history (RF-09).
final class BreakEvent {
  const BreakEvent({
    required this.kind,
    required this.outcome,
    required this.at,
  });

  final BreakKind kind;
  final BreakOutcome outcome;

  /// When the outcome happened (end of the break, or when it was snoozed or
  /// skipped).
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      other is BreakEvent &&
      other.kind == kind &&
      other.outcome == outcome &&
      other.at == at;

  @override
  int get hashCode => Object.hash(kind, outcome, at);

  @override
  String toString() => 'BreakEvent($kind, $outcome, $at)';
}
