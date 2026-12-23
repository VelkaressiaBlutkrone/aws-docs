import 'dart:async';

import 'package:aws_docs/data/cloud/auth_service.dart';
import 'package:aws_docs/data/cloud/auth_user.dart';
import 'package:aws_docs/data/cloud/cloud_store.dart';
import 'package:aws_docs/data/cloud/sync_controller.dart';
import 'package:aws_docs/data/cloud/sync_meta.dart';
import 'package:aws_docs/data/viewed_docs_store.dart';
import 'package:flutter_test/flutter_test.dart';

// 첫 요청만 멈춘다. 삭제가 같은 컬렉션을 다시 읽을 때는 통과시킨다.
class _DelayedCloud extends FakeCloudStore {
  final captured = Completer<void>();
  final release = Completer<void>();
  String? holdRead;
  bool holdWrite = false;

  @override
  Future<Map<String, Map<String, dynamic>>> loadCollection(
    String uid,
    String collection,
  ) async {
    final copy = await super.loadCollection(uid, collection);
    if (holdRead == collection) {
      holdRead = null;
      captured.complete();
      await release.future;
    }
    return copy;
  }

  @override
  Future<void> setDoc(
    String uid,
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    if (holdWrite) {
      holdWrite = false;
      captured.complete();
      await release.future;
    }
    await super.setDoc(uid, collection, docId, data);
  }

  @override
  Stream<Map<String, Map<String, dynamic>>> watchCollection(
    String uid,
    String collection,
  ) => const Stream.empty();
}

void main() {
  late _DelayedCloud cloud;
  late MemoryBackend local;
  late FakeAuthService auth;
  late SyncController ctrl;
  late ViewedDocsStore viewed;

  setUp(() async {
    cloud = _DelayedCloud();
    local = MemoryBackend();
    viewed = ViewedDocsStore(backend: local);
    auth = FakeAuthService();
    ctrl = SyncController(auth: auth, cloud: cloud, local: local);
    addTearDown(ctrl.dispose);
    ctrl.start();
    await ctrl.signIn();
  });

  for (final col in ['meta', 'attempts', 'viewed', 'plans', 'progress']) {
    test('삭제 전 시작한 $col 응답이 로컬 기록과 동기 메타를 되살리지 않는다', () async {
      viewed.markViewed('CLF-C02', 'clf-t1-1');
      await ctrl.sync();
      cloud.holdRead = col;
      final running = ctrl.sync();
      await cloud.captured.future;
      await ctrl.sync(); // 대기 중인 다음 회차도 취소한다.
      expect(await ctrl.deleteAccount(), isTrue);
      expect(viewed.readAll(), isEmpty);
      final snapshot = {for (final key in local.keys()) key: local.read(key)};
      cloud.release.complete();
      await running;
      expect(viewed.readAll(), isEmpty);
      expect(local.read(SyncMeta.key), isEmpty);
      expect({for (final key in local.keys()) key: local.read(key)}, snapshot);
      expect(ctrl.status, SyncStatus.off);
      expect(ctrl.user, isNull);
      expect(await cloud.loadCollection('u-test', 'viewed'), isEmpty);
    });
  }

  test('로그인 직후 첫 동기화 응답을 기다리는 중에도 삭제할 수 있다', () async {
    await ctrl.signOut();
    cloud.holdRead = 'viewed';
    final signingIn = ctrl.signIn();
    await cloud.captured.future;
    final deleted = await ctrl.deleteAccount();
    cloud.release.complete();
    await signingIn;
    expect(deleted, isTrue);
    expect(ctrl.status, SyncStatus.off);
    expect(ctrl.user, isNull);
    expect(local.read(SyncMeta.key), isEmpty);
  });

  test('이미 보낸 쓰기가 끝난 다음에 계정 문서를 지운다', () async {
    viewed.markViewed('CLF-C02', 'clf-t1-1');
    cloud.holdWrite = true;
    final running = ctrl.sync();
    await cloud.captured.future;
    final deleting = ctrl.deleteAccount();
    await pumpEventQueue();
    expect(auth.current, isNotNull);
    cloud.release.complete();
    await running;
    expect(await deleting, isTrue);
    expect(await cloud.loadCollection('u-test', 'viewed'), isEmpty);
    expect(ctrl.status, SyncStatus.off);
  });

  test('로그아웃 뒤 이전 응답이 새 계정으로 넘어가지 않는다', () async {
    await cloud.setDoc('u-test', 'viewed', 'CLF-C02', {
      'items': {'clf-t1-1': 10},
    });
    cloud.holdRead = 'viewed';
    final running = ctrl.sync();
    await cloud.captured.future;
    await ctrl.signOut();
    auth.emit(const AuthUser(uid: 'other', email: 'other@example.com'));
    await pumpEventQueue();
    cloud.release.complete();
    await running;
    await ctrl.sync();
    expect(viewed.readAll(), isEmpty);
    expect(await cloud.loadCollection('other', 'viewed'), isEmpty);
    expect(ctrl.user?.uid, 'other');
    expect(ctrl.status, SyncStatus.idle);
  });

  test('인증 상태가 다시 전달돼도 삭제는 먼저 보낸 쓰기를 기다린다', () async {
    viewed.markViewed('CLF-C02', 'clf-t1-1');
    cloud.holdWrite = true;
    final running = ctrl.sync();
    await cloud.captured.future;
    auth.emit(auth.current);
    await pumpEventQueue();
    final deleting = ctrl.deleteAccount();
    await pumpEventQueue();
    final deletedEarly = auth.current == null;
    cloud.release.complete();
    await running;
    expect(await deleting, isTrue);
    expect(deletedEarly, isFalse);
    expect(await cloud.loadCollection('u-test', 'viewed'), isEmpty);
    expect(ctrl.status, SyncStatus.off);
  });
}
