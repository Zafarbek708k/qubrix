import Flutter
import Photos
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "QubrixNative") else { return }
    registrar.register(LiquidTabBarFactory(messenger: registrar.messenger()), withId: "qubrix/liquid_tabs")
    let channel = FlutterMethodChannel(name: "qubrix/media", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      if call.method == "settings", let url = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(url, options: [:]) { result($0) }
        return
      }
      guard let png = (call.arguments as? FlutterStandardTypedData)?.data else {
        result(FlutterError(code: "invalid", message: "Expected a PNG", details: nil))
        return
      }
      switch call.method {
      case "copy":
        UIPasteboard.general.setData(png, forPasteboardType: "public.png")
        result(true)
      case "save":
        PHPhotoLibrary.shared().performChanges({
          PHAssetCreationRequest.forAsset().addResource(with: .photo, data: png, options: nil)
        }) { saved, error in
          DispatchQueue.main.async {
            if saved {
              result(true)
            } else {
              result(FlutterError(code: "save", message: error?.localizedDescription, details: nil))
            }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
