import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../log.dart';
import '../model/binding.dart';
import '../model/store.dart';

/// Keeps the badge on the app's icon showing the number of unread messages.
///
/// This acts only on iOS.  Android has no API for an app to set that number;
/// there the launcher draws any badge itself, from the app's notifications.
///
/// The number is the total across the accounts whose data is loaded,
/// counting the same messages as the inbox does.
///
/// While the app isn't running, the NotificationService app extension
/// adds to the badge as notifications arrive; see `AppBadge` in the iOS code.
/// The numbers that produces are an approximation, so this service
/// sets the badge again each time the app is hidden or shown.
class AppIconBadgeService with WidgetsBindingObserver {
  static AppIconBadgeService get instance => (_instance ??= AppIconBadgeService._());
  static AppIconBadgeService? _instance;

  AppIconBadgeService._();

  /// Reset the state of the [AppIconBadgeService], for testing.
  static void debugReset() {
    _instance?._stop();
    _instance = null;
  }

  GlobalStore? _globalStore;

  /// The per-account stores this service is listening to, by account ID.
  final Map<int, PerAccountStore> _stores = {};

  /// The count last passed to [ZulipBinding.setAppIconBadgeCount], if any.
  int? _lastCount;

  Future<void> start() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;

    final globalStore = await ZulipBinding.instance.getGlobalStore();
    _globalStore = globalStore;
    globalStore.addListener(_handleGlobalStoreChanged);
    WidgetsBinding.instance.addObserver(this);
    _handleGlobalStoreChanged();
  }

  void _stop() {
    WidgetsBinding.instance.removeObserver(this);
    _globalStore?.removeListener(_handleGlobalStoreChanged);
    _globalStore = null;
    for (final store in _stores.values) {
      _unlisten(store);
    }
    _stores.clear();
  }

  void _listen(PerAccountStore store) {
    // The store notifies for changes in what's muted, which affect the count;
    // its [Unreads] notifies separately for changes in what's unread.
    store.addListener(_update);
    store.unreads.addListener(_update);
  }

  void _unlisten(PerAccountStore store) {
    store.removeListener(_update);
    store.unreads.removeListener(_update);
  }

  void _handleGlobalStoreChanged() {
    final globalStore = _globalStore!;
    final accountIds = globalStore.accountIds.toSet();
    for (final accountId in {..._stores.keys, ...accountIds}) {
      final store = accountIds.contains(accountId)
        ? globalStore.perAccountSync(accountId) : null;
      final oldStore = _stores[accountId];
      if (identical(store, oldStore)) continue;

      if (oldStore != null) _unlisten(oldStore);
      if (store != null) {
        _listen(store);
        _stores[accountId] = store;
      } else {
        _stores.remove(accountId);
      }
    }
    _update();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The badge may have been changed since we last set it; see the class doc.
    _update(force: true);
  }

  void _update({bool force = false}) {
    if (_stores.isEmpty && _globalStore!.accounts.isNotEmpty) {
      // No account's data is loaded, so the count isn't known.
      // Leave the badge as it is, rather than clear it.
      return;
    }

    int count = 0;
    for (final store in _stores.values) {
      count += store.unreads.countInCombinedFeedNarrow();
    }
    if (count == _lastCount && !force) return;
    _lastCount = count;
    unawaited(_setBadgeCount(count));
  }

  Future<void> _setBadgeCount(int count) async {
    try {
      await ZulipBinding.instance.setAppIconBadgeCount(count);
    } catch (e) {
      // A missing badge number isn't worth bothering the user about.
      assert(debugLog('failed to set app icon badge: $e'));
    }
  }
}
