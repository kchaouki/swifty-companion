import '../models/user.dart';

abstract class UserRepository {
  Future<User> fetchUser(String login);

  Future<String> accessToken();
}

sealed class UserFetchException implements Exception {
  final String message;
  const UserFetchException(this.message);

  @override
  String toString() => message;
}

class UserNotFoundException extends UserFetchException {
  const UserNotFoundException(String login)
    : super('No 42 user found with the login "$login".');
}

class NetworkException extends UserFetchException {
  const NetworkException()
    : super('Unable to reach the 42 API. Check your internet connection.');
}

class AuthException extends UserFetchException {
  const AuthException()
    : super('Authentication with the 42 API failed. Please try again.');
}

class RateLimitException extends UserFetchException {
  const RateLimitException()
    : super('Too many requests. Please wait a moment and try again.');
}

class ApiException extends UserFetchException {
  const ApiException([
    super.message = 'Something went wrong. Please try again.',
  ]);
}
