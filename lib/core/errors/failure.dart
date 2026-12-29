/// Represents a recoverable error returned across architectural boundaries.
class Failure {
  const Failure(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}
