import Flutter
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let backupFiles = BackupFiles()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      backupFiles.register(on: controller)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

private final class BackupFiles: NSObject, UIDocumentPickerDelegate {
  private nonisolated static let maxBytes = 25 * 1024 * 1024
  private var pending: FlutterResult?
  private var exportDirectory: URL?

  func register(on controller: FlutterViewController) {
    let channel = FlutterMethodChannel(
      name: "endless_bag/backup_files",
      binaryMessenger: controller.binaryMessenger
    )
    channel.setMethodCallHandler { [weak self, weak controller] call, result in
      guard let self = self, let controller = controller else {
        result(FlutterError(code: "picker_unavailable", message: nil, details: nil))
        return
      }
      self.handle(call, result: result, controller: controller)
    }
  }

  private func handle(
    _ call: FlutterMethodCall,
    result: @escaping FlutterResult,
    controller: FlutterViewController
  ) {
    guard call.method == "save" || call.method == "saveCsv" || call.method == "open" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard pending == nil, controller.presentedViewController == nil else {
      result(FlutterError(code: "busy", message: nil, details: nil))
      return
    }

    pending = result
    if call.method == "open" {
      let picker: UIDocumentPickerViewController
      if #available(iOS 14.0, *) {
        picker = UIDocumentPickerViewController(forOpeningContentTypes: [.json])
      } else {
        picker = UIDocumentPickerViewController(documentTypes: ["public.json"], in: .open)
      }
      present(picker, on: controller)
      return
    }

    guard let arguments = call.arguments as? [String: Any],
          let bytes = arguments["bytes"] as? FlutterStandardTypedData,
          bytes.data.count <= Self.maxBytes else {
      finish(FlutterError(code: "invalid_backup", message: nil, details: nil))
      return
    }
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    let filename = call.method == "saveCsv"
      ? "endless-bag-transactions.csv"
      : "endless-bag-backup.json"
    let file = directory.appendingPathComponent(filename)
    DispatchQueue.global(qos: .userInitiated).async {
      do {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        try bytes.data.write(to: file, options: [.atomic, .completeFileProtection])
        DispatchQueue.main.async {
          self.exportDirectory = directory
          let picker: UIDocumentPickerViewController
          if #available(iOS 14.0, *) {
            picker = UIDocumentPickerViewController(forExporting: [file], asCopy: true)
          } else {
            picker = UIDocumentPickerViewController(url: file, in: .exportToService)
          }
          self.present(picker, on: controller)
        }
      } catch {
        try? FileManager.default.removeItem(at: directory)
        DispatchQueue.main.async {
          self.finish(FlutterError(code: "file_unavailable", message: nil, details: nil))
        }
      }
    }
  }

  private func present(_ picker: UIDocumentPickerViewController, on controller: UIViewController) {
    picker.delegate = self
    controller.present(picker, animated: true)
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    finish(nil)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard let url = urls.first, pending != nil else {
      finish(nil)
      return
    }
    if exportDirectory != nil {
      finish(true)
      return
    }

    let scoped = url.startAccessingSecurityScopedResource()
    DispatchQueue.global(qos: .userInitiated).async {
      defer { if scoped { url.stopAccessingSecurityScopedResource() } }
      var coordinationError: NSError?
      var reply: Any = FlutterError(code: "file_unavailable", message: nil, details: nil)
      NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &coordinationError) {
        coordinatedURL in
        reply = Self.read(coordinatedURL)
      }
      let finalReply = reply
      DispatchQueue.main.async { self.finish(finalReply) }
    }
  }

  private nonisolated static func read(_ url: URL) -> Any {
    let unavailable = FlutterError(code: "file_unavailable", message: nil, details: nil)
    guard let input = InputStream(url: url) else { return unavailable }
    input.open()
    defer { input.close() }

    var buffer = [UInt8](repeating: 0, count: 8192)
    var bytes = Data()
    while true {
      let count = input.read(&buffer, maxLength: buffer.count)
      guard count >= 0 else { return unavailable }
      if count == 0 { return FlutterStandardTypedData(bytes: bytes) }
      if bytes.count + count > maxBytes {
        return FlutterError(code: "invalid_backup", message: nil, details: nil)
      }
      bytes.append(contentsOf: buffer.prefix(count))
    }
  }

  private func finish(_ value: Any?) {
    guard let result = pending else { return }
    pending = nil
    if let directory = exportDirectory {
      try? FileManager.default.removeItem(at: directory)
      exportDirectory = nil
    }
    result(value)
  }
}
