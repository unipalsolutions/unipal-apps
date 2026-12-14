import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:unipal_api/unipal_api.dart';

import 'config.dart';

/// Signed-in state: the API token (kept in the platform keychain), the user, the company the app
/// works in, the app language and a newer build if one is published. Screens read it through [SessionScope].
class SessionController extends ChangeNotifier {
  SessionController({UnipalApi? api, FlutterSecureStorage? storage})
    : api = api ?? UnipalApi(baseUrl: apiUrl),
      _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'unipal.token';
  static const _languageKey = 'unipal.language';

  final UnipalApi api;
  final FlutterSecureStorage _storage;

  Me? _me;
  Company? _company;
  String _language = 'ar';
  AppRelease? _update;
  String _version = '';

  User? get user => _me?.user;
  Company? get company => _company;
  bool get signedIn => _me != null;

  /// ar or en.
  String get language => _language;
  Locale get locale => Locale(_language);

  /// A newer published build than the one running, or null.
  AppRelease? get update => _update;

  /// The running version, e.g. 1.0.0 (3).
  String get version => _version;

  /// Picks up the saved language and token at startup. A token the API no longer accepts is discarded.
  Future<void> restore() async {
    _language = await _storage.read(key: _languageKey) ?? _language;
    final token = await _storage.read(key: _tokenKey);
    if (token == null) return;
    api.token = token;
    try {
      await _load();
    } on ApiException catch (e) {
      if (e.isUnauthorized) await _clear();
    } catch (_) {
      // Offline at startup: keep the token; the sign-in screen shows until the API answers.
    }
  }

  Future<void> login(String email, String password) async {
    final result = await api.login(email, password, deviceName: _deviceName());
    await _storage.write(key: _tokenKey, value: result.token);
    await _load();
  }

  Future<void> logout() async {
    try {
      await api.logout();
    } catch (_) {
      // Signing out locally must work even when the API is unreachable.
    }
    await _clear();
  }

  Future<void> setLanguage(String language) async {
    if (language == _language) return;
    _language = language;
    await _storage.write(key: _languageKey, value: language);
    notifyListeners();
  }

  /// Asks the API for the newest Android build and keeps it in [update] when it is newer than this one.
  /// Returns whether one is available. Failures are ignored: an update check must never block work.
  Future<bool> checkForUpdate() async {
    try {
      final info = await PackageInfo.fromPlatform();
      _version = '${info.version} (${info.buildNumber})';
      final latest = await api.latestRelease('android');
      final current = int.tryParse(info.buildNumber) ?? 0;
      _update = latest != null && latest.buildNumber > current ? latest : null;
      notifyListeners();
    } catch (_) {}
    return _update != null;
  }

  /// Runs an API call and signs out if the token was revoked or expired.
  Future<T> guard<T>(Future<T> Function(UnipalApi api) call) async {
    try {
      return await call(api);
    } on ApiException catch (e) {
      if (e.isUnauthorized) await _clear();
      rethrow;
    }
  }

  Future<void> _load() async {
    _me = await api.me();
    final companies = _me!.companies;
    _company =
        companies.where((c) => c.slug == companySlug).firstOrNull ??
        companies.where((c) => !c.isParent).firstOrNull ??
        companies.firstOrNull;
    notifyListeners();
    checkForUpdate();
  }

  Future<void> _clear() async {
    api.token = null;
    _me = null;
    _company = null;
    await _storage.delete(key: _tokenKey);
    notifyListeners();
  }

  static String _deviceName() {
    if (kIsWeb) return 'web';
    return 'unipal-${Platform.operatingSystem}';
  }
}

class SessionScope extends InheritedNotifier<SessionController> {
  const SessionScope({super.key, required SessionController session, required super.child}) : super(notifier: session);

  static SessionController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}
