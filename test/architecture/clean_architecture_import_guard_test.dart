import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Paths under lib/ that may import Isar persistence models (`db.dart`).
const _allowedDbImportPrefixes = <String>[
  'lib/data/',
  'lib/core/bootstrap/',
  'lib/core/settings/clock_skew_persistence.dart',
];

/// Paths that may import concrete `data/repositories/*` implementations.
const _allowedDataRepositoryImportPrefixes = <String>[
  'lib/data/',
  'lib/core/di/provider_refs.dart',
  'lib/core/di/core_providers.dart',
  'lib/core/settings/clock_skew_persistence.dart',
  'lib/core/services/widget_background_service.dart',
];

/// Composition root that registers feature screens.
const _coreFeatureImportAllowlist = <String>[
  'lib/core/navigation/app_router.dart',
];

bool _allowsPrefix(String relativePath, List<String> allowed) {
  for (final prefix in allowed) {
    if (relativePath == prefix || relativePath.startsWith(prefix)) {
      return true;
    }
  }
  return false;
}

bool _isFeatureOrCore(String relativePath) =>
    relativePath.startsWith('lib/features/') ||
    relativePath.startsWith('lib/core/');

Iterable<String> _dartFilesUnderLib() sync* {
  final lib = Directory('lib');
  for (final entity in lib.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    yield entity.path.replaceAll(r'\', '/');
  }
}

void main() {
  test('features and non-adapter core must not import data/models/db.dart', () {
    expect(Directory('lib').existsSync(), isTrue);

    final violations = <String>[];
    for (final relative in _dartFilesUnderLib()) {
      if (_allowsPrefix(relative, _allowedDbImportPrefixes)) continue;

      final content = File(relative).readAsStringSync();
      if (content.contains('package:rain/data/models/db.dart')) {
        violations.add(relative);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Unexpected db.dart imports:\n${violations.join('\n')}',
    );
  });

  test('features and non-adapter core must not import data/repositories/*', () {
    expect(Directory('lib').existsSync(), isTrue);

    final violations = <String>[];
    for (final relative in _dartFilesUnderLib()) {
      if (!_isFeatureOrCore(relative)) continue;
      if (_allowsPrefix(relative, _allowedDataRepositoryImportPrefixes)) {
        continue;
      }

      final content = File(relative).readAsStringSync();
      if (content.contains('package:rain/data/repositories/')) {
        violations.add(relative);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Unexpected data/repositories imports:\n${violations.join('\n')}',
    );
  });

  test('core must not import features', () {
    final violations = <String>[];
    for (final relative in _dartFilesUnderLib()) {
      if (!relative.startsWith('lib/core/')) continue;
      if (_allowsPrefix(relative, _coreFeatureImportAllowlist)) continue;

      final content = File(relative).readAsStringSync();
      if (content.contains('package:rain/features/')) {
        violations.add(relative);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'core imports features:\n${violations.join('\n')}',
    );
  });

  test('presentation and application must not import data', () {
    final violations = <String>[];
    for (final relative in _dartFilesUnderLib()) {
      if (!relative.contains('/presentation/') &&
          !relative.contains('/application/')) {
        continue;
      }

      final content = File(relative).readAsStringSync();
      if (content.contains('package:rain/data/')) {
        violations.add(relative);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'presentation/application import data:\n${violations.join('\n')}',
    );
  });

  test('presentation must not call weatherRepositoryProvider directly', () {
    expect(Directory('lib').existsSync(), isTrue);

    final violations = <String>[];
    for (final relative in _dartFilesUnderLib()) {
      if (!relative.contains('/presentation/')) continue;

      final content = File(relative).readAsStringSync();
      if (content.contains('weatherRepositoryProvider')) {
        violations.add(relative);
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Presentation must use application notifiers, not '
          'weatherRepositoryProvider:\n${violations.join('\n')}',
    );
  });
}
