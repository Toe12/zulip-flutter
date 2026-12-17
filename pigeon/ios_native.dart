import 'package:pigeon/pigeon.dart';

// To rebuild this pigeon's output after editing this file,
// run `tools/check pigeon --fix`.
@ConfigurePigeon(PigeonOptions(
  dartOut: 'lib/host/ios_native.g.dart',
  swiftOut: 'ios/Runner/IosNative.g.swift',
  swiftOptions: SwiftOptions(includeErrorClass: false),
))

@HostApi()
abstract class IosNativeHostApi {
  /// Sets UrlResourceValues.isExcludedFromBackup for the given file path.
  ///
  /// The file at this path must already exist,
  /// and be a regular file (not a directory).
  ///
  /// See doc:
  ///   https://developer.apple.com/documentation/foundation/urlresourcevalues/isexcludedfrombackup
  ///   https://developer.apple.com/documentation/foundation/optimizing-your-app-s-data-for-icloud-backup
  void setExcludedFromBackup(String filePath);

  /// Sets the number shown in the badge on the app's icon.
  ///
  /// A count of zero removes the badge.
  ///
  /// The count is also recorded where the NotificationService app extension
  /// can read it, so that it can add to the count when a notification
  /// arrives while the app isn't running.
  ///
  /// See doc:
  ///   https://developer.apple.com/documentation/usernotifications/unusernotificationcenter/setbadgecount(_:withcompletionhandler:)
  void setBadgeCount(int count);
}
