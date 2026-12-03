import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/audit/audit_chain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/db/secure_key_store.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';
import 'package:kuralvi_mobile/core/oplog/uuidv7.dart';
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  group('UUIDv7 generation', () {
    test('generates valid RFC 9562 v7 UUIDs with monotonic time ordering', () {
      final t1 = DateTime.utc(2026, 12, 3, 10);
      final t2 = DateTime.utc(2026, 12, 3, 10, 0, 1);
      final id1 = UuidV7.generate(now: t1);
      final id2 = UuidV7.generate(now: t2);

      expect(UuidV7.isValidV7(id1), isTrue);
      expect(UuidV7.isValidV7(id2), isTrue);
      expect(id1.compareTo(id2) < 0, isTrue);
      expect(UuidV7.isValidV7('not-a-uuid'), isFalse);
    });
  });

  group('OpWriter + Audit hash chain invariants', () {
    late KuralviDatabase db;
    late int notifications;
    late OpWriter writer;

    setUp(() {
      db = KuralviDatabase.forTesting(NativeDatabase.memory());
      notifications = 0;
      writer = OpWriter(
        db: db,
        deviceId: 'dev_test_01',
        onOpCommitted: () => notifications += 1,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'entity write creates op_log (savedLocally) + audit_log in one tx',
      () async {
        final groupId = await writer.createGroup(
          profileId: 'mem_kavitha',
          name: 'Mullai SHG',
          village: 'Thondamuthur',
          district: 'Coimbatore',
          state: 'Tamil Nadu',
          settingsJson: '{}',
        );

        final group = await db.getGroupById(groupId);
        expect(group, isNotNull);
        expect(group!.version, equals(1));

        final ops = await db.getAllOps();
        expect(ops.length, equals(1));
        expect(UuidV7.isValidV7(ops.first.opId), isTrue);
        expect(ops.first.entity, equals('group'));
        expect(ops.first.entityId, equals(groupId));
        expect(ops.first.state, equals('savedLocally'));
        expect(ops.first.baseVersion, equals(0));

        final audits = await db.getAuditLogsForGroup(groupId);
        expect(audits.length, equals(1));
        expect(audits.first.prevHash, equals('GENESIS'));
        expect(verifyAuditChain(audits).valid, isTrue);
        expect(notifications, equals(1));
      },
    );

    test('update increments version and soft delete sets deletedAt', () async {
      final groupId = await writer.createGroup(
        profileId: 'mem_kavitha',
        name: 'Mullai SHG',
        village: 'Thondamuthur',
        district: 'Coimbatore',
        state: 'Tamil Nadu',
        settingsJson: '{}',
      );
      final orderId = await writer.createOrder(
        profileId: 'mem_kavitha',
        groupId: groupId,
        productName: 'Cloth Bag',
        productNameTa: 'துணிப் பை',
        quantity: 500,
        orderValuePaise: 5000000,
        ratePaisePerUnit: 7000,
        deadline: '2026-12-20',
        status: OrderStatus.draft.name,
        intakeChannel: 'voice',
      );

      await writer.updateOrderStatus(
        profileId: 'mem_kavitha',
        groupId: groupId,
        orderId: orderId,
        newStatus: OrderStatus.confirmed.name,
      );

      final updated = await db.getOrderById(orderId);
      expect(updated!.version, equals(2));
      expect(updated.status, equals(OrderStatus.confirmed.name));

      await writer.softDeleteOrder(
        profileId: 'mem_kavitha',
        groupId: groupId,
        orderId: orderId,
      );

      final deleted = await db.getOrderById(orderId);
      expect(deleted!.version, equals(3));
      expect(deleted.deletedAt, isNotNull);

      final audits = await db.getAuditLogsForGroup(groupId);
      expect(audits.length, equals(4));
      expect(verifyAuditChain(audits).valid, isTrue);
      expect(notifications, equals(4));
    });

    test('kill mid-write rolls back cleanly: zero orphan entities', () async {
      final failingWriter = OpWriter(
        db: db,
        deviceId: 'dev_test_01',
        onOpCommitted: () => notifications += 1,
        beforeCommitHook: () => throw StateError('Simulated crash mid-write'),
      );

      await expectLater(
        () => failingWriter.createGroup(
          profileId: 'mem_kavitha',
          name: 'Crash Group',
          village: 'V',
          district: 'D',
          state: 'S',
          settingsJson: '{}',
        ),
        throwsStateError,
      );

      expect(await db.getAllGroups(), isEmpty);
      expect(await db.getAllOps(), isEmpty);
      expect(await db.getAllAuditLogs(), isEmpty);
      expect(notifications, equals(0));
    });

    test('audit chain verification detects row tampering', () async {
      final groupId = await writer.createGroup(
        profileId: 'mem_kavitha',
        name: 'Mullai SHG',
        village: 'Thondamuthur',
        district: 'Coimbatore',
        state: 'Tamil Nadu',
        settingsJson: '{}',
      );
      await writer.createMember(
        profileId: 'mem_kavitha',
        groupId: groupId,
        displayName: 'Meena',
        displayNameTa: 'மீனா',
        phoneE164: '+919000000001',
        role: Role.member.name,
        skillsJson: '["stitching"]',
        dailyRateUnits: 2,
        pinHash: 'placeholder',
      );

      final rows = await db.getAuditLogsForGroup(groupId);
      expect(verifyAuditChain(rows).valid, isTrue);

      // Tamper with the first row's afterJson in memory (simulating DB edit)
      final tampered = [
        rows[0].copyWith(afterJson: const Value('{"tampered":true}')),
        rows[1],
      ];
      final check = verifyAuditChain(tampered);
      expect(check.valid, isFalse);
      expect(check.brokenIndex, equals(0));
      expect(check.brokenId, equals(rows[0].id));
    });
  });

  group('Persistence across restart, encryption key store & migrations', () {
    test('data survives database close and reopen with same key', () async {
      final tempDir = Directory.systemTemp.createTempSync('kuralvi_db_test_');
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final dbFile = File('${tempDir.path}/kuralvi.db');
      final keyStore = InMemoryKeyStore();

      final db1 = await openEncryptedKuralviDatabase(
        dbFile: dbFile,
        keyStore: keyStore,
      );
      final writer1 = OpWriter(db: db1, deviceId: 'dev_persist');
      final groupId = await writer1.createGroup(
        profileId: 'mem_kavitha',
        name: 'Mullai SHG',
        village: 'Thondamuthur',
        district: 'Coimbatore',
        state: 'Tamil Nadu',
        settingsJson: '{}',
      );
      await db1.close();

      // Reopen on "restart"
      final db2 = await openEncryptedKuralviDatabase(
        dbFile: dbFile,
        keyStore: keyStore,
      );
      final reloaded = await db2.getGroupById(groupId);
      expect(reloaded, isNotNull);
      expect(reloaded!.name, equals('Mullai SHG'));
      expect((await db2.getAllOps()).length, equals(1));
      expect(
        verifyAuditChain(await db2.getAuditLogsForGroup(groupId)).valid,
        isTrue,
      );
      await db2.close();
    });

    test(
      'v1 -> v2 schema migration preserves rows and creates indexes',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'kuralvi_mig_test_',
        );
        addTearDown(() => tempDir.deleteSync(recursive: true));
        final dbFile = File('${tempDir.path}/migrate.db');

        // Seed a v1 SQLite database manually with user_version = 1
        raw_sqlite.sqlite3.open(dbFile.path)
          ..execute('''
        CREATE TABLE groups (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          village TEXT NOT NULL,
          district TEXT NOT NULL,
          state TEXT NOT NULL,
          language TEXT NOT NULL DEFAULT 'ta',
          timezone TEXT NOT NULL DEFAULT 'Asia/Kolkata',
          settings_json TEXT NOT NULL,
          upi_vpa_masked TEXT,
          version INTEGER NOT NULL DEFAULT 1,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER,
          origin_device_id TEXT NOT NULL
        );
      ''')
          ..execute('''
        INSERT INTO groups (id, name, village, district, state, settings_json, created_at, updated_at, origin_device_id)
        VALUES ('grp_v1', 'Legacy SHG', 'V', 'D', 'TN', '{}', 1000, 1000, 'dev_1');
      ''')
          ..execute('PRAGMA user_version = 1;')
          ..dispose();

        final db = KuralviDatabase.forTesting(NativeDatabase(dbFile));
        final group = await db.getGroupById('grp_v1');
        expect(group, isNotNull);
        expect(group!.name, equals('Legacy SHG'));

        // Verify doc 04 §3 indexes exist after migration
        final indexes = await db
            .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
            .get();
        final idxNames = indexes.map((r) => r.read<String>('name')).toSet();
        expect(idxNames, contains('idx_orders_group_status_deadline'));
        expect(idxNames, contains('idx_progress_order_member_date'));
        expect(idxNames, contains('idx_audit_group_at'));
        expect(idxNames, contains('idx_oplog_state_created'));
        expect(idxNames, contains('idx_members_group_active'));
        await db.close();
      },
    );

    test(
      'no DAO bypasses OpWriter; append-only tables have no update/delete',
      () {
        final dbDir = Directory('lib/core/db').existsSync()
            ? Directory('lib/core/db')
            : Directory('apps/mobile/lib/core/db');
        final dbFiles = dbDir
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'),
            );

        for (final file in dbFiles) {
          final content = file.readAsStringSync();
          expect(
            content.contains('update(auditLogs)') ||
                content.contains('delete(auditLogs)') ||
                content.contains('update(progressEntries)') ||
                content.contains('delete(progressEntries)') ||
                content.contains('update(ledgerLines)') ||
                content.contains('delete(ledgerLines)'),
            isFalse,
            reason: '${file.path} must never update/delete append-only tables',
          );
        }

        // Ensure no file outside core/oplog calls entity insert/update directly
        final coreDir = Directory('lib/core').existsSync()
            ? Directory('lib/core')
            : Directory('apps/mobile/lib/core');
        final coreFiles = coreDir
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'),
            );
        for (final file in coreFiles) {
          final normalized = file.path.replaceAll(r'\', '/');
          if (normalized.endsWith('/core/db/kuralvi_database.dart')) continue;
          final content = file.readAsStringSync();
          expect(
            RegExp(r'\.(into|update|delete)\(').hasMatch(content),
            isFalse,
            reason:
                '${file.path} must not perform raw Drift writes '
                'outside OpWriter',
          );
        }
      },
    );
  });
}
