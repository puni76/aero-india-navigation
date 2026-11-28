/// Typed failures thrown by repositories and services. They implement
/// [Exception] so they can be thrown directly and caught by type.
sealed class Failure implements Exception {
  const Failure(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

class StorageFailure extends Failure {
  const StorageFailure(super.message, {super.cause});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.cause});
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.cause});
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.cause});
}

class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {super.cause});
}

class AssetFailure extends Failure {
  const AssetFailure(super.message, {super.cause});
}

class ConflictFailure extends Failure {
  const ConflictFailure(super.message, {super.cause});
}
