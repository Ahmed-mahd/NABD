import 'package:material_ui/material_ui.dart';

/// NABD brand colours, sampled from the logo and the project documents.
///
/// Provisional: replace with the approved Figma design tokens once the
/// design is shared. Screens must use these names, never raw hex values,
/// so a palette change is a one-file edit.
abstract final class AppColors {
  static const Color navy = Color(0xFF0B3A85);
  static const Color blue = Color(0xFF0750A8);
  static const Color teal = Color(0xFF0A6F8F);
  static const Color green = Color(0xFF1FB877);
  static const Color mint = Color(0xFF8FF0C4);
  static const Color slate = Color(0xFF3B5470);

  /// Reserved for emergency actions only (call 123, the emergency button),
  /// so red always means "urgent" to the patient.
  static const Color emergency = Color(0xFFC62828);
}