import 'dart:io';

import 'package:cordeau_core/src/matrix_table.dart';
import 'package:test/test.dart';

void main() {
  test('the documented permission matrix is the one the code enforces', () {
    final page = File('../../docs/matrice-des-droits.md')
        .readAsStringSync()
        .replaceAll('\r\n', '\n');
    expect(page, contains(permissionTable()));
  });
}
