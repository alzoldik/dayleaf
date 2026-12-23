import CoreImage
import Flutter
import UIKit
import Vision

/// Lifts the subject of a photo off its background, on the phone itself.
/// Answers with a PNG and where it was in the photo, nil when nothing stands
/// out, or an error that says why the cutting failed.
enum SubjectCutter {
  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "dayleaf/subject_cutter", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "cutOut",
        let arguments = call.arguments as? [String: Any],
        let photo = arguments["photo"] as? FlutterStandardTypedData
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      var near: CGRect?
      if let sides = arguments["near"] as? [Double], sides.count == 4 {
        near = CGRect(x: sides[0], y: sides[1], width: sides[2], height: sides[3])
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let answer: Any?
        do {
          answer = try cutOut(photo.data, near: near)
        } catch let problem as Problem {
          answer = FlutterError(code: problem.rawValue, message: nil, details: nil)
        } catch {
          let error = error as NSError
          answer = FlutterError(
            code: "cut_failed",
            message: "\(error.domain) \(error.code): \(error.localizedDescription)",
            details: nil)
        }
        DispatchQueue.main.async { result(answer) }
      }
    }
  }

  private enum Problem: String, Error {
    case tooOld = "too_old"
    case badPhoto = "bad_photo"
  }

  /// `near` is where the user aimed, in parts of the photo from its top left.
  static func cutOut(_ data: Data, near: CGRect?) throws -> [String: Any]? {
    guard #available(iOS 17.0, *) else { throw Problem.tooOld }
    guard let photo = upright(data) else { throw Problem.badPhoto }
    guard let first = try lift(from: photo, near: near), !first.isWholePhoto else {
      return nil
    }
    let subject = withoutCard(first, in: photo)
    guard let png = UIImage(cgImage: subject.image).pngData() else {
      throw Problem.badPhoto
    }
    let width = CGFloat(photo.width)
    let height = CGFloat(photo.height)
    return [
      "png": FlutterStandardTypedData(bytes: png),
      "area": [
        Double(subject.area.minX / width), Double(subject.area.minY / height),
        Double(subject.area.width / width), Double(subject.area.height / height),
      ],
    ]
  }

  private struct Subject {
    let image: CGImage
    /// In pixels of the photo it was cut from.
    var area: CGRect
    let pixels: Int
    let isWholePhoto: Bool
    /// The part of the photo's border that it covers.
    let cutOff: Double
  }

  /// A thing on a card or a sheet of paper is often found together with it.
  /// Looked at from so close that the card fills the picture, only the thing
  /// stands out. A thing without a card is found again as it was, or cut off
  /// at the sides, and stays as it is.
  @available(iOS 17.0, *)
  private static func withoutCard(_ first: Subject, in photo: CGImage) -> Subject {
    for inset in [0, 0.05, 0.1] {
      let close = first.area.insetBy(
        dx: first.area.width * inset, dy: first.area.height * inset
      ).integral
      guard close.width > 80, close.height > 80,
        let part = photo.cropping(to: close),
        var found = try? lift(from: part, near: nil)
      else { continue }
      let share = Double(found.pixels) / Double(first.pixels)
      if share > 0.12, share < 0.72, found.cutOff < 0.06 {
        found.area = found.area.offsetBy(dx: close.minX, dy: close.minY)
        return found
      }
    }
    return first
  }

  @available(iOS 17.0, *)
  private static func lift(from photo: CGImage, near: CGRect?) throws -> Subject? {
    let request = VNGenerateForegroundInstanceMaskRequest()
    let handler = VNImageRequestHandler(cgImage: photo)
    try handler.perform([request])
    guard let found = request.results?.first, !found.allInstances.isEmpty else {
      return nil
    }
    let wanted = near.map { aimed(at: $0, in: found) } ?? found.allInstances
    guard !wanted.isEmpty else { return nil }
    let buffer = try found.generateMaskedImage(
      ofInstances: wanted, from: handler, croppedToInstancesExtent: false)
    return subject(in: buffer)
  }

  /// The thing that fills most of the frame, and what else is mostly inside it.
  @available(iOS 17.0, *)
  private static func aimed(
    at frame: CGRect, in found: VNInstanceMaskObservation
  ) -> IndexSet {
    let mask = found.instanceMask
    CVPixelBufferLockBaseAddress(mask, .readOnly)
    defer { CVPixelBufferUnlockBaseAddress(mask, .readOnly) }
    guard let base = CVPixelBufferGetBaseAddress(mask) else { return found.allInstances }
    let width = CVPixelBufferGetWidth(mask)
    let height = CVPixelBufferGetHeight(mask)
    let row = CVPixelBufferGetBytesPerRow(mask)
    let pixels = base.assumingMemoryBound(to: UInt8.self)
    var all = [Int](repeating: 0, count: 256)
    var inside = all
    for y in 0..<height {
      let v = (CGFloat(y) + 0.5) / CGFloat(height)
      for x in 0..<width {
        let label = Int(pixels[y * row + x])
        if label == 0 { continue }
        all[label] += 1
        if frame.contains(CGPoint(x: (CGFloat(x) + 0.5) / CGFloat(width), y: v)) {
          inside[label] += 1
        }
      }
    }
    guard let main = found.allInstances.max(by: { inside[$0] < inside[$1] }),
      inside[main] > 0
    else { return [] }
    return found.allInstances.filteredIndexSet {
      $0 == main || (inside[$0] * 10 > all[$0] * 7 && inside[$0] * 8 > inside[main])
    }
  }

  private static func subject(in buffer: CVPixelBuffer) -> Subject? {
    CVPixelBufferLockBaseAddress(buffer, .readOnly)
    defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
    guard let base = CVPixelBufferGetBaseAddress(buffer) else { return nil }
    let width = CVPixelBufferGetWidth(buffer)
    let height = CVPixelBufferGetHeight(buffer)
    let row = CVPixelBufferGetBytesPerRow(buffer)
    let pixels = base.assumingMemoryBound(to: UInt8.self)
    var (left, top, right, bottom) = (width, height, -1, -1)
    var (count, border) = (0, 0)
    for y in 0..<height {
      for x in 0..<width where pixels[y * row + x * 4 + 3] > 24 {
        left = min(left, x)
        right = max(right, x)
        top = min(top, y)
        bottom = y
        count += 1
        if x == 0 || y == 0 || x == width - 1 || y == height - 1 { border += 1 }
      }
    }
    guard right > left, bottom > top else { return nil }
    let area = CGRect(x: left, y: top, width: right - left + 1, height: bottom - top + 1)
    let all = CIImage(cvPixelBuffer: buffer)
    guard let image = CIContext().createCGImage(all, from: all.extent)?.cropping(to: area)
    else { return nil }
    return Subject(
      image: image, area: area, pixels: count,
      isWholePhoto: count * 100 > width * height * 96,
      cutOff: Double(border) / Double(2 * (width + height)))
  }

  /// Photos from the camera are often stored on their side.
  private static func upright(_ data: Data) -> CGImage? {
    guard let image = UIImage(data: data) else { return nil }
    if image.imageOrientation == .up { return image.cgImage }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
      image.draw(at: .zero)
    }.cgImage
  }
}
