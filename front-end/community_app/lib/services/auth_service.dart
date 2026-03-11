/// A minimal auth abstraction for the Community Help app.
///
/// Currently returns stub user IDs so that the rest of the app can be built
/// and tested without a live Supabase Auth session.
///
/// TODO: Replace [currentUserId] with real Supabase Auth once sign-in screens
///       are added:
///
/// ```dart
/// import 'package:supabase_flutter/supabase_flutter.dart';
///
/// String? get currentUserId =>
///     Supabase.instance.client.auth.currentUser?.id;
/// ```
class AuthService {
  /// Singleton instance.
  static final AuthService instance = AuthService._();

  AuthService._();

  /// The UUID of the currently authenticated user.
  ///
  /// Returns a hard-coded stub ID for now.  Replace with real Supabase Auth
  /// integration when sign-in flows are implemented.
  String get currentUserId => 'stub-user-00000000-0000-0000-0000-000000000001';

  /// Whether a user is currently signed in.
  ///
  /// Always returns `true` while using the stub.
  bool get isSignedIn => true;
}
