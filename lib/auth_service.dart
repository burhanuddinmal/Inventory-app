import 'package:google_sign_in/google_sign_in.dart';
import 'shared/utils/app_logger.dart';

class AuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'https://www.googleapis.com/auth/spreadsheets',
      'https://www.googleapis.com/auth/drive.readonly',
    ],
  );

  GoogleSignInAccount? _user;

  Future<GoogleSignInAccount?> restoreSession() async {
    try {
      AppLogger.d('Attempting signInSilently');
      _user = await _googleSignIn.signInSilently();
      AppLogger.i('restoreSession: user=${_user?.email}');
      return _user;
    } catch (e, st) {
      AppLogger.w('restoreSession failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<GoogleSignInAccount?> signIn() async {
    try {
      AppLogger.i('Initiating interactive Google sign-in');
      _user = await _googleSignIn.signIn();
      AppLogger.i('signIn result: ${_user?.email}');
      return _user;
    } catch (e, st) {
      AppLogger.e('signIn failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      _user = null;
      AppLogger.i('User signed out from Google');
    } catch (e, st) {
      AppLogger.w('signOut failed', error: e, stackTrace: st);
    }
  }

  Future<String?> getAccessToken() async {
    if (_user == null) {
      await restoreSession();
    }

    final auth = await _user?.authentication;
    AppLogger.d('getAccessToken: token present=${auth?.accessToken != null}');
    return auth?.accessToken;
  }

  Future<bool> isSignedIn() {
    return _googleSignIn.isSignedIn();
  }

  GoogleSignInAccount? get currentUser => _user;
}
