import UIKit
import Flutter
import GoogleMaps
import flutter_local_notifications
import Firebase
import flutter_downloader // Required for flutter_downloader

@main
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Initialize Google Maps
        GMSServices.provideAPIKey("AIzaSyCHz8A3xojD4i29cCnzD9v148AcfCa5iOE")

        // Initialize Firebase
        FirebaseApp.configure()

        // Notification setup
        if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
            let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
            UNUserNotificationCenter.current().requestAuthorization(options: authOptions, completionHandler: { _, _ in })
        }
        application.registerForRemoteNotifications()

        // Set up flutter_downloader plugin registration for background isolate
        FlutterDownloaderPlugin.setPluginRegistrantCallback(registerPlugins)

        // Register all other plugins
        GeneratedPluginRegistrant.register(with: self)

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}

// Define the registerPlugins function for flutter_downloader
private func registerPlugins(registry: FlutterPluginRegistry) {
    if !registry.hasPlugin("FlutterDownloaderPlugin") {
        FlutterDownloaderPlugin.register(with: registry.registrar(forPlugin: "FlutterDownloaderPlugin")!)
    }
}
