import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/emergency_call_button.dart';
import '../../../l10n/l10n.dart';
import '../domain/emergency_request.dart';
import '../domain/emergency_status.dart';
import 'emergency_request_provider.dart';

/// Screen 13 – Doctor Accepted.
class DoctorAcceptedScreen extends ConsumerWidget {
  const DoctorAcceptedScreen({super.key, required this.requestId});

  /// From the URL (?requestId=...). Untrusted: may be missing or wrong.
  final String? requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final requestId = this.requestId;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.acceptedAppBarTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: requestId == null
                      ? const _NotFoundView()
                      : switch (ref.watch(emergencyRequestProvider(requestId))) {
                          // Only a request that is REALLY accepted is shown as accepted.
                          AsyncData(:final value)
                              when value.status == EmergencyStatus.accepted =>
                            _AcceptedView(request: value),
                          AsyncData() || AsyncError() => const _NotFoundView(),
                          _ => const CircularProgressIndicator(),
                        },
                ),
              ),
              const SizedBox(height: 16),
              // The emergency isn't over yet: 123 stays one tap away.
              const EmergencyCallButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _AcceptedView extends StatelessWidget {
  const _AcceptedView({required this.request});

  final EmergencyRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final doctorName = request.doctorName;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle, size: 72, color: AppColors.green),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.acceptedTitle,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(doctorName ?? l10n.acceptedYourDoctor),
            subtitle: doctorName == null ? null : Text(l10n.acceptedYourDoctor),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.acceptedNextStep, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        FilledButton.icon(
          icon: const Icon(Icons.videocam),
          label: Text(l10n.startVideoConsultation),
          onPressed: () => context.go(
            Uri(
              path: AppScreen.videoConsultation.path,
              queryParameters: {'requestId': request.id},
            ).toString(),
          ),
        ),
      ],
    );
  }
}

class _NotFoundView extends StatelessWidget {
  const _NotFoundView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.search_off, size: 64, color: theme.colorScheme.error),
        const SizedBox(height: 16),
        Text(l10n.requestNotFound, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: () => context.go(AppScreen.home.path),
          child: Text(l10n.backToHome),
        ),
      ],
    );
  }
}