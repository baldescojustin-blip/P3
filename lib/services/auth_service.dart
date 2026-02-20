import 'package:supabase_flutter/supabase_flutter.dart';

/// Authentication service for TriageNaga — Citizen Report Triage System
/// Naga City BDRRMC · Barangay Triangulo
class AuthService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // ── Login ────────────────────────────────────────────────────────────────────
  static Future<bool> login(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response.session != null;
    } on AuthException catch (e) {
      _log('Login AuthException', e.message);
      return false;
    } catch (e) {
      _log('Login unexpected error', e.toString());
      return false;
    }
  }

  // ── Register ─────────────────────────────────────────────────────────────────
  /// Registers a new user and stores profile metadata.
  /// [role] should be either 'community_member' or 'barangay_official'.
  static Future<bool> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String username,
    String role = 'community_member',
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'username':   username,
          'first_name': firstName,
          'last_name':  lastName,
          'role':       role,          // stored in user_metadata
          'barangay':   'Triangulo',   // default barangay for this deployment
        },
      );
      return response.user != null;
    } on AuthException {
      // Rethrown so register.dart can surface the exact Supabase error message
      rethrow;
    } catch (e) {
      _log('Register unexpected error', e.toString());
      return false;
    }
  }

  // ── Logout ───────────────────────────────────────────────────────────────────
  static Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  // ── Session check ─────────────────────────────────────────────────────────────
  static Future<bool> isLoggedIn() async {
    return _supabase.auth.currentSession != null;
  }

  // ── User metadata ─────────────────────────────────────────────────────────────
  /// Returns the full metadata map stored at sign-up:
  /// username, first_name, last_name, role, barangay
  static Map<String, dynamic>? getUserData() {
    return _supabase.auth.currentUser?.userMetadata;
  }

  /// Convenience getters for the most-used fields
  static String get username   => getUserData()?['username']   ?? 'User';
  static String get firstName  => getUserData()?['first_name'] ?? '';
  static String get lastName   => getUserData()?['last_name']  ?? '';
  static String get fullName   => '$firstName $lastName'.trim();
  static String get role       => getUserData()?['role']       ?? 'community_member';
  static String get barangay   => getUserData()?['barangay']   ?? 'Triangulo';
  static bool   get isOfficial => role == 'barangay_official';

  /// Returns the current Supabase user ID (UUID), useful for report ownership
  static String? get userId => _supabase.auth.currentUser?.id;

  // ── Auth state stream ─────────────────────────────────────────────────────────
  /// Listen to sign-in / sign-out events anywhere in the app:
  ///   AuthService.onAuthChange.listen((state) { ... });
  static Stream<AuthState> get onAuthChange =>
      _supabase.auth.onAuthStateChange;

  // ── Internal ──────────────────────────────────────────────────────────────────
  static void _log(String tag, String msg) {
    // Replace with a proper logger package in production (e.g. `logger`)
    // ignore: avoid_print
    assert(() { print('[AuthService] $tag: $msg'); return true; }());
  }
}