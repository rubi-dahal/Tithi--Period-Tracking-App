import 'package:home_widget/home_widget.dart';

/// What Tithi asks of the home-screen widget host. Tests use a fake.
abstract interface class HomeWidgetGateway {
  /// Whether at least one Tithi widget is on the home screen.
  Future<bool> hasWidgets();

  /// Stores [json] for the widget and redraws it, and asks for a redraw
  /// just after each of [midnights] so the day changes on time.
  Future<void> publish(String json, List<DateTime> midnights);

  /// Removes the stored data (no widget is placed any more).
  Future<void> clear();
}

class HomeWidgetPluginGateway implements HomeWidgetGateway {
  const HomeWidgetPluginGateway();

  /// Must match the Kotlin class and `AndroidManifest.xml`.
  static const providerClass = 'com.tithi.periodtracker.TithiWidgetProvider';
  static const dataKey = 'tithi_widget';

  @override
  Future<bool> hasWidgets() async =>
      (await HomeWidget.getInstalledWidgets()).isNotEmpty;

  @override
  Future<void> publish(String json, List<DateTime> midnights) async {
    await HomeWidget.saveWidgetData<String>(dataKey, json);
    await HomeWidget.updateWidget(qualifiedAndroidName: providerClass);
    await HomeWidget.scheduleWidgetUpdates(
      midnights,
      qualifiedAndroidName: providerClass,
    );
  }

  @override
  Future<void> clear() async {
    await HomeWidget.saveWidgetData<String>(dataKey, null);
    await HomeWidget.cancelScheduledWidgetUpdates(
      qualifiedAndroidName: providerClass,
    );
  }
}
