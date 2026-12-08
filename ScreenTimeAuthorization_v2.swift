
import Foundation
import Combine
import FamilyControls

@MainActor
final class ScreenTimeAuthorization: ObservableObject {

    // MARK: - 授權狀態

    @Published private(set) var isAuthorized = false
    @Published private(set) var isRequesting = false
    @Published private(set) var statusMessage = "尚未取得 Screen Time 授權"

    // MARK: - 初始化

    init() {
        checkAuthorization()
    }

    // MARK: - 檢查授權

    func checkAuthorization() {
        let status = AuthorizationCenter.shared.authorizationStatus

        switch status {
        case .approved:
            isAuthorized = true
            statusMessage = "已取得 Screen Time 授權"

        case .denied:
            isAuthorized = false
            statusMessage = "使用者尚未授權或已拒絕授權"

        case .notDetermined:
            isAuthorized = false
            statusMessage = "尚未申請授權"

        @unknown default:
            isAuthorized = false
            statusMessage = "未知的授權狀態"
        }
    }

    // MARK: - 申請授權

    func requestAuthorization() async {

        // 避免重複點擊
        guard !isRequesting else {
            return
        }

        isRequesting = true
        statusMessage = "正在申請 Screen Time 授權..."

        defer {
            isRequesting = false
        }

        do {
            try await AuthorizationCenter.shared.requestAuthorization(
                for: FamilyControlsMember.individual
            )

            // 重新確認系統授權狀態
            checkAuthorization()

        } catch {
            // 發生錯誤時重新確認系統狀態
            checkAuthorization()

            if !isAuthorized {
                statusMessage = "授權失敗：\(error.localizedDescription)"
            }
        }
    }
}
