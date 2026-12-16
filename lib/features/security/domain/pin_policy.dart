/// Rules for the app-lock PIN.
abstract final class PinPolicy {
  static const int minLength = 4;
  static const int maxLength = 8;

  /// Wrong tries allowed before each further try has to wait.
  static const int freeTries = 4;

  /// The longest wait between tries.
  static const Duration maxWait = Duration(minutes: 15);

  static final RegExp _digits = RegExp(r'^[0-9]+$');

  static bool isValid(String pin) =>
      pin.length >= minLength &&
      pin.length <= maxLength &&
      _digits.hasMatch(pin);

  /// How long to wait after [failures] wrong tries in a row: nothing for
  /// the first 4, then 30 seconds, doubling each time up to 15 minutes.
  static Duration waitAfter(int failures) {
    if (failures <= freeTries) return Duration.zero;
    final doublings = failures - freeTries - 1;
    if (doublings >= 5) return maxWait;
    final wait = Duration(seconds: 30 << doublings);
    return wait > maxWait ? maxWait : wait;
  }
}
