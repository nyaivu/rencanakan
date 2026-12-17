/// Exception terstruktur untuk memetakan error jaringan, cache, dan validasi di repository.
class AppException implements Exception {
  const AppException(
    this.message, {
    this.isNetworkError = false,
  });

  final String message;
  final bool isNetworkError;

  @override
  String toString() => message;
}
