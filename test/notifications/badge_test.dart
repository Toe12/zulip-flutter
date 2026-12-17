import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zulip/api/model/events.dart';
import 'package:zulip/api/model/model.dart';
import 'package:zulip/model/actions.dart';
import 'package:zulip/model/store.dart';
import 'package:zulip/notifications/badge.dart';

import '../example_data.dart' as eg;
import '../model/binding.dart';
import '../model/test_store.dart';

void main() {
  TestZulipBinding.ensureInitialized();

  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  late PerAccountStore store;

  Message unreadDm() =>
    eg.dmMessage(from: eg.otherUser, to: [eg.selfUser], flags: []);

  /// Set up an account with the given number of unread messages.
  Future<void> prepareAccount({required int unreadCount}) async {
    addTearDown(testBinding.reset);
    addTearDown(AppIconBadgeService.debugReset);
    await testBinding.globalStore.add(eg.selfAccount, eg.initialSnapshot());
    store = await testBinding.globalStore.perAccount(eg.selfAccount.id);
    await store.addUser(eg.otherUser);
    await store.addMessages([for (int i = 0; i < unreadCount; i++) unreadDm()]);
  }

  Future<void> markRead(Iterable<Message> messages) async {
    await store.handleEvent(UpdateMessageFlagsAddEvent(
      id: 1,
      flag: MessageFlag.read,
      all: false,
      messages: messages.map((message) => message.id).toList(),
    ));
  }

  List<int> takeCalls() => testBinding.takeSetAppIconBadgeCountCalls();

  testWidgets('set badge to unread count on start', (tester) async {
    await prepareAccount(unreadCount: 3);
    await AppIconBadgeService.instance.start();
    check(takeCalls()).deepEquals([3]);
  }, variant: ios);

  testWidgets('update badge as messages arrive and are read', (tester) async {
    await prepareAccount(unreadCount: 1);
    await AppIconBadgeService.instance.start();
    check(takeCalls()).deepEquals([1]);

    final messages = [unreadDm(), unreadDm()];
    await store.addMessage(messages[0]);
    check(takeCalls()).deepEquals([2]);
    await store.addMessage(messages[1]);
    check(takeCalls()).deepEquals([3]);

    await markRead(messages);
    check(takeCalls()).deepEquals([1]);
  }, variant: ios);

  testWidgets('remove badge when everything is read', (tester) async {
    await prepareAccount(unreadCount: 0);
    final message = unreadDm();
    await store.addMessage(message);
    await AppIconBadgeService.instance.start();
    check(takeCalls()).deepEquals([1]);

    await markRead([message]);
    check(takeCalls()).deepEquals([0]);
  }, variant: ios);

  testWidgets('no update when unread count is unchanged', (tester) async {
    await prepareAccount(unreadCount: 2);
    await AppIconBadgeService.instance.start();
    check(takeCalls()).deepEquals([2]);

    await store.addMessage(eg.dmMessage(
      from: eg.otherUser, to: [eg.selfUser], flags: [MessageFlag.read]));
    check(takeCalls()).isEmpty();
  }, variant: ios);

  testWidgets('leave badge alone until account data is loaded', (tester) async {
    addTearDown(testBinding.reset);
    addTearDown(AppIconBadgeService.debugReset);
    await testBinding.globalStore.add(eg.selfAccount, eg.initialSnapshot());
    await AppIconBadgeService.instance.start();
    check(takeCalls()).isEmpty();

    await testBinding.globalStore.perAccount(eg.selfAccount.id);
    check(takeCalls()).deepEquals([0]);
  }, variant: ios);

  testWidgets('remove badge when logged out', (tester) async {
    await prepareAccount(unreadCount: 2);
    await AppIconBadgeService.instance.start();
    check(takeCalls()).deepEquals([2]);

    final future = logOutAccount(testBinding.globalStore, eg.selfAccount.id);
    await tester.pump(TestGlobalStore.removeAccountDuration);
    await future;
    check(takeCalls()).deepEquals([0]);
  }, variant: ios);

  testWidgets('set badge again when app is hidden or shown', (tester) async {
    await prepareAccount(unreadCount: 2);
    await AppIconBadgeService.instance.start();
    check(takeCalls()).deepEquals([2]);

    addTearDown(() => tester.binding
      .handleAppLifecycleStateChanged(AppLifecycleState.resumed));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    check(takeCalls()).deepEquals([2]);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    check(takeCalls()).deepEquals([2]);
  }, variant: ios);

  testWidgets('no badge calls on Android', (tester) async {
    await prepareAccount(unreadCount: 2);
    await AppIconBadgeService.instance.start();
    await store.addMessage(unreadDm());
    check(takeCalls()).isEmpty();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
