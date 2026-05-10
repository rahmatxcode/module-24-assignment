import UIKit
import Flutter
import GoogleMaps // 1. Import this

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) {
    GMSServices.provideAPIKey("AIzaSyCfd1rNMl6EXZtpMR4N7f8U10rlxhpn0bo") // 2. Add this line
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}