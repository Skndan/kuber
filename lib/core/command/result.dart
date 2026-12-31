/// Outcome of an operation: either [Ok] with a value or [Error] with an
/// [Exception].
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok._;
  const factory Result.error(Exception error) = Error._;
}

final class Ok<T> extends Result<T> {
  const Ok._(this.value);
  final T value;
}

final class Error<T> extends Result<T> {
  const Error._(this.error);
  final Exception error;
}

extension ResultValue<T> on Result<T>? {
  /// The value of an [Ok], or null otherwise.
  T? get valueOrNull => switch (this) {
    Ok<T>(:final value) => value,
    _ => null,
  };
}
