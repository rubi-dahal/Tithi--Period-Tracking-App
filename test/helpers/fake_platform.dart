import 'dart:typed_data';

import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/data_export/data/file_gateway.dart';
import 'package:tithi/features/home_widget/data/home_widget_gateway.dart';
import 'package:tithi/features/reminders/data/notification_gateway.dart';
import 'package:tithi/features/reminders/domain/reminder_planner.dart';
import 'package:tithi/features/security/data/device_security.dart';

/// Records what the app asks of the notification system.
class FakeNotificationGateway implements NotificationGateway {
  FakeNotificationGateway({
    this.timeZone = 'Asia/Kathmandu',
    this.granted = true,
    this.grantOnRequest = true,
    this.exact = true,
  });

  String timeZone;
  bool granted;
  bool grantOnRequest;
  bool exact;

  /// When set, [replaceAll] throws it.
  Object? failWith;

  int initializeCalls = 0;
  int permissionRequests = 0;
  int exactRequests = 0;

  /// Every list passed to [replaceAll], in order.
  final replacements = <List<PlannedNotification>>[];
  final shown = <(String, String)>[];

  /// What is scheduled now.
  List<PlannedNotification> get scheduled =>
      replacements.isEmpty ? const [] : replacements.last;

  @override
  Future<String> initialize() async {
    initializeCalls++;
    return timeZone;
  }

  @override
  Future<bool> permissionGranted() async => granted;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    granted = grantOnRequest;
    return granted;
  }

  @override
  Future<bool> canScheduleExact() async => exact;

  @override
  Future<void> requestExactPermission() async => exactRequests++;

  @override
  Future<void> replaceAll(List<PlannedNotification> planned) async {
    if (failWith case final e?) throw e;
    replacements.add(List.unmodifiable(planned));
  }

  @override
  Future<void> showNow(String title, String body) async =>
      shown.add((title, body));
}

/// Records what the app asks of the home-screen widget host.
class FakeHomeWidgetGateway implements HomeWidgetGateway {
  FakeHomeWidgetGateway({this.placed = false});

  /// Whether a widget is on the home screen.
  bool placed;

  /// The stored JSON, or null when cleared / never written.
  String? stored;
  final published = <String>[];
  List<DateTime> scheduled = const [];
  int clears = 0;

  @override
  Future<bool> hasWidgets() async => placed;

  @override
  Future<void> publish(String json, List<DateTime> midnights) async {
    stored = json;
    published.add(json);
    scheduled = midnights;
  }

  @override
  Future<void> clear() async {
    stored = null;
    scheduled = const [];
    clears++;
  }
}

/// Records saved and shared files; [pick] returns [toOpen].
class FakeFileGateway implements FileGateway {
  FakeFileGateway({this.cancelSave = false, this.fail = false});

  /// The user backs out of the save dialog.
  bool cancelSave;

  /// The system picker or share sheet throws.
  bool fail;

  /// What the user picks in the open dialog (null: they cancel).
  PickedFile? toOpen;

  final saved = <({String name, Uint8List bytes, String mimeType})>[];
  final sharedFiles = <({String name, Uint8List bytes, String mimeType})>[];
  final sharedTexts = <String>[];

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    if (fail) throw StateError('save failed');
    if (cancelSave) return false;
    saved.add((name: fileName, bytes: bytes, mimeType: mimeType));
    return true;
  }

  @override
  Future<void> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    if (fail) throw StateError('share failed');
    sharedFiles.add((name: fileName, bytes: bytes, mimeType: mimeType));
  }

  @override
  Future<void> shareText(String text) async {
    if (fail) throw StateError('share failed');
    sharedTexts.add(text);
  }

  @override
  Future<PickedFile?> pick({
    int maxBytes = SystemFileGateway.maxOpenBytes,
  }) async {
    if (fail) throw StateError('pick failed');
    final file = toOpen;
    if (file != null && file.bytes.length > maxBytes) {
      throw const FileTooLargeException();
    }
    return file;
  }
}

/// Records what the app asks of the Android privacy channel.
class FakePrivacyPlatform implements PrivacyPlatform {
  FakePrivacyPlatform({this.powerSave = false});

  bool? hideInRecents;
  bool? discreetIcon;

  /// What isPowerSaveMode answers.
  bool powerSave;
  final calls = <String>[];

  @override
  Future<void> setHideInRecents(bool hide) async {
    hideInRecents = hide;
    calls.add('hide:$hide');
  }

  @override
  Future<void> setDiscreetIcon(bool discreet) async {
    discreetIcon = discreet;
    calls.add('icon:$discreet');
  }

  @override
  Future<bool> isPowerSaveMode() async => powerSave;
}

/// A fingerprint sensor the test controls.
class FakeBiometricGateway implements BiometricGateway {
  FakeBiometricGateway({this.available = true, this.succeed = true});

  bool available;
  bool succeed;
  int prompts = 0;

  /// Runs while the prompt is up, e.g. to send the app to the background
  /// the way the system prompt does on some phones.
  void Function()? onPrompt;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    onPrompt?.call();
    return succeed;
  }
}

/// A clock the test can move forward.
class MutableClock implements Clock {
  MutableClock(this.moment);

  DateTime moment;

  void advance(Duration d) => moment = moment.add(d);

  @override
  DateTime now() => moment;
}
