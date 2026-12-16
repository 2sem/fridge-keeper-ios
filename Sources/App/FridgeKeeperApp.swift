import Presentation
import SwiftUI
import UserNotifications

@main
struct FridgeKeeperApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var model = AppContainer.makeAppViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            if let model {
                RootView()
                    .environment(model)
            } else {
                StorageUnavailableView()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { model?.refresh() }
        }
    }
}

/// 앱을 보고 있을 때도 소비기한 알림을 배너로 보여줘요.
final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
