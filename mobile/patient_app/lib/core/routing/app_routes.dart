/// Every screen of the patient app, numbered as in the team task distribution.
///
/// This enum is the single source of truth for screen paths: navigate with
/// `context.push(AppScreen.home.path)`, never with hand-typed strings, so a
/// typo becomes a compile error instead of a broken link.
enum AppScreen {
  splash(1, 'Splash', '/'),
  onboarding(2, 'Onboarding', '/onboarding'),
  permissions(3, 'Permissions', '/permissions'),
  register(4, 'Register', '/register'),
  login(5, 'Login & Recovery', '/login'),
  medicalProfileSetup(6, 'Medical Profile Setup', '/setup/medical-profile'),
  emergencyContacts(7, 'Emergency Contacts', '/setup/emergency-contacts'),
  home(8, 'Home', '/home'),
  emergencyConfirmation(9, 'Emergency Confirmation', '/emergency/confirm'),
  aiAssistant(10, 'AI Emergency Assistant', '/emergency/assistant'),
  caseSummaryReview(11, 'Case Summary Review', '/emergency/summary'),
  searchingDoctor(12, 'Searching for Doctor', '/emergency/searching'),
  doctorAccepted(13, 'Doctor Accepted', '/emergency/accepted'),
  videoConsultation(14, 'Video Consultation', '/consultation/video'),
  doctorDecision(15, 'Doctor Decision', '/consultation/decision'),
  escalation(16, 'Escalation', '/emergency/escalation'),
  consultationSummary(17, 'Consultation Summary & Rating', '/consultation/summary'),
  keychainPairing(18, 'Keychain Pairing', '/keychain/pair'),
  keychainStatus(19, 'Keychain Status & Live Vitals', '/keychain/status'),
  doctors(20, 'Doctors List & Profile', '/doctors'),
  appointments(21, 'Appointments', '/appointments'),
  medicalRecords(22, 'Medical Records', '/records'),
  prescriptions(23, 'Prescriptions', '/prescriptions'),
  nearbyServices(24, 'Nearby Services', '/nearby'),
  notifications(25, 'Notifications', '/notifications'),
  profileSettings(26, 'Profile & Settings', '/profile');

  const AppScreen(this.number, this.title, this.path);

  /// Screen number in the task distribution document.
  final int number;

  /// Developer-facing name (user-facing text will be translated later).
  final String title;

  /// URL-style path used by go_router.
  final String path;
}