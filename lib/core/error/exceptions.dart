class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server Error']);
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Cache Error']);
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'Network Error']);
}

class LocalDatabaseException implements Exception {
  final String message;
  const LocalDatabaseException([this.message = 'Local Database Error']);
}
