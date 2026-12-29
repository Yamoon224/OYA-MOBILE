import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reservation_mobile/features/auth/domain/user.dart';
import 'package:reservation_mobile/features/booking/domain/booking.dart';
import 'package:reservation_mobile/features/catalog/domain/resource.dart';
import 'package:yaml/yaml.dart';

/// The app is checked against its copy of the contract (spec 7.1): a field or a
/// path that changes there makes these tests fail.
void main() {
  final contract =
      loadYaml(File('contracts/openapi.yaml').readAsStringSync()) as YamlMap;
  final schemas = (contract['components'] as YamlMap)['schemas'] as YamlMap;

  /// The smallest answer the server may send: required properties only, with
  /// null wherever it is allowed.
  Object? sample(YamlMap schema) {
    final ref = schema[r'$ref'] as String?;
    if (ref != null) return sample(schemas[ref.split('/').last] as YamlMap);
    if (schema['enum'] case final YamlList values) return values.first;

    var type = schema['type'];
    if (type is YamlList) {
      if (type.contains('null')) return null;
      type = type.first;
    }

    return switch (type) {
      'object' => <String, dynamic>{
        for (final name in (schema['required'] as YamlList?) ?? const [])
          name as String: sample((schema['properties'] as YamlMap)[name]),
      },
      'array' => [sample(schema['items'] as YamlMap)],
      'integer' || 'number' => 1,
      'boolean' => true,
      _ =>
        schema['format'] == 'date-time' ? '2027-01-05T09:00:00+00:00' : 'text',
    };
  }

  Map<String, dynamic> answer(String name) =>
      sample(schemas[name] as YamlMap)! as Map<String, dynamic>;

  test('every model reads what the contract guarantees', () {
    expect(Resource.fromJson(answer('Resource')).capacity, 1);
    expect(Booking.fromJson(answer('Booking')).partySize, 1);
    expect(Slot.fromJson(answer('Slot')).remaining, 1);
    expect(User.fromJson(answer('User')).emailVerified, isTrue);
  });

  test('every call of the app exists in the contract', () {
    final paths = contract['paths'] as YamlMap;
    final calls = RegExp(r"_api\s*\.(get|post|patch|put|delete)\(\s*'([^']+)'");
    final missing = <String>[];
    var found = 0;

    for (final file in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      for (final match in calls.allMatches(file.readAsStringSync())) {
        found++;
        final method = match[1]!;
        final path = match[2]!.replaceAll(RegExp(r'\$\w+'), '{}');
        final known = paths.entries.any(
          (e) =>
              (e.key as String).replaceAll(RegExp(r'\{\w+\}'), '{}') == path &&
              (e.value as YamlMap).containsKey(method),
        );
        if (!known) missing.add('$method $path');
      }
    }

    expect(missing, isEmpty);
    expect(found, greaterThan(15));
  });
}
