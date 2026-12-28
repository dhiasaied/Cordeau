import 'package:cordeau_server/cordeau_server.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:test/test.dart';

import 'generated/schema.dart';

void main() {
  setUpAll(loadSystemSqlite);

  test('version 1 becomes version 2 and keeps its documents', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute('''
      INSERT INTO users (id, email, name, password_hash, created_at)
        VALUES ('u', 'a@b.fr', 'Ana', 'x', '2026-01-01');
      INSERT INTO projects (id, name, status, created_by, created_at,
          updated_at, rev, seq, last_seq)
        VALUES ('p', 'Site', 'enCours', 'u', '2026-01-01', '2026-01-01', 1, 1, 7);
      INSERT INTO files (id, project_id, uploaded_by, name, mime, size, sha256,
          created_at)
        VALUES ('f', 'p', 'u', 'a.pdf', 'application/pdf', 3, 'h', '2026-01-02');
      INSERT INTO documents (id, project_id, created_by, created_at,
          updated_at, rev, seq, title, category, file_id)
        VALUES ('00000000-0000-4000-8000-000000000001', 'p', 'u', '2026-01-02',
          '2026-01-02', 1, 7, 'Plan', 'plan', 'f');
    ''');
    final db = ServerDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 2);
    final version = await db.select(db.documentVersions).getSingle();
    expect(
        (version.number, version.fileId, version.visa), (1, 'f', 'enAttente'));
    // Placed after everything devices already received.
    expect(version.seq, 8);
    expect((await db.customSelect('PRAGMA foreign_key_check').get()), isEmpty);
    await db.close();
  });
}
