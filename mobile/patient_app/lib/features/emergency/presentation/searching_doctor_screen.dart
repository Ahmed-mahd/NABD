import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/emergency_call_button.dart';
import '../../../l10n/l10n.dart';
import '../data/emergency_repository_provider.dart';
import '../domain/emergency_request.dart';
import '../domain/emergency_status.dart';
import 'doctor_search_provider.dart';

/// Screen 12 – Searching for Doctor.
class SearchingDoctorScreen extends ConsumerWidget {
  const SearchingDoctorScreen({super.key, required this.caseId});

  /// The AI-prepared case to find a doctor for (comes from screen 11).
  final String caseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final search = ref.watch(doctorSearchProvider(caseId));

    // Side effects such as navigation belong in ref.listen, never in build.
    ref.listen(doctorSearchProvider(caseId), (previous, next) {
      switch (next.value?.status) {
        case EmergencyStatus.accepted:
          context.go(
            Uri(
              path: AppScreen.doctorAccepted.path,
              queryParameters: {'requestId': next.requireValue.id},
            ).toString(),
          );
        case EmergencyStatus.cancelled:
          context.go(AppScreen.home.path);
        default:
          break;
      }
    });

    final request = search.value;
    final searchIsActive = request != null && !request.status.isFinal;

    return PopScope(
      // While a search is live, Back must not silently abandon it.
      canPop: !searchIsActive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && request != null && !request.status.isFinal) {
          _confirmCancel(context, ref, request.id);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.searchTitle),
          automaticallyImplyLeading: !searchIsActive,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: switch (search) {
                      AsyncData(:final value) => _buildStatus(context, ref, value),
                      AsyncError() => _ErrorView(
                          onRetry: () => ref.invalidate(doctorSearchProvider(caseId)),
                        ),
                      _ => _ProgressView(message: l10n.searchConnecting),
                    },
                  ),
                ),
                const SizedBox(height: 16),
                // The ambulance number stays visible during the whole search.
                const EmergencyCallButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatus(BuildContext context, WidgetRef ref, EmergencyRequest request) {
    final l10n = context.l10n;
    return switch (request.status) {
      EmergencyStatus.searching => _ProgressView(
          message: l10n.searchSearching,
          detail: l10n.searchStayOnScreen,
          onCancel: () => _confirmCancel(context, ref, request.id),
        ),
      EmergencyStatus.requestSent => _ProgressView(
          message: l10n.searchRequestSent,
          detail: l10n.searchStayOnScreen,
          onCancel: () => _confirmCancel(context, ref, request.id),
        ),
      EmergencyStatus.timedOut => const _NoDoctorView(),
      // Navigation is already under way (see ref.listen above).
      EmergencyStatus.accepted || EmergencyStatus.cancelled => const _ProgressView(),
    };
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref, String requestId) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cancelSearchTitle),
        content: Text(l10n.cancelSearchBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keepSearching),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.cancelSearchConfirm),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(emergencyRepositoryProvider).cancelRequest(requestId);
    }
  }
}

/// Spinner with an optional status message, detail line and cancel button.
class _ProgressView extends StatelessWidget {
  const _ProgressView({this.message, this.detail, this.onCancel});

  final String? message;
  final String? detail;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = this.message;
    final detail = this.detail;
    final onCancel = this.onCancel;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox.square(
          dimension: 64,
          child: CircularProgressIndicator(strokeWidth: 6),
        ),
        if (message != null) ...[
          const SizedBox(height: 24),
          // liveRegion: screen readers announce every status change.
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
        ],
        if (detail != null) ...[
          const SizedBox(height: 8),
          Text(detail, textAlign: TextAlign.center),
        ],
        if (onCancel != null) ...[
          const SizedBox(height: 32),
          OutlinedButton(onPressed: onCancel, child: Text(context.l10n.cancelSearch)),
        ],
      ],
    );
  }
}

/// Fallback when no doctor accepted in time.
class _NoDoctorView extends StatelessWidget {
  const _NoDoctorView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.local_hospital, size: 64, color: theme.colorScheme.error),
        const SizedBox(height: 24),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.noDoctorTitle,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.noDoctorBody, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        OutlinedButton.icon(
          onPressed: () => context.go(AppScreen.nearbyServices.path),
          icon: const Icon(Icons.map),
          label: Text(l10n.nearbyHospitals),
        ),
      ],
    );
  }
}

/// Shown when the request could not be created or followed.
class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
        const SizedBox(height: 24),
        Text(
          l10n.somethingWentWrong,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        OutlinedButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
      ],
    );
  }
}