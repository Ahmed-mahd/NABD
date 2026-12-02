/// Whether one sensor value can be trusted.
///
/// Missing or bad readings are explicit states, never a silent "normal"
/// value (AI workstream proposal: a failed or missing measurement must
/// never look like a normal result).
enum MeasurementStatus {
  /// The value was measured and passed the device's checks.
  valid,

  /// The sensor isn't touching the skin, so there is no value.
  noContact,

  /// The device doesn't provide this value right now.
  unavailable,
}

/// One sensor value with its status. [value] is set only when [status]
/// is [MeasurementStatus.valid].
class Measurement {
  const Measurement.valid(double this.value) : status = MeasurementStatus.valid;
  const Measurement.noContact()
      : value = null,
        status = MeasurementStatus.noContact;
  const Measurement.unavailable()
      : value = null,
        status = MeasurementStatus.unavailable;

  final double? value;
  final MeasurementStatus status;
}

/// One set of readings from the NABD keychain.
///
/// PROTOTYPE DEVICE: these readings are for information only. The app shows
/// them but never judges them; interpreting vital signs is the doctor's job.
class VitalSigns {
  const VitalSigns({
    required this.heartRateBpm,
    required this.spo2Percent,
    required this.temperatureCelsius,
    required this.measuredAt,
  });

  /// Beats per minute.
  final Measurement heartRateBpm;

  /// Blood oxygen saturation, in percent.
  final Measurement spo2Percent;

  /// Skin temperature, in degrees Celsius.
  final Measurement temperatureCelsius;

  /// When the device took the readings.
  final DateTime measuredAt;
}
