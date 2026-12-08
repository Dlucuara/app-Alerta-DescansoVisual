import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'break_repository.dart';
import 'database.dart';

/// The app database. Override in tests with an in-memory database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final breakRepositoryProvider = Provider<BreakRepository>(
  (ref) => BreakRepository(ref.watch(appDatabaseProvider)),
);
