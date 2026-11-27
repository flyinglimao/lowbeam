import '../data/native_api.dart';
import '../l10n/l10n.dart';
import '../models/watch_config.dart';
import '../state/app_controller.dart';

/// 查不到流量時顯示給使用者的說明。
class FailureMessage {
  const FailureMessage({
    required this.title,
    required this.body,
    this.needsPermissionPage = false,
  });

  final String title;
  final String body;

  /// 這個問題可以在「權限引導」畫面處理，卡片上會多一個前往的按鈕。
  final bool needsPermissionPage;
}

FailureMessage describeFailure(
  UsageFailure failure,
  WatchConfig config,
  AppLocalizations l10n,
) {
  switch (failure.code) {
    case UsageErrorCode.usageAccess:
      return FailureMessage(
        title: l10n.failUsageAccessTitle,
        body: l10n.failUsageAccessBody,
        needsPermissionPage: true,
      );
    case UsageErrorCode.phonePermission:
      return FailureMessage(
        title: l10n.failPhoneTitle,
        body: l10n.failPhoneBody,
        needsPermissionPage: true,
      );
    case UsageErrorCode.shizukuRequired:
      final detail = switch (failure.shizuku) {
        ShizukuStatus.notInstalled => l10n.failShizukuNotInstalled,
        ShizukuStatus.notRunning => l10n.failShizukuNotRunning,
        ShizukuStatus.noPermission => l10n.failShizukuNoPermission,
        _ => l10n.failShizukuGeneric,
      };
      return FailureMessage(
        title: l10n.failShizukuTitle,
        body: l10n.failShizukuBody(detail),
        needsPermissionPage: true,
      );
    case UsageErrorCode.simMissing:
      if (failure.detail == kSavedSimDeleted) {
        return FailureMessage(
          title: l10n.failSimDeletedTitle,
          body: l10n.failSimDeletedBody,
        );
      }
      final label = config.sim.label ?? 'SIM';
      return FailureMessage(
        title: l10n.failSimMissingTitle,
        body: l10n.failSimMissingBody(label),
      );
    case UsageErrorCode.simIdUnavailable:
      final detail = failure.detail;
      return FailureMessage(
        title: l10n.failSimIdTitle,
        body: l10n.failSimIdBody(
          detail == null ? '' : l10n.failSimIdReason(detail),
        ),
        needsPermissionPage: true,
      );
    case UsageErrorCode.queryFailed:
      final detail = failure.detail;
      return FailureMessage(
        title: l10n.failQueryTitle,
        body: detail == null || detail.isEmpty ? l10n.failQueryEmpty : detail,
      );
  }
}
