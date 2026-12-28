import 'enums.dart';
import 'permissions.dart';

/// The permission matrix as a Markdown table, for the documentation. A test
/// keeps `docs/matrice-des-droits.md` equal to it.
String permissionTable() {
  String cell(Scope scope) => switch (scope) {
        Scope.none => 'non',
        Scope.own => 'les siennes',
        Scope.all => '**oui**',
      };
  return [
    '| Droit | ${Role.values.map((r) => r.label).join(' | ')} |',
    '| --- |${' :---: |' * Role.values.length}',
    for (final permission in Permission.values)
      '| ${permission.label} | '
          '${permissionMatrix[permission]!.map(cell).join(' | ')} |',
  ].join('\n');
}
