import UIKit
import FirebaseCore

final class FirebaseAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }

#if DEBUG
        if let options = FirebaseApp.app()?.options {
            print("Firebase configured for project: \(options.projectID ?? "unknown")")
        } else {
            assertionFailure("Firebase failed to configure. Check GoogleService-Info.plist and package wiring.")
        }
#endif

        return true
    }
}
