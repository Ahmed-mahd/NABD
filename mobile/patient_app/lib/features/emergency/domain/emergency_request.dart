import 'emergency_status.dart';

/// One emergency request at one moment in time.
///
/// Immutable: every change produces a new object via [copyWith], so a value
/// a screen is showing can never change underneath it.
class EmergencyRequest {
  const EmergencyRequest({
    required this.id,
    required this.status,
    required this.updatedAt,
    this.doctorName,
  });

  final String id;
  final EmergencyStatus status;
  final DateTime updatedAt;

  /// Set only once a doctor has accepted.
  final String? doctorName;

  EmergencyRequest copyWith({
    EmergencyStatus? status,
    DateTime? updatedAt,
    String? doctorName,
  }) {
    return EmergencyRequest(
      id: id,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      doctorName: doctorName ?? this.doctorName,
    );
  }
}