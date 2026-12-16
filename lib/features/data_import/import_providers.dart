import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/database/database_providers.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/data_import/data/import_service.dart';

final importServiceProvider = Provider<ImportService>(
  (ref) => ImportService(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// The most recent import, for "Undo last import".
final lastImportProvider = StreamProvider<ImportBatch?>(
  (ref) => ref.watch(importServiceProvider).watchLast(),
);
