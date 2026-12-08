
import Foundation
import FamilyControls

@MainActor
final class ScreenTimeAuthorization: ObservableObject {

    @Published var isAuthorized = false
    @Published var statusMessage = "尚未取得授權"

    // 檢查授權狀態
    func checkAuthorization() {
        let status = AuthorizationCenter.shared.authorizationStatus

        switch status {
        case .approved:
            isAuthorized = true
            statusMessage = "已取得 Screen Time 授權"

        case .denied:
            isAuthorized = false
            statusMessage = "使用者拒絕授權"

        case .notDetermined:
            isAuthorized = false
            statusMessage = "尚未申請授權"

        @unknown default:
            isAuthorized = false
            statusMessage = "未知授權狀態"
        }
    }

    // 申請個人授權
    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared
                .requestAuthorization(for: .individual)

            checkAuthorization()

        } catch {
            isAuthorized = false
            statusMessage = "授權失敗：\(error.localizedDescription)"
        }
    }
}
