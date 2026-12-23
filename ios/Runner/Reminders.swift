import Flutter
import UIKit
import UserNotifications

/// Notifications for tasks, planned on the phone itself. Dart tells what to plan
/// (see device_reminder_desk.dart). The buttons work without the app being open:
/// what they did is kept here until Dart asks for it.
final class Reminders: NSObject, UNUserNotificationCenterDelegate {
  static let shared = Reminders()

  private static let category = "task"
  private static let doneAction = "done"
  private static let laterAction = "later"
  private static let laterPrefix = "later#"
  private static let doneStore = "dayleaf.reminders.done"
  private static let putOff: TimeInterval = 10 * 60

  private let center = UNUserNotificationCenter.current()
  private var channel: FlutterMethodChannel?
  private var opened: String?

  /// Before the app has finished launching, or a tap that opened it is lost.
  func start() {
    center.delegate = self
    if let report = ProcessInfo.processInfo.environment["REMINDERS_REPORT"] {
      self.report(withTest: report == "test")
    }
  }

  func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "dayleaf/reminders", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      switch call.method {
      case "allow": self.allow(result)
      case "plan": self.plan(call.arguments as? [String: Any] ?? [:], result)
      case "forget": self.forget(call.arguments as? [String] ?? [], result)
      case "takeDone": result(self.takeDone())
      case "takeOpened":
        result(self.opened)
        self.opened = nil
      default: result(FlutterMethodNotImplemented)
      }
    }
    self.channel = channel
  }

  private func allow(_ result: @escaping FlutterResult) {
    center.requestAuthorization(options: [.alert, .sound]) { allowed, _ in
      DispatchQueue.main.async { result(allowed) }
    }
  }

  // MARK: Planning

  private func plan(_ order: [String: Any], _ result: @escaping FlutterResult) {
    center.setNotificationCategories([
      UNNotificationCategory(
        identifier: Self.category,
        actions: [
          UNNotificationAction(
            identifier: Self.doneAction,
            title: order["done"] as? String ?? "Done"),
          UNNotificationAction(
            identifier: Self.laterAction,
            title: order["later"] as? String ?? "Later"),
        ],
        intentIdentifiers: [])
    ])
    let items = order["items"] as? [[String: Any]] ?? []
    center.getNotificationSettings { settings in
      switch settings.authorizationStatus {
      case .notDetermined, .denied:
        // The system turns everything away. Dart plans again once it is allowed.
        DispatchQueue.main.async { result(nil) }
      default: self.replace(with: items, result)
      }
    }
  }

  private func replace(
    with items: [[String: Any]], _ result: @escaping FlutterResult
  ) {
    center.getPendingNotificationRequests { [center] pending in
      // Only what changed is planned anew, as each one copies its picture.
      var old: [String: String] = [:]
      for request in pending
      where !request.identifier.hasPrefix(Self.laterPrefix) {
        old[request.identifier] =
          request.content.userInfo["sign"] as? String ?? ""
      }
      var new: [UNNotificationRequest] = []
      for item in items {
        guard let key = item["key"] as? String,
          let at = item["at"] as? [Int], at.count == 5
        else { continue }
        let title = item["title"] as? String ?? ""
        let body = item["body"] as? String ?? ""
        let picture = item["picture"] as? String
        let sign = "2|\(at)|\(title)|\(body)|\(picture ?? "")"
        if old.removeValue(forKey: key) == sign { continue }
        var info = ["key": key, "sign": sign]
        info["picture"] = picture
        let content = Self.content(title: title, body: body, info: info)
        var when = DateComponents(
          year: at[0], month: at[1], day: at[2], hour: at[3], minute: at[4])
        if Calendar.current.identifier != .gregorian {
          // Or 2026 is a year of the calendar the phone is set to.
          when.calendar = Calendar(identifier: .gregorian)
        }
        new.append(
          UNNotificationRequest(
            identifier: key, content: content,
            trigger: UNCalendarNotificationTrigger(
              dateMatching: when, repeats: false)))
      }
      center.removePendingNotificationRequests(withIdentifiers: Array(old.keys))
      let group = DispatchGroup()
      var trouble: FlutterError?
      for request in new {
        group.enter()
        self.add(request) { error in
          DispatchQueue.main.async {
            if let error {
              trouble = FlutterError(
                code: "plan", message: "\(error)", details: nil)
            }
            group.leave()
          }
        }
      }
      group.notify(queue: .main) { result(trouble) }
    }
  }

  /// A reminder comes without its picture rather than not at all.
  private func add(
    _ request: UNNotificationRequest, then: @escaping (Error?) -> Void
  ) {
    center.add(request) { [center] error in
      guard error != nil, !request.content.attachments.isEmpty,
        let plain = request.content.mutableCopy()
          as? UNMutableNotificationContent
      else { return then(error) }
      plain.attachments = []
      center.add(
        UNNotificationRequest(
          identifier: request.identifier, content: plain,
          trigger: request.trigger),
        withCompletionHandler: then)
    }
  }

  private static func content(
    title: String, body: String, info: [String: String]
  ) -> UNMutableNotificationContent {
    let content = UNMutableNotificationContent()
    content.title = title
    content.body = body
    content.userInfo = info
    content.categoryIdentifier = category
    content.threadIdentifier = category
    content.sound = UNNotificationSound(
      named: UNNotificationSoundName("page.wav"))
    if let picture = info["picture"], let copy = copied(picture),
      let attachment = try? UNNotificationAttachment(identifier: "", url: copy)
    {
      content.attachments = [attachment]
    }
    return content
  }

  /// The system takes the file of a picture away, so it gets one of its own.
  private static func copied(_ path: String) -> URL? {
    let copy = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString + ".png")
    do {
      try FileManager.default.copyItem(at: URL(fileURLWithPath: path), to: copy)
      return copy
    } catch {
      return nil
    }
  }

  private func forget(_ keys: [String], _ result: @escaping FlutterResult) {
    let all = keys + keys.map { Self.laterPrefix + $0 }
    center.removePendingNotificationRequests(withIdentifiers: all)
    center.removeDeliveredNotifications(withIdentifiers: all)
    result(nil)
  }

  // MARK: What the user did

  private func takeDone() -> [String] {
    let store = UserDefaults.standard
    let keys = store.stringArray(forKey: Self.doneStore) ?? []
    if !keys.isEmpty { store.removeObject(forKey: Self.doneStore) }
    return keys
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler:
      @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    // Also while the app is open.
    completionHandler([.banner, .list, .sound])
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let content = response.notification.request.content
    guard let key = content.userInfo["key"] as? String else {
      return completionHandler()
    }
    switch response.actionIdentifier {
    case Self.doneAction:
      let store = UserDefaults.standard
      let keys = store.stringArray(forKey: Self.doneStore) ?? []
      store.set(keys + [key], forKey: Self.doneStore)
      center.removePendingNotificationRequests(
        withIdentifiers: [Self.laterPrefix + key])
      news()
      completionHandler()
    case Self.laterAction:
      let info = content.userInfo as? [String: String] ?? ["key": key]
      let again = Self.content(
        title: content.title, body: content.body, info: info)
      add(
        UNNotificationRequest(
          identifier: Self.laterPrefix + key, content: again,
          trigger: UNTimeIntervalNotificationTrigger(
            timeInterval: Self.putOff, repeats: false))
      ) { _ in DispatchQueue.main.async { completionHandler() } }
    case UNNotificationDefaultActionIdentifier:
      opened = key
      news()
      completionHandler()
    default:
      completionHandler()
    }
  }

  private func news() {
    DispatchQueue.main.async { [weak self] in
      self?.channel?.invokeMethod("news", arguments: nil)
    }
  }

  // MARK: Report

  /// Tells a developer what the phone has planned, and with a test whether a
  /// notification arrives. See the README. What the tasks are is not told.
  private func report(withTest: Bool) {
    func tell(_ line: String) {
      print("reminders: \(line)")
      fflush(stdout)
    }
    let test = "report"
    center.getNotificationSettings { settings in
      tell("allowed \(settings.authorizationStatus.rawValue)")
      tell("alert \(settings.alertSetting.rawValue)")
      tell("lock screen \(settings.lockScreenSetting.rawValue)")
      tell("sound \(settings.soundSetting.rawValue)")
      tell("summary \(settings.scheduledDeliverySetting.rawValue)")
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 6) { [self] in
      if withTest {
        let picture = FileManager.default.urls(
          for: .applicationSupportDirectory, in: .userDomainMask
        ).first?.appendingPathComponent("reminder-leaf-1.png").path
        var info: [String: String] = [:]
        info["picture"] = picture
        let content = Self.content(title: "Dayleaf", body: "🍂", info: info)
        tell("test picture \(content.attachments.count)")
        center.add(
          UNNotificationRequest(
            identifier: test, content: content,
            trigger: UNTimeIntervalNotificationTrigger(
              timeInterval: 5, repeats: false))
        ) { tell("test taken: \($0.map { "\($0)" } ?? "yes")") }
      }
      center.getPendingNotificationRequests { pending in
        for request in pending {
          let next = (request.trigger as? UNCalendarNotificationTrigger)?
            .nextTriggerDate()
          tell(
            "planned \(next.map { "\($0)" } ?? "in seconds"), "
              + "pictures \(request.content.attachments.count)")
        }
        tell("planned in all \(pending.count)")
      }
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 14) { [self] in
      center.getDeliveredNotifications { shown in
        tell("arrived in all \(shown.count)")
        if withTest {
          tell("test arrived \(shown.contains { $0.request.identifier == test })")
        }
        tell("end")
      }
    }
  }
}
