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

/// OAuth via le plugin `google_sign_in` 7 (Android, iOS, macOS).
///
/// L'API 7 sépare l'authentification (qui est l'utilisateur) de l'autorisation
/// (jeton OAuth pour des scopes) : on garde donc nous-mêmes le compte courant,
/// et le jeton passe par `authorizationClient`.
class _MobileGoogleDriveAuthenticator implements DriveAuthenticator {
  _MobileGoogleDriveAuthenticator({gsi.GoogleSignIn? googleSignIn})
    : _googleSignIn = googleSignIn ?? gsi.GoogleSignIn.instance;

  static const _scopes = [
    drive.DriveApi.driveScope,
    drive.DriveApi.driveFileScope,
    drive.DriveApi.driveReadonlyScope,
  ];

  final gsi.GoogleSignIn _googleSignIn;

  /// `initialize` ne doit être appelé qu'une fois par processus.
  Future<void>? _initialized;

  gsi.GoogleSignInAccount? _currentUser;

  /// Client OAuth « Web » exigé par `google_sign_in` 7 sur Android (le projet
  /// n'a pas de `google-services.json`). Fourni par
  /// `--dart-define=GOOGLE_SERVER_CLIENT_ID=…` ; ignoré hors Android.
  static const _serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  Future<void> _ensureInitialized() =>
      _initialized ??= _googleSignIn.initialize(
        serverClientId: Platform.isAndroid && _serverClientId.isNotEmpty
            ? _serverClientId
            : null,
      );

  @override
  String? get accountEmail => accountProfile?.email;

  @override
  DriveAccountProfile? get accountProfile {
    final user = _currentUser;
    if (user == null) {
      return null;
    }
    return DriveAccountProfile(
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
    );
  }

  DriveClient _clientFor(gsi.GoogleSignInClientAuthorization authorization) {
    final authClient = authorization.authClient(scopes: _scopes);
    return GoogleDriveClient(drive.DriveApi(authClient), authClient);
  }

  @override
  Future<DriveClient?> connect() async {
    await _ensureInitialized();
    final gsi.GoogleSignInAccount account;
    try {
      account = await _googleSignIn.authenticate(scopeHint: _scopes);
    } on gsi.GoogleSignInException catch (e) {
      // Annulation par l'utilisateur : pas une erreur.
      if (e.code == gsi.GoogleSignInExceptionCode.canceled) {
        return null;
      }
      rethrow;
    }
    _currentUser = account;
    final authorization = await account.authorizationClient.authorizeScopes(
      _scopes,
    );
    return _clientFor(authorization);
  }

  @override
  Future<DriveClient?> connectSilently() async {
    await _ensureInitialized();
    final account = await _googleSignIn.attemptLightweightAuthentication();
    if (account == null) {
      return null;
    }
    _currentUser = account;
    final authorizationClient = account.authorizationClient;
    var authorization = await authorizationClient.authorizationForScopes(
      _scopes,
    );
    if (authorization == null) {
      // Il faudrait une interaction de l'utilisateur : pas de reconnexion
      // silencieuse possible.
      return null;
    }
    // Le jeton mis en cache (~1 h) n'est pas renouvelé de lui-même : sans purge,
    // le premier appel Drive échoue en 401 (« Access was denied »). On l'écarte
    // pour forcer l'émission silencieuse d'un jeton frais.
    await authorizationClient.clearAuthorizationToken(
      accessToken: authorization.accessToken,
    );
    authorization =
        await authorizationClient.authorizationForScopes(_scopes) ??
        authorization;
    return _clientFor(authorization);
  }

  @override
  Future<void> restoreAccountProfile() async {
    await refreshAccountProfile();
  }

  @override
  Future<void> refreshAccountProfile() async {
    await _ensureInitialized();
    _currentUser =
        await _googleSignIn.attemptLightweightAuthentication() ?? _currentUser;
  }

  @override
  Future<void> signOut() async {
    await _ensureInitialized();
    await _googleSignIn.signOut();
    _currentUser = null;
  }
}
