import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

import 'auth_api_service.dart';
import 'auth_local_data_source.dart';
import 'types/otp_delivery_channel.dart';
import 'types/registration_field.dart';
import '../exceptions/api_exception.dart';
import '../services/sentry_service.dart';
import '../sources/data_source.dart';
import 'types/auth_exception.dart';

class AuthRepository {
  final AuthApiService _apiService;
  final AuthLocalDataSource _localDataSource;
  final DataSource _dataSource;
  final GoogleSignIn _googleSignIn;
  final SentryService _sentryService;

  AuthRepository({
    required AuthApiService apiService,
    required AuthLocalDataSource localDataSource,
    required DataSource dataSource,
    GoogleSignIn? googleSignIn,
    SentryService? sentryService,
  }) : _apiService = apiService,
       _localDataSource = localDataSource,
       _dataSource = dataSource,
       _googleSignIn = googleSignIn ?? GoogleSignIn(),
       _sentryService = sentryService ?? SentryService();

  Future<bool> isUserLoggedIn() async {
    return _localDataSource.isUserLoggedIn();
  }

  Future<void> loginWithPassword({
    required String username,
    required String password,
  }) async {
    final session = await _apiService.loginWithPassword(
      username: username,
      password: password,
    );

    await _localDataSource.saveToken(session.authToken);
    await verifyLogin();
  }

  Future<void> loginWithGoogle() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      // Ignore any errors if sign out fails
      debugPrint('Google Sign-In signOut failed (ignored): $e');
    }

    // Explicitly request sign in to allow the user to select an account.
    final googleUser = await _googleSignIn.signIn();

    if (googleUser == null) {
      throw const GoogleSignInCancelledException();
    }

    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw const GoogleSignInTokenFailedException();
    }

    final session = await _apiService.loginWithGoogle(
      idToken: idToken,
      userId: googleUser.id,
    );

    await _localDataSource.saveToken(session.authToken);
    await verifyLogin();
  }

  Future<List<RegistrationField>> fetchRegistrationForm() {
    return _apiService.fetchRegistrationForm();
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    String? phone,
    String? countryCode,
    String? firstName,
    Map<String, Object> customFields = const {},
    Map<String, RegistrationUpload> uploads = const {},
    bool signInAfterRegistration = true,
  }) async {
    await _apiService.register(
      username: username,
      email: email,
      password: password,
      phone: phone,
      countryCode: countryCode,
      firstName: firstName,
      customFields: customFields,
      uploads: uploads,
    );
    if (!signInAfterRegistration) return;
    try {
      await loginWithPassword(username: username, password: password);
    } catch (error, stackTrace) {
      _sentryService.captureException(error, stackTrace: stackTrace);
      throw RegistrationSignInException(error);
    }
  }

  Future<void> verifyRegistration({
    required String username,
    required String code,
  }) {
    return _apiService.verifyRegistration(username: username, code: code);
  }

  Future<void> generateOtp({
    required String phoneNumber,
    required String countryCode,
    String? email,
    OtpDeliveryChannel? channel,
  }) {
    return _apiService.generateOtp(
      phoneNumber: phoneNumber,
      countryCode: countryCode,
      email: email,
      channel: channel,
    );
  }

  Future<void> verifyOtp({
    required String otp,
    required String phoneNumber,
    String? email,
  }) async {
    final session = await _apiService.verifyOtp(
      otp: otp,
      phoneNumber: phoneNumber,
      email: email,
    );

    await _localDataSource.saveToken(session.authToken);
    await verifyLogin();
  }

  Future<void> logout() async {
    final token = await _localDataSource.getToken();
    await _clearToken();
    try {
      if (token != null && token.isNotEmpty) {
        await _apiService.logout(authToken: token);
      }
    } catch (_) {
      // Still logout locally if API fails
    }
  }

  Future<void> logoutOtherDevices() async {
    final token = await _localDataSource.getToken();
    if (token == null) return;
    await _apiService.logoutOtherDevices(authToken: token);
  }

  Future<void> resetPassword({required String email}) {
    return _apiService.resetPassword(email: email);
  }

  Future<Duration> verifyPassword(String password) {
    return _apiService.verifyPassword(password);
  }

  Future<void> deleteAccount() {
    return _apiService.deleteAccount();
  }

  Future<void> clearLocalSession() => _clearToken();

  /// Checks whether student profile data has been collected when enforced by institute settings.
  ///
  /// Delegates to [AuthApiService.checkStudentDataCollected]. Fails open on
  /// transient network or server errors to prevent blocking user entry; any
  /// truly incomplete profiles will be reactively caught by [AuthInterceptor] on
  /// subsequent API requests.
  Future<bool> checkStudentDataCollected({
    bool throwOnParallelLogin = false,
  }) async {
    return _apiService.checkStudentDataCollected(
      throwOnParallelLogin: throwOnParallelLogin,
    );
  }

  Future<void> _clearToken() async {
    await _localDataSource.clearToken();
  }

  /// Verifies the token against the /me/ endpoint to confirm there is no
  /// parallel login restriction active. If 403 with parallel_login_restriction
  /// is returned, a [ParallelLoginException] is thrown (the token is kept in
  /// storage so that LoginActivityScreen can use it).
  /// Any other error (network, server) is swallowed — the login proceeds normally.
  Future<void> verifyLogin() async {
    try {
      await _dataSource.getProfile();
    } on ApiException catch (e) {
      if (e.statusCode == 403 && _isParallelLoginRestriction(e.data)) {
        // Do NOT clear the token — it is valid and must remain in storage
        // so that LoginActivityScreen can use it to fetch and delete sessions.
        throw const ParallelLoginException();
      }
      // Any other error (network, etc.) — token is fine, allow login
    }
  }

  /// Checks whether the API error data indicates a parallel login restriction.
  /// Handles both [Map] and [String] response bodies — the server returns
  /// content-type: text/html for this error despite the body being JSON,
  /// causing Dio to store the response as a String rather than a parsed Map.
  static bool _isParallelLoginRestriction(dynamic data) {
    if (data is Map) {
      return data['error_code'] == 'parallel_login_restriction';
    }
    if (data is String) {
      return data.contains('parallel_login_restriction');
    }
    return false;
  }
}
