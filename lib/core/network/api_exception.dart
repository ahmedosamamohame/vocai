class ApiException implements Exception {
  ApiException(this.key, [this.detail]);

  final String key;
  final String? detail;
}
