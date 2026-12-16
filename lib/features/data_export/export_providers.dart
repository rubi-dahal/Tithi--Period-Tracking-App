import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:tithi/core/database/database_providers.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/data_export/data/backup_service.dart';
import 'package:tithi/features/data_export/data/database_dump.dart';
import 'package:tithi/features/data_export/data/export_data_loader.dart';
import 'package:tithi/features/data_export/data/file_gateway.dart';
import 'package:tithi/features/data_export/data/pdf_report_renderer.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';
import 'package:tithi/features/security/app_lock.dart';

/// The system file pickers and share sheet; tests override it.
final fileGatewayProvider = Provider<FileGateway>(
  (ref) => LockAwareFileGateway(
    const SystemFileGateway(),
    ref.read(appLockProvider.notifier).whileAway,
  ),
);

/// The encryption used for new backups; tests use lighter Argon2 settings.
final backupCodecProvider = Provider<BackupCodec>((ref) => BackupCodec());

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    dump: DatabaseDump(ref.watch(appDatabaseProvider)),
    codec: ref.watch(backupCodecProvider),
    clock: ref.watch(clockProvider),
  ),
);

final exportDataLoaderProvider = Provider<ExportDataLoader>(
  (ref) => ExportDataLoader(
    settings: ref.watch(settingsRepositoryProvider),
    cycles: ref.watch(cycleRepositoryProvider),
    dayLogs: ref.watch(dayLogRepositoryProvider),
    symptoms: ref.watch(symptomRepositoryProvider),
    pain: ref.watch(painRepositoryProvider),
    products: ref.watch(productRepositoryProvider),
    medications: ref.watch(medicationRepositoryProvider),
    weights: ref.watch(weightRepositoryProvider),
  ),
);

/// The app's own fonts, embedded in the PDF: Nunito for text (static
/// Regular and Bold instances, since a PDF draws a variable font at its
/// default weight, which for Nunito is ExtraLight), Noto Sans Devanagari for
/// characters Nunito lacks. Null if they cannot be read; the report then
/// uses the PDF's built-in font.
final reportFontsProvider = FutureProvider<ReportFonts?>((ref) async {
  try {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Nunito-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Nunito-Bold.ttf'),
    );
    final devanagari = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansDevanagari-Variable.ttf'),
    );
    return ReportFonts(base: regular, bold: bold, fallback: [devanagari]);
  } on Object {
    return null;
  }
});
