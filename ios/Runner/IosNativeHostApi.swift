import Flutter
import UIKit
import UserNotifications

/// The number in the badge on the app's icon.
///
/// While the app runs, it sets this to the number of unread messages.
/// Between runs, the NotificationService app extension adds to it
/// as notifications arrive.  The two share the count through the
/// app group's UserDefaults, because iOS offers no way to read
/// the badge's current number.
enum AppBadge {
  // This should match ZULIP_APP_GROUP_IDENTIFIER in ios/Flutter/Zulip.xcconfig.
  private static let appGroupIdentifier = "group.com.basecomms.app"

  private static let countKey = "appBadgeCount"

  private static var defaults: UserDefaults? {
    UserDefaults(suiteName: appGroupIdentifier)
  }

  /// Shows the given count on the app's icon, and records it.
  static func set(_ count: Int) {
    // TODO(ios-16): Simplify.  This is the only API for the badge that an
    //   app extension can also use, so before iOS 16 we show no badge at all.
    guard #available(iOS 16.0, *) else { return }
    defaults?.set(count, forKey: countKey)
    UNUserNotificationCenter.current().setBadgeCount(count)
  }

  /// Adds one to the recorded count, and returns the new count.
  ///
  /// Returns nil where `set` does nothing, so that the badge never
  /// shows a number the app wouldn't later correct or clear.
  static func increment() -> Int? {
    guard #available(iOS 16.0, *) else { return nil }
    guard let defaults = defaults else { return nil }
    let count = defaults.integer(forKey: countKey) + 1
    defaults.set(count, forKey: countKey)
    return count
  }
}

public class IosNativeHostApiImpl: IosNativeHostApi {
  func setExcludedFromBackup(filePath: String) throws {
    var resourceValues = URLResourceValues()
    resourceValues.isExcludedFromBackup = true

    var url = URL(fileURLWithPath: filePath, isDirectory: false)
    try url.setResourceValues(resourceValues)
  }

  func setBadgeCount(count: Int64) throws {
    AppBadge.set(Int(count))
  }
}
