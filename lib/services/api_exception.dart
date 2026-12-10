// One error type that the UI understands.
class ApiException implements Exception {
  ApiException(this.message, {this.canRetry = true});

  final String message; // what we show to the user
  final bool canRetry; // show the Retry button or not

  @override
  String toString() => message;
}