import 'dart:async';

import 'package:google_fonts/google_fonts.dart';

import 'helpers/isar_core_init.dart';
import 'helpers/isar_test_helper.dart';

/// Initializes Isar once per test isolate before any tests run.
Future<void> testExecutable(Future<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await initializeIsarCoreForTests();
  await testMain();
  await closeSharedTestIsar();
}
