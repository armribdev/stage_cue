part of 'google_drive_client.dart';

/// Authentificateur Google : OAuth via `google_sign_in` (mobile/macOS) ou
/// navigateur système (Windows/Linux), puis [GoogleDriveClient].
class GoogleDriveAuthenticator implements DriveAuthenticator {
  GoogleDriveAuthenticator({
    DriveAuthenticator? authenticator,
    DriveProfileStore? profileStore,
  }) : _delegate = authenticator ?? _createPlatformAuthenticator(),
       _profileStore = profileStore ?? const DriveProfileStore();

  final DriveAuthenticator _delegate;
  final DriveProfileStore _profileStore;

  /// Dernier profil connu, restauré depuis le disque au lancement. Sert de
  /// repli quand le délégué n'a pas encore résolu le profil (ex. hors-ligne),
  /// pour afficher immédiatement nom/e-mail/photo.
  DriveAccountProfile? _persistedProfile;

  static DriveAuthenticator _createPlatformAuthenticator() {
    if (Platform.isWindows || Platform.isLinux) {
      return GoogleDriveDesktopAuthenticator();
    }
    return _MobileGoogleDriveAuthenticator();
  }

  @override
  String? get accountEmail => accountProfile?.email;

  @override
  DriveAccountProfile? get accountProfile =>
      _delegate.accountProfile ?? _persistedProfile;

  /// Recopie le profil résolu par le délégué vers le cache mémoire + disque.
  /// Si le délégué n'a pas de profil (hors-ligne, id_token illisible), on
  /// restaure le dernier profil persisté pour conserver l'affichage.
  Future<void> _syncPersistedProfile() async {
    final current = _delegate.accountProfile;
    if (current == null) {
      _persistedProfile ??= await _profileStore.load();
      return;
    }
    if (current != _persistedProfile) {
      _persistedProfile = current;
      await _profileStore.save(current);
    }
  }

  @override
  Future<DriveClient?> connect() async {
    final DriveClient? client;
    try {
      client = await _delegate.connect();
    } catch (e) {
      SyncLog.driveSignInFailed(e);
      rethrow;
    }
    if (client == null) {
      SyncLog.driveSignInCancelled();
    } else {
      SyncLog.driveSignedIn();
    }
    await _syncPersistedProfile();
    return client;
  }

  @override
  Future<DriveClient?> connectSilently() async {
    final DriveClient? client;
    try {
      client = await _delegate.connectSilently();
    } catch (e) {
      SyncLog.driveSilentReconnectFailed(e);
      rethrow;
    }
    SyncLog.driveSilentReconnect(restored: client != null);
    await _syncPersistedProfile();
    return client;
  }

  @override
  Future<void> restoreAccountProfile() async {
    // Restaure d'abord le profil mis en cache pour un affichage immédiat, puis
    // laisse le délégué le rafraîchir (id_token local, sinon réseau).
    _persistedProfile ??= await _profileStore.load();
    await _delegate.restoreAccountProfile();
    await _syncPersistedProfile();
  }

  @override
  Future<void> refreshAccountProfile() async {
    await _delegate.refreshAccountProfile();
    await _syncPersistedProfile();
  }

  @override
  Future<void> signOut() async {
    await _delegate.signOut();
    SyncLog.driveSignedOut();
    _persistedProfile = null;
    await _profileStore.clear();
  }
}

/// OAuth via le plugin `google_sign_in` (Android, iOS, macOS).
class _MobileGoogleDriveAuthenticator implements DriveAuthenticator {
  _MobileGoogleDriveAuthenticator({gsi.GoogleSignIn? googleSignIn})
    : _googleSignIn =
          googleSignIn ??
          gsi.GoogleSignIn(
            scopes: const [
              drive.DriveApi.driveScope,
              drive.DriveApi.driveFileScope,
              drive.DriveApi.driveReadonlyScope,
            ],
          );

  final gsi.GoogleSignIn _googleSignIn;

  @override
  String? get accountEmail => accountProfile?.email;

  @override
  DriveAccountProfile? get accountProfile {
    final user = _googleSignIn.currentUser;
    if (user == null) {
      return null;
    }
    return DriveAccountProfile(
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
    );
  }

  Future<DriveClient?> _clientForCurrentUser() async {
    final authClient = await _googleSignIn.authenticatedClient();
    if (authClient == null) {
      return null;
    }
    return GoogleDriveClient(drive.DriveApi(authClient), authClient);
  }

  @override
  Future<DriveClient?> connect() async {
    final account = await _googleSignIn.signIn();
    if (account == null) {
      return null;
    }
    return _clientForCurrentUser();
  }

  @override
  Future<DriveClient?> connectSilently() async {
    final account = await _googleSignIn.signInSilently();
    if (account == null) {
      return null;
    }
    // google_sign_in met en cache l'access token OAuth (~1 h) et ne le
    // renouvelle pas de lui-même : sans purge, authenticatedClient() ré-emballe
    // le token périmé et le premier appel Drive échoue en 401 (« Access was
    // denied »). clearAuthCache() force l'émission silencieuse d'un token frais.
    await account.clearAuthCache();
    return _clientForCurrentUser();
  }

  @override
  Future<void> restoreAccountProfile() async {
    await refreshAccountProfile();
  }

  @override
  Future<void> refreshAccountProfile() async {
    await _googleSignIn.signInSilently();
  }

  @override
  Future<void> signOut() => _googleSignIn.signOut();
}
