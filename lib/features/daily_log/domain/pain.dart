import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';

/// Areas of the body diagram. Stored by name; never rename a value.
enum BodyRegion {
  head(BodySide.front),
  chest(BodySide.front),
  upperAbdomen(BodySide.front),
  lowerAbdomenLeft(BodySide.front),
  lowerAbdomenCenter(BodySide.front),
  lowerAbdomenRight(BodySide.front),
  pelvis(BodySide.front),
  thighs(BodySide.front),
  upperBack(BodySide.back),
  lowerBack(BodySide.back),
  buttocks(BodySide.back),
  legs(BodySide.back);

  const BodyRegion(this.side);

  final BodySide side;
}

enum BodySide { front, back }

/// Pain in one body area on one day, 1 (barely) to 10 (worst imaginable).
@immutable
class PainLog {
  PainLog({required this.date, required this.region, required this.intensity}) {
    if (intensity < 1 || intensity > 10) {
      throw ArgumentError.value(intensity, 'intensity', 'must be 1-10');
    }
  }

  final LocalDate date;
  final BodyRegion region;
  final int intensity;

  @override
  bool operator ==(Object other) =>
      other is PainLog &&
      other.date == date &&
      other.region == region &&
      other.intensity == intensity;

  @override
  int get hashCode => Object.hash(date, region, intensity);

  @override
  String toString() => 'PainLog($date, ${region.name}, $intensity)';
}

abstract interface class PainRepository {
  Stream<List<PainLog>> watchDay(LocalDate date);

  Future<List<PainLog>> getRange(LocalDate from, LocalDate to);

  Stream<List<PainLog>> watchRange(LocalDate from, LocalDate to);

  /// Sets pain for a region on a day; intensity 0 removes it.
  Future<void> setPain(LocalDate date, BodyRegion region, int intensity);

  Future<void> clearDay(LocalDate date);
}
