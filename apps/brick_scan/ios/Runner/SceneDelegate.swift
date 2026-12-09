import Flutter
import ImageIO
import UIKit

class SceneDelegate: FlutterSceneDelegate {

}

final class IncomingFiles: NSObject, FlutterSceneLifeCycleDelegate {
  private enum Kind {
    case picture
    case pdf
  }

  private static let channelName = "dev.brick.brick_scan/incoming"
  private static let unreadable = "unreadable"
  private static let unsupported = "unsupported"
  private static let tooLarge = "too_large"
  private static let tooMany = "too_many"
  private static let maxPdfBytes = 200 * 1024 * 1024
  private static let maxPictureBytes = 50_000_000
  private static let maxPictures = 200
  private static let maxPictureSide = 6000
  private static let bufferBytes = 64 * 1024
  private static let headBytes = 1024
  private static let jpegQuality = 0.92
  private static let jpeg = Data([0xFF, 0xD8, 0xFF])
  private static let png = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
  private static let pdf = Data([0x25, 0x50, 0x44, 0x46, 0x2D])

  private let worker = DispatchQueue(label: "dev.brick.brick_scan.incoming")
  private var waiting: [[String: Any]] = []
  private var channel: FlutterMethodChannel?

  private var root: URL {
    FileManager.default.temporaryDirectory.appendingPathComponent("incoming", isDirectory: true)
  }

  func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "take":
        result(self?.take())
      case "discard":
        self?.discard(call.arguments as? String)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    self.channel = channel
  }

  func sweep() {
    let root = self.root
    worker.async { try? FileManager.default.removeItem(at: root) }
  }

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    guard let contexts = connectionOptions?.urlContexts else { return false }
    return accept(contexts.map(\.url))
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    return accept(URLContexts.map(\.url))
  }

  private func accept(_ urls: [URL]) -> Bool {
    let files = urls.filter(\.isFileURL).sorted { $0.lastPathComponent < $1.lastPathComponent }
    if files.isEmpty { return false }
    let id = UUID().uuidString.lowercased()
    let directory = root.appendingPathComponent(id, isDirectory: true)
    worker.async {
      let items: [[String: Any]]
      if files.count > Self.maxPictures {
        files.forEach(self.removeFromInbox)
        items = [["refused": Self.tooMany]]
      } else {
        items = files.enumerated().map { index, url in self.receive(url, into: directory, index: index) }
      }
      DispatchQueue.main.async {
        self.waiting.append(["id": id, "items": items])
        self.channel?.invokeMethod("arrived", arguments: nil)
      }
    }
    return true
  }

  private func take() -> [String: Any]? {
    return waiting.isEmpty ? nil : waiting.removeFirst()
  }

  private func discard(_ id: String?) {
    guard let id, UUID(uuidString: id) != nil else { return }
    let directory = root.appendingPathComponent(id, isDirectory: true)
    worker.async { try? FileManager.default.removeItem(at: directory) }
  }

  private func receive(_ url: URL, into directory: URL, index: Int) -> [String: Any] {
    let scoped = url.startAccessingSecurityScopedResource()
    defer {
      if scoped { url.stopAccessingSecurityScopedResource() }
      removeFromInbox(url)
    }
    let target = directory.appendingPathComponent(String(index))
    guard (try? url.resourceValues(forKeys: [.isRegularFileKey]))?.isRegularFile == true else {
      return ["refused": Self.unreadable]
    }
    do {
      try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
      guard try copy(url, to: target) else { return refused(Self.tooLarge, deleting: target) }
      return try sorted(target, name: url.lastPathComponent)
    } catch {
      return refused(Self.unreadable, deleting: target)
    }
  }

  private func copy(_ source: URL, to target: URL) throws -> Bool {
    guard FileManager.default.createFile(atPath: target.path, contents: nil) else {
      throw CocoaError(.fileWriteUnknown)
    }
    let input = try FileHandle(forReadingFrom: source)
    defer { try? input.close() }
    let output = try FileHandle(forWritingTo: target)
    defer { try? output.close() }
    var total = 0
    while let chunk = try input.read(upToCount: Self.bufferBytes), !chunk.isEmpty {
      total += chunk.count
      if total > Self.maxPdfBytes { return false }
      try output.write(contentsOf: chunk)
    }
    return true
  }

  private func sorted(_ target: URL, name: String) throws -> [String: Any] {
    let size = try target.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
    switch try kind(of: target) {
    case .pdf:
      return kept(target, name: name)
    case .picture:
      return size > Self.maxPictureBytes ? refused(Self.tooLarge, deleting: target) : kept(target, name: name)
    case nil:
      guard size <= Self.maxPictureBytes, let redrawn = redrawn(target) else {
        return refused(Self.unsupported, deleting: target)
      }
      return kept(redrawn, name: name)
    }
  }

  private func kind(of file: URL) throws -> Kind? {
    let handle = try FileHandle(forReadingFrom: file)
    defer { try? handle.close() }
    let head = try handle.read(upToCount: Self.headBytes) ?? Data()
    if head.starts(with: Self.jpeg) || head.starts(with: Self.png) { return .picture }
    return head.range(of: Self.pdf) == nil ? nil : .pdf
  }

  private func redrawn(_ source: URL) -> URL? {
    defer { try? FileManager.default.removeItem(at: source) }
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: Self.maxPictureSide,
    ]
    guard
      let image = CGImageSourceCreateWithURL(source as CFURL, nil),
      CGImageSourceGetCount(image) > 0,
      let picture = CGImageSourceCreateThumbnailAtIndex(image, 0, options as CFDictionary)
    else { return nil }
    let target = source.appendingPathExtension("jpg")
    let quality: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: Self.jpegQuality]
    guard
      let destination = CGImageDestinationCreateWithURL(
        target as CFURL, "public.jpeg" as CFString, 1, nil)
    else { return nil }
    CGImageDestinationAddImage(destination, picture, quality as CFDictionary)
    guard CGImageDestinationFinalize(destination) else {
      try? FileManager.default.removeItem(at: target)
      return nil
    }
    return target
  }

  private func removeFromInbox(_ url: URL) {
    guard
      let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    else { return }
    let inbox = documents.appendingPathComponent("Inbox", isDirectory: true).resolvingSymlinksInPath().path
    if url.resolvingSymlinksInPath().path.hasPrefix(inbox + "/") {
      try? FileManager.default.removeItem(at: url)
    }
  }

  private func kept(_ file: URL, name: String) -> [String: Any] {
    return ["path": file.path, "name": name]
  }

  private func refused(_ reason: String, deleting file: URL) -> [String: Any] {
    try? FileManager.default.removeItem(at: file)
    return ["refused": reason]
  }
}
