// Run on macOS after flutter test tool/qr_samples_test.dart
import Foundation
import Vision

let folder = URL(fileURLWithPath: "build/qr-samples")
var failed = 0
let files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
  .filter { $0.pathExtension == "png" }
for url in files {
  try autoreleasepool {
    let request = VNDetectBarcodesRequest()
    request.symbologies = [.qr]
    try VNImageRequestHandler(url: url).perform([request])
    let length = Int(url.deletingPathExtension().lastPathComponent.split(separator:"-").last!)!
    let expected = "https://example.org/" + String(repeating: "x", count:length)
    if request.results?.first?.payloadStringValue != expected {
      failed += 1
      print("Failed", url.lastPathComponent)
    }
  }
}
print("Verified \(files.count-failed)/\(files.count) QR codes.")
if failed != 0 || files.isEmpty { exit(1) }
