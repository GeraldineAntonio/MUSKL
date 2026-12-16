import Flutter
import UIKit
import AVFoundation
import CoreLocation

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, CLLocationManagerDelegate {
  private let locationManager = CLLocationManager()
  private var pendingLocationPermissionResult: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let permissions = FlutterMethodChannel(
      name: "mx.muskl.muskl/permissions",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    permissions.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(FlutterError(code: "APP_UNAVAILABLE", message: "La app no está disponible.", details: nil))
        return
      }
      switch call.method {
      case "isFreshInstall":
        let key = "mx.muskl.muskl.hasLaunched"
        let isFresh = !UserDefaults.standard.bool(forKey: key)
        UserDefaults.standard.set(true, forKey: key)
        result(isFresh)
      case "isCameraPermissionGranted":
        result(AVCaptureDevice.authorizationStatus(for: .video) == .authorized)
      case "requestCameraPermission":
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        if status == .authorized {
          result(true)
        } else if status == .notDetermined {
          AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async { result(granted) }
          }
        } else {
          result(false)
        }
      case "isLocationPermissionGranted":
        result(self.isLocationPermissionGranted)
      case "requestLocationPermission":
        self.requestLocationPermission(result: result)
      case "openAppSettings":
        guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else {
          result(false)
          return
        }
        UIApplication.shared.open(settingsURL) { opened in result(opened) }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private var isLocationPermissionGranted: Bool {
    switch locationManager.authorizationStatus {
    case .authorizedAlways, .authorizedWhenInUse:
      return true
    default:
      return false
    }
  }

  private func requestLocationPermission(result: @escaping FlutterResult) {
    if isLocationPermissionGranted {
      result(true)
      return
    }
    switch locationManager.authorizationStatus {
    case .notDetermined:
      pendingLocationPermissionResult = result
      locationManager.delegate = self
      locationManager.requestWhenInUseAuthorization()
    default:
      result(false)
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    guard let result = pendingLocationPermissionResult,
          manager.authorizationStatus != .notDetermined else { return }
    pendingLocationPermissionResult = nil
    result(isLocationPermissionGranted)
  }
}
