import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/user.dart';
import 'user_repository.dart';

class ApiUserRepository implements UserRepository {
  static const _host = 'api.intra.42.fr';
  static const _timeout = Duration(seconds: 15);
  static const _expiryMargin = Duration(seconds: 30);

  final String clientId;
  final String clientSecret;
  final http.Client _client;

  String? _token;
  DateTime? _expiresAt;
  Future<String>? _pendingToken;

  ApiUserRepository({
    required this.clientId,
    required this.clientSecret,
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  Future<User> fetchUser(String login) async {
    final uri = Uri.https(_host, '/v2/users/${Uri.encodeComponent(login)}');

    var response = await _get(uri, await _validToken());
    if (response.statusCode == 401) {
      // Token revoked or expired early: get a fresh one and retry once.
      _invalidateToken();
      response = await _get(uri, await _validToken());
    }

    switch (response.statusCode) {
      case 200:
        try {
          return User.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>,
          );
        } catch (_) {
          throw const ApiException('Received unexpected data from the 42 API.');
        }
      case 404:
        throw UserNotFoundException(login);
      case 401:
      case 403:
        throw const AuthException();
      case 429:
        throw const RateLimitException();
      default:
        throw ApiException(
          'The 42 API returned an error (${response.statusCode}).',
        );
    }
  }

  bool get _tokenIsValid =>
      _token != null &&
      _expiresAt != null &&
      DateTime.now().isBefore(_expiresAt!.subtract(_expiryMargin));

  void _invalidateToken() {
    _token = null;
    _expiresAt = null;
  }

  @override
  Future<String> accessToken() => _validToken();

  Future<String> _validToken() {
    if (_tokenIsValid) return Future.value(_token!);
    return _pendingToken ??= _requestToken().whenComplete(
      () => _pendingToken = null,
    );
  }

  Future<String> _requestToken() async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.https(_host, '/oauth/token'),
            body: {
              'grant_type': 'client_credentials',
              'client_id': clientId,
              'client_secret': clientSecret,
            },
          )
          .timeout(_timeout);
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }

    if (response.statusCode == 429) throw const RateLimitException();
    if (response.statusCode != 200) throw const AuthException();

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final createdAt = json['created_at'] as int?;
    final expiresIn = (json['expires_in'] as int?) ?? 0;
    final issued = createdAt != null
        ? DateTime.fromMillisecondsSinceEpoch(createdAt * 1000)
        : DateTime.now();

    _token = json['access_token'] as String;
    _expiresAt = issued.add(Duration(seconds: expiresIn));
    return _token!;
  }

  Future<http.Response> _get(Uri uri, String token) async {
    try {
      return await _client
          .get(uri, headers: {'Authorization': 'Bearer $token'})
          .timeout(_timeout);
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }
  }
}
