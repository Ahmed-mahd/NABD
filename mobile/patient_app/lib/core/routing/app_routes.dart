/// Every screen of the patient app, numbered as in the team task distribution.
///
/// This enum is the single source of truth for screen paths: navigate with
/// `context.go(AppScreen.home.path)`, never with hand-typed strings, so a
/// typo becomes a compile error instead of a broken link.
///
/// Paths form a hierarchy: screens used after sign-in live under `/home`, so
/// go_router builds the back stack [Home, screen] and Back returns to Home.
enum AppScreen {
  // Before sign-in: top-level routes.
  splash(1, 'Splash', '/'),
  onboarding(2, 'Onboarding', '/onboarding'),
  permissions(3, 'Permissions', '/permissions'),
  register(4, 'Register', '/register'),
  login(5, 'Login & Recovery', '/login'),
  medicalProfileSetup(6, 'Medical Profile Setup', '/setup/medical-profile'),
  emergencyContacts(7, 'Emergency Contacts', '/setup/emergency-contacts'),

  // The root of the signed-in app.
  home(8, 'Home', '/home'),

  // Everything reached from Home.
  emergencyConfirmation(9, 'Emergency Confirmation', '/home/emergency/confirm'),
  aiAssistant(10, 'AI Emergency Assistant', '/home/emergency/assistant'),
  caseSummaryReview(11, 'Case Summary Review', '/home/emergency/summary'),
  searchingDoctor(12, 'Searching for Doctor', '/home/emergency/searching'),
  doctorAccepted(13, 'Doctor Accepted', '/home/emergency/accepted'),
  videoConsultation(14, 'Video Consultation', '/home/consultation/video'),
  doctorDecision(15, 'Doctor Decision', '/home/consultation/decision'),
  escalation(16, 'Escalation', '/home/emergency/escalation'),
  consultationSummary(17, 'Consultation Summary & Rating', '/home/consultation/summary'),
  keychainPairing(18, 'Keychain Pairing', '/home/keychain/pair'),
  keychainStatus(19, 'Keychain Status & Live Vitals', '/home/keychain/status'),
  doctors(20, 'Doctors List & Profile', '/home/doctors'),
  appointments(21, 'Appointments', '/home/appointments'),
  medicalRecords(22, 'Medical Records', '/home/records'),
  prescriptions(23, 'Prescriptions', '/home/prescriptions'),
  nearbyServices(24, 'Nearby Services', '/home/nearby'),
  notifications(25, 'Notifications', '/home/notifications'),
  profileSettings(26, 'Profile & Settings', '/home/profile');

  const AppScreen(this.number, this.title, this.path);

  /// Screen number in the task distribution document.
  final int number;

  /// Developer-facing name (user-facing text comes from translations).
  final String title;

  /// Full URL-style path, used with context.go / context.push.
  final String path;

  /// True for screens nested under Home (Back from them leads to Home).
  bool get isInsideHome => path.startsWith('${AppScreen.home.path}/');
}