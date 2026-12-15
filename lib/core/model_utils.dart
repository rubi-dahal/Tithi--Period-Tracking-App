/// Marker used by `copyWith` methods to tell "argument not given" apart from
/// "set this nullable field to null".
const Object unset = _Unset();

class _Unset {
  const _Unset();
}

/// Returns [value] cast to [T] unless it is [unset], in which case [current].
T pick<T>(Object? value, T current) =>
    identical(value, unset) ? current : value as T;

/// Throws an [ArgumentError] when [value] is not null and outside
/// [min]..[max] (both included).
void checkRange(num? value, num min, num max, String name) {
  if (value == null) return;
  if (value < min || value > max) {
    throw ArgumentError.value(value, name, 'must be between $min and $max');
  }
}
