/// Lifecycle of one emergency doctor request, as the patient app sees it.
///
/// PROVISIONAL: follows the task distribution ("searching, request sent,
/// accepted, timeout/fallback") and the draft contract in
/// shared/api_contracts/emergency_request_status.md. Must be confirmed with
/// Ahmed (coordination agent) and Fadi (doctor app) before real integration.
enum EmergencyStatus {
  /// Looking for an available doctor.
  searching,

  /// A specific doctor has been asked and hasn't answered yet.
  requestSent,

  /// A doctor accepted. The consultation can start.
  accepted,

  /// No doctor accepted in time. The app must offer the fallback:
  /// nearby hospitals and the 123 ambulance number.
  timedOut,

  /// The patient cancelled the request.
  cancelled;

  /// True when this request will never change again.
  bool get isFinal => this == accepted || this == timedOut || this == cancelled;
}