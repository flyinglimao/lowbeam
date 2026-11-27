import '../data/native_api.dart';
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

FailureMessage describeFailure(UsageFailure failure, WatchConfig config) {
  switch (failure.code) {
    case UsageErrorCode.usageAccess:
      return const FailureMessage(
        title: '尚未允許存取使用情況',
        body: '需要先在系統設定中允許本 App 查看使用情況，才讀得到流量。',
        needsPermissionPage: true,
      );
    case UsageErrorCode.phonePermission:
      return const FailureMessage(
        title: '尚未允許電話權限',
        body: '需要「電話」權限才能辨識目前插著的 SIM。',
        needsPermissionPage: true,
      );
    case UsageErrorCode.shizukuRequired:
      final detail = switch (failure.shizuku) {
        ShizukuStatus.notInstalled => '手機上還沒有安裝 Shizuku。',
        ShizukuStatus.notRunning => 'Shizuku 目前沒有在執行，請先啟動它。',
        ShizukuStatus.noPermission => '請在 Shizuku 裡允許本 App。',
        _ => '請確認 Shizuku 已啟動並授權本 App。',
      };
      return FailureMessage(
        title: '需要 Shizuku',
        body: '要分開計算單一張 SIM 的流量，需要 Shizuku。$detail',
        needsPermissionPage: true,
      );
    case UsageErrorCode.simMissing:
      if (failure.detail == kSavedSimDeleted) {
        return const FailureMessage(
          title: '這張 SIM 已被刪除',
          body: '這組設定使用的 SIM 已經從「已儲存的 SIM」刪掉了。編輯這組設定，重新選一張。',
        );
      }
      final label = config.sim.label ?? 'SIM';
      return FailureMessage(
        title: '找不到這張 SIM',
        body:
            '目前沒有插著「$label」。可能已經拔出或更換，'
            '可以編輯這組設定改選別張卡。',
      );
    case UsageErrorCode.simIdUnavailable:
      return FailureMessage(
        title: '讀不到這張 SIM 的資料',
        body:
            '請確認 Shizuku 運作正常後再重新整理。'
            '${failure.detail == null ? '' : '\n原因：${failure.detail}'}',
        needsPermissionPage: true,
      );
    case UsageErrorCode.queryFailed:
      final detail = failure.detail;
      return FailureMessage(
        title: '查詢失敗',
        body: detail == null || detail.isEmpty ? '系統沒有回傳流量資料。' : detail,
      );
  }
}
