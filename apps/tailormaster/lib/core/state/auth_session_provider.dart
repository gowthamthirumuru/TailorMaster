import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'app_settings_provider.dart';

/// Authentication mode for the active TailorMaster session.
enum AuthMode { unauthenticated, guest, authenticated }

/// Active local (or future backend) tailor session.
///
/// Multi-tailor ready: `tailorId` serves as the unique tenant key that scopes
/// shop profile settings today and cloud/DB records in future backend phases.
@immutable
class AuthSession {
  const AuthSession({
    this.mode = AuthMode.unauthenticated,
    this.tailorId,
    this.identifier,
    this.displayName,
    this.signedInAt,
  });

  final AuthMode mode;
  final String? tailorId;
  final String? identifier;
  final String? displayName;
  final DateTime? signedInAt;

  bool get isSignedIn => mode != AuthMode.unauthenticated;
  bool get isGuest => mode == AuthMode.guest;
  bool get isAuthenticated => mode == AuthMode.authenticated;

  AuthSession copyWith({
    AuthMode? mode,
    String? tailorId,
    String? identifier,
    String? displayName,
    DateTime? signedInAt,
  }) => AuthSession(
    mode: mode ?? this.mode,
    tailorId: tailorId ?? this.tailorId,
    identifier: identifier ?? this.identifier,
    displayName: displayName ?? this.displayName,
    signedInAt: signedInAt ?? this.signedInAt,
  );
}

/// Abstract auth gateway so real authentication (Firebase Auth / Phone OTP /
/// Supabase / custom REST API) can replace [LocalMockAuthGateway] in one file
/// without modifying any UI screens.
abstract interface class AuthGateway {
  Future<AuthSession> signIn({
    required String identifier,
    required String password,
    required bool isSignUp,
  });

  Future<AuthSession> continueAsGuest();

  Future<void> signOut();
}

/// Deterministic offline UI-only gateway used while real backend auth is deferred.
class LocalMockAuthGateway implements AuthGateway {
  LocalMockAuthGateway({SharedPreferences? prefs}) : _prefs = prefs;

  final SharedPreferences? _prefs;
  static const _kKnownAccounts = 'tm_known_tailor_accounts';
  static const _uuid = Uuid();

  Map<String, String> _loadKnownAccounts() {
    final raw = _prefs?.getString(_kKnownAccounts);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveKnownAccounts(Map<String, String> map) async {
    await _prefs?.setString(_kKnownAccounts, jsonEncode(map));
  }

  @override
  Future<AuthSession> signIn({
    required String identifier,
    required String password,
    required bool isSignUp,
  }) async {
    final normalized = identifier.trim().toLowerCase();
    final known = _loadKnownAccounts();
    // Re-use the same tailorId for returning identifiers so their saved Shop
    // Profile loads straight back up after signing out and back in.
    final tailorId = known[normalized] ?? _uuid.v4();
    if (!known.containsKey(normalized)) {
      known[normalized] = tailorId;
      await _saveKnownAccounts(known);
    }
    return AuthSession(
      mode: AuthMode.authenticated,
      tailorId: tailorId,
      identifier: identifier.trim(),
      signedInAt: DateTime.now(),
    );
  }

  @override
  Future<AuthSession> continueAsGuest() async => AuthSession(
    mode: AuthMode.guest,
    tailorId: 'guest',
    displayName: 'Guest',
    signedInAt: DateTime.now(),
  );

  @override
  Future<void> signOut() async {}
}

final authGatewayProvider = Provider<AuthGateway>(
  (ref) => LocalMockAuthGateway(prefs: ref.watch(sharedPreferencesProvider)),
);

class AuthSessionNotifier extends Notifier<AuthSession> {
  static const _kMode = 'tm_auth_mode';
  static const _kTailorId = 'tm_auth_tailor_id';
  static const _kIdentifier = 'tm_auth_identifier';
  static const _kDisplayName = 'tm_auth_display_name';
  static const _kSignedInAt = 'tm_auth_signed_in_at';

  SharedPreferences? get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AuthSession build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    if (prefs == null) return const AuthSession();

    final modeName = prefs.getString(_kMode);
    final mode = AuthMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => AuthMode.unauthenticated,
    );
    if (mode == AuthMode.unauthenticated) return const AuthSession();

    final rawDate = prefs.getString(_kSignedInAt);
    return AuthSession(
      mode: mode,
      tailorId: prefs.getString(_kTailorId),
      identifier: prefs.getString(_kIdentifier),
      displayName: prefs.getString(_kDisplayName),
      signedInAt: rawDate == null ? null : DateTime.tryParse(rawDate),
    );
  }

  Future<void> _persist(AuthSession session) async {
    state = session;
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(_kMode, session.mode.name);
    if (session.tailorId != null) {
      await prefs.setString(_kTailorId, session.tailorId!);
    } else {
      await prefs.remove(_kTailorId);
    }
    if (session.identifier != null) {
      await prefs.setString(_kIdentifier, session.identifier!);
    } else {
      await prefs.remove(_kIdentifier);
    }
    if (session.displayName != null) {
      await prefs.setString(_kDisplayName, session.displayName!);
    } else {
      await prefs.remove(_kDisplayName);
    }
    if (session.signedInAt != null) {
      await prefs.setString(_kSignedInAt, session.signedInAt!.toIso8601String());
    } else {
      await prefs.remove(_kSignedInAt);
    }
  }

  Future<void> signInMock({
    required String identifier,
    required String password,
    required bool isSignUp,
  }) async {
    final session = await ref
        .read(authGatewayProvider)
        .signIn(identifier: identifier, password: password, isSignUp: isSignUp);
    await _persist(session);
  }

  Future<void> continueAsGuest() async {
    final session = await ref.read(authGatewayProvider).continueAsGuest();
    await _persist(session);
  }

  /// Signs out locally while keeping saved customer records, drafts, and
  /// per-account Shop Profiles intact on this device.
  Future<void> signOut() async {
    await ref.read(authGatewayProvider).signOut();
    await _persist(const AuthSession());
  }
}

final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthSession>(
  AuthSessionNotifier.new,
);
