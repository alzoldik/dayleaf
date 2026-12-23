import AVFoundation
import CoreImage
import Flutter
import UIKit

/// The camera as a Flutter texture. A photo is the frame that is on screen, so
/// the user gets exactly what they saw.
final class LiveCamera: NSObject, FlutterTexture,
  AVCaptureVideoDataOutputSampleBufferDelegate
{
  private static var shared: LiveCamera?

  static func register(with registrar: FlutterPluginRegistrar) {
    let camera = LiveCamera(textures: registrar.textures())
    shared = camera
    let channel = FlutterMethodChannel(
      name: "dayleaf/camera", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [weak camera] call, result in
      switch call.method {
      case "open": camera?.open(front: call.arguments as? Bool ?? false, result)
      case "turn": camera?.turn(result)
      case "take": camera?.take(result)
      case "close": camera?.close(result)
      default: result(FlutterMethodNotImplemented)
      }
    }
  }

  private let textures: FlutterTextureRegistry
  private let session = AVCaptureSession()
  private let output = AVCaptureVideoDataOutput()
  /// Everything that touches the session happens here, one after the other.
  private let work = DispatchQueue(label: "dayleaf.camera")
  private let frames = DispatchQueue(label: "dayleaf.camera.frames")
  private let lock = NSLock()
  private var latest: CVPixelBuffer?
  private var texture: Int64 = 0

  private init(textures: FlutterTextureRegistry) {
    self.textures = textures
    super.init()
    texture = textures.register(self)
    output.videoSettings = [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
    ]
    output.alwaysDiscardsLateVideoFrames = true
    output.setSampleBufferDelegate(self, queue: frames)
  }

  private func open(front: Bool, _ result: @escaping FlutterResult) {
    AVCaptureDevice.requestAccess(for: .video) { allowed in
      DispatchQueue.main.async {
        guard allowed else {
          result(FlutterError(code: "denied", message: nil, details: nil))
          return
        }
        let side = self.side
        self.work.async {
          let opened = self.start(front: front, side: side)
          DispatchQueue.main.async {
            result(
              opened
                ? self.view(side) : FlutterError(code: "no_camera", message: nil, details: nil))
          }
        }
      }
    }
  }

  private func start(front: Bool, side: UIInterfaceOrientation) -> Bool {
    guard let device = Self.device(front: front),
      let input = try? AVCaptureDeviceInput(device: device)
    else { return false }
    forgetFrame()
    session.beginConfiguration()
    session.inputs.forEach(session.removeInput)
    session.sessionPreset = .high
    guard session.canAddInput(input) else {
      session.commitConfiguration()
      return false
    }
    session.addInput(input)
    if session.canSetSessionPreset(.hd1920x1080) { session.sessionPreset = .hd1920x1080 }
    if session.outputs.isEmpty {
      guard session.canAddOutput(output) else {
        session.commitConfiguration()
        return false
      }
      session.addOutput(output)
    }
    aim(side)
    session.commitConfiguration()
    if (try? device.lockForConfiguration()) != nil {
      if device.isFocusModeSupported(.continuousAutoFocus) {
        device.focusMode = .continuousAutoFocus
      }
      // Cameras that work as one start very wide. This is the usual view, and
      // the phone still changes to the close-up lens by itself.
      if let usual = device.virtualDeviceSwitchOverVideoZoomFactors.first {
        device.videoZoomFactor = min(
          CGFloat(usual.doubleValue), device.activeFormat.videoMaxZoomFactor)
      }
      device.unlockForConfiguration()
    }
    if !session.isRunning { session.startRunning() }
    return session.isRunning
  }

  private static func device(front: Bool) -> AVCaptureDevice? {
    if front {
      return AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
    }
    return AVCaptureDevice.DiscoverySession(
      deviceTypes: [.builtInTripleCamera, .builtInDualWideCamera, .builtInWideAngleCamera],
      mediaType: .video, position: .back
    ).devices.first
  }

  private func turn(_ result: @escaping FlutterResult) {
    let side = side
    work.async {
      self.aim(side)
      DispatchQueue.main.async { result(self.view(side)) }
    }
  }

  private func aim(_ side: UIInterfaceOrientation) {
    guard let connection = output.connection(with: .video) else { return }
    let isFront = (session.inputs.first as? AVCaptureDeviceInput)?.device.position == .front
    if #available(iOS 17.0, *) {
      let angle: CGFloat =
        switch side {
        case .landscapeRight: isFront ? 180 : 0
        case .landscapeLeft: isFront ? 0 : 180
        case .portraitUpsideDown: 270
        default: 90
        }
      if connection.isVideoRotationAngleSupported(angle) {
        connection.videoRotationAngle = angle
      }
    } else if connection.isVideoOrientationSupported {
      connection.videoOrientation =
        switch side {
        case .landscapeRight: .landscapeRight
        case .landscapeLeft: .landscapeLeft
        case .portraitUpsideDown: .portraitUpsideDown
        default: .portrait
        }
    }
    if connection.isVideoMirroringSupported {
      connection.automaticallyAdjustsVideoMirroring = false
      connection.isVideoMirrored = isFront
    }
  }

  /// Call on the main thread.
  private var side: UIInterfaceOrientation {
    UIApplication.shared.connectedScenes
      .compactMap { ($0 as? UIWindowScene)?.interfaceOrientation }.first ?? .portrait
  }

  private func view(_ side: UIInterfaceOrientation) -> [String: Any] {
    let isWide = side.isLandscape
    return [
      "texture": texture, "width": isWide ? 1920.0 : 1080.0,
      "height": isWide ? 1080.0 : 1920.0,
    ]
  }

  private func take(_ result: @escaping FlutterResult) {
    lock.lock()
    let frame = latest
    lock.unlock()
    guard let frame else {
      result(FlutterError(code: "not_ready", message: nil, details: nil))
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let picture = CIImage(cvPixelBuffer: frame)
      let jpeg = CIContext().createCGImage(picture, from: picture.extent)
        .flatMap { UIImage(cgImage: $0).jpegData(compressionQuality: 0.95) }
      DispatchQueue.main.async {
        result(
          jpeg.map { FlutterStandardTypedData(bytes: $0) }
            ?? FlutterError(code: "not_ready", message: nil, details: nil))
      }
    }
  }

  private func close(_ result: @escaping FlutterResult) {
    work.async {
      if self.session.isRunning { self.session.stopRunning() }
      self.forgetFrame()
      DispatchQueue.main.async { result(nil) }
    }
  }

  private func forgetFrame() {
    lock.lock()
    latest = nil
    lock.unlock()
  }

  func captureOutput(
    _ output: AVCaptureOutput, didOutput sample: CMSampleBuffer,
    from connection: AVCaptureConnection
  ) {
    guard let frame = CMSampleBufferGetImageBuffer(sample) else { return }
    lock.lock()
    latest = frame
    lock.unlock()
    DispatchQueue.main.async { self.textures.textureFrameAvailable(self.texture) }
  }

  func copyPixelBuffer() -> Unmanaged<CVPixelBuffer>? {
    lock.lock()
    defer { lock.unlock() }
    return latest.map { Unmanaged.passRetained($0) }
  }
}
