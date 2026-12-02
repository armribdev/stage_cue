// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $LibrariesTable extends Libraries
    with TableInfo<$LibrariesTable, Library> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibrariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localRootPathMeta = const VerificationMeta(
    'localRootPath',
  );
  @override
  late final GeneratedColumn<String> localRootPath = GeneratedColumn<String>(
    'local_root_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _driveFolderIdMeta = const VerificationMeta(
    'driveFolderId',
  );
  @override
  late final GeneratedColumn<String> driveFolderId = GeneratedColumn<String>(
    'drive_folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _drivePathMeta = const VerificationMeta(
    'drivePath',
  );
  @override
  late final GeneratedColumn<String> drivePath = GeneratedColumn<String>(
    'drive_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerEmailMeta = const VerificationMeta(
    'ownerEmail',
  );
  @override
  late final GeneratedColumn<String> ownerEmail = GeneratedColumn<String>(
    'owner_email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sharedDriveIdMeta = const VerificationMeta(
    'sharedDriveId',
  );
  @override
  late final GeneratedColumn<String> sharedDriveId = GeneratedColumn<String>(
    'shared_drive_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedRevisionMeta =
      const VerificationMeta('lastSyncedRevision');
  @override
  late final GeneratedColumn<int> lastSyncedRevision = GeneratedColumn<int>(
    'last_synced_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _autoDownloadMeta = const VerificationMeta(
    'autoDownload',
  );
  @override
  late final GeneratedColumn<bool> autoDownload = GeneratedColumn<bool>(
    'auto_download',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_download" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _driveChangeTokenMeta = const VerificationMeta(
    'driveChangeToken',
  );
  @override
  late final GeneratedColumn<String> driveChangeToken = GeneratedColumn<String>(
    'drive_change_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastFullScanAtMeta = const VerificationMeta(
    'lastFullScanAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastFullScanAt =
      GeneratedColumn<DateTime>(
        'last_full_scan_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    localRootPath,
    driveFolderId,
    drivePath,
    ownerEmail,
    sharedDriveId,
    lastSyncedRevision,
    lastSyncedAt,
    createdAt,
    autoDownload,
    driveChangeToken,
    lastFullScanAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'libraries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Library> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('local_root_path')) {
      context.handle(
        _localRootPathMeta,
        localRootPath.isAcceptableOrUnknown(
          data['local_root_path']!,
          _localRootPathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localRootPathMeta);
    }
    if (data.containsKey('drive_folder_id')) {
      context.handle(
        _driveFolderIdMeta,
        driveFolderId.isAcceptableOrUnknown(
          data['drive_folder_id']!,
          _driveFolderIdMeta,
        ),
      );
    }
    if (data.containsKey('drive_path')) {
      context.handle(
        _drivePathMeta,
        drivePath.isAcceptableOrUnknown(data['drive_path']!, _drivePathMeta),
      );
    }
    if (data.containsKey('owner_email')) {
      context.handle(
        _ownerEmailMeta,
        ownerEmail.isAcceptableOrUnknown(data['owner_email']!, _ownerEmailMeta),
      );
    }
    if (data.containsKey('shared_drive_id')) {
      context.handle(
        _sharedDriveIdMeta,
        sharedDriveId.isAcceptableOrUnknown(
          data['shared_drive_id']!,
          _sharedDriveIdMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_revision')) {
      context.handle(
        _lastSyncedRevisionMeta,
        lastSyncedRevision.isAcceptableOrUnknown(
          data['last_synced_revision']!,
          _lastSyncedRevisionMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('auto_download')) {
      context.handle(
        _autoDownloadMeta,
        autoDownload.isAcceptableOrUnknown(
          data['auto_download']!,
          _autoDownloadMeta,
        ),
      );
    }
    if (data.containsKey('drive_change_token')) {
      context.handle(
        _driveChangeTokenMeta,
        driveChangeToken.isAcceptableOrUnknown(
          data['drive_change_token']!,
          _driveChangeTokenMeta,
        ),
      );
    }
    if (data.containsKey('last_full_scan_at')) {
      context.handle(
        _lastFullScanAtMeta,
        lastFullScanAt.isAcceptableOrUnknown(
          data['last_full_scan_at']!,
          _lastFullScanAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Library map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Library(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      localRootPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_root_path'],
      )!,
      driveFolderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drive_folder_id'],
      ),
      drivePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drive_path'],
      ),
      ownerEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_email'],
      ),
      sharedDriveId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shared_drive_id'],
      ),
      lastSyncedRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_synced_revision'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      autoDownload: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_download'],
      )!,
      driveChangeToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drive_change_token'],
      ),
      lastFullScanAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_full_scan_at'],
      ),
    );
  }

  @override
  $LibrariesTable createAlias(String alias) {
    return $LibrariesTable(attachedDatabase, alias);
  }
}

class Library extends DataClass implements Insertable<Library> {
  final int id;
  final String name;
  final String localRootPath;
  final String? driveFolderId;

  /// Chemin relatif dans Drive (sans e-mail propriétaire).
  final String? drivePath;

  /// E-mail du propriétaire du dossier Drive lié.
  final String? ownerEmail;

  /// Drive d'équipe parent, si le dossier est dans un drive partagé.
  final String? sharedDriveId;
  final int lastSyncedRevision;
  final DateTime? lastSyncedAt;
  final DateTime createdAt;

  /// Si true, les nouveaux fichiers indexés sont téléchargés automatiquement.
  final bool autoDownload;

  /// Jeton de reprise du parcours des changements Drive (`changes.list`).
  /// `null` = jamais scanné, ou jeton invalidé → prochain lancement en scan
  /// complet. Opaque : à ne comparer ni ordonner, seulement transmettre.
  final String? driveChangeToken;

  /// Date du dernier scan COMPLET de l'arborescence Drive.
  ///
  /// Le parcours incrémental n'élague jamais par différence d'ensembles : il ne
  /// retire que ce que Drive lui signale explicitement. Il peut donc accumuler
  /// une dérive (changement manqué, delta partiellement applicable). Ce champ
  /// borne cette dérive en forçant un scan complet périodique. Horloge LOCALE
  /// des deux côtés de la comparaison — jamais opposée à une horloge serveur.
  final DateTime? lastFullScanAt;
  const Library({
    required this.id,
    required this.name,
    required this.localRootPath,
    this.driveFolderId,
    this.drivePath,
    this.ownerEmail,
    this.sharedDriveId,
    required this.lastSyncedRevision,
    this.lastSyncedAt,
    required this.createdAt,
    required this.autoDownload,
    this.driveChangeToken,
    this.lastFullScanAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['local_root_path'] = Variable<String>(localRootPath);
    if (!nullToAbsent || driveFolderId != null) {
      map['drive_folder_id'] = Variable<String>(driveFolderId);
    }
    if (!nullToAbsent || drivePath != null) {
      map['drive_path'] = Variable<String>(drivePath);
    }
    if (!nullToAbsent || ownerEmail != null) {
      map['owner_email'] = Variable<String>(ownerEmail);
    }
    if (!nullToAbsent || sharedDriveId != null) {
      map['shared_drive_id'] = Variable<String>(sharedDriveId);
    }
    map['last_synced_revision'] = Variable<int>(lastSyncedRevision);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['auto_download'] = Variable<bool>(autoDownload);
    if (!nullToAbsent || driveChangeToken != null) {
      map['drive_change_token'] = Variable<String>(driveChangeToken);
    }
    if (!nullToAbsent || lastFullScanAt != null) {
      map['last_full_scan_at'] = Variable<DateTime>(lastFullScanAt);
    }
    return map;
  }

  LibrariesCompanion toCompanion(bool nullToAbsent) {
    return LibrariesCompanion(
      id: Value(id),
      name: Value(name),
      localRootPath: Value(localRootPath),
      driveFolderId: driveFolderId == null && nullToAbsent
          ? const Value.absent()
          : Value(driveFolderId),
      drivePath: drivePath == null && nullToAbsent
          ? const Value.absent()
          : Value(drivePath),
      ownerEmail: ownerEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerEmail),
      sharedDriveId: sharedDriveId == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedDriveId),
      lastSyncedRevision: Value(lastSyncedRevision),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      createdAt: Value(createdAt),
      autoDownload: Value(autoDownload),
      driveChangeToken: driveChangeToken == null && nullToAbsent
          ? const Value.absent()
          : Value(driveChangeToken),
      lastFullScanAt: lastFullScanAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFullScanAt),
    );
  }

  factory Library.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Library(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      localRootPath: serializer.fromJson<String>(json['localRootPath']),
      driveFolderId: serializer.fromJson<String?>(json['driveFolderId']),
      drivePath: serializer.fromJson<String?>(json['drivePath']),
      ownerEmail: serializer.fromJson<String?>(json['ownerEmail']),
      sharedDriveId: serializer.fromJson<String?>(json['sharedDriveId']),
      lastSyncedRevision: serializer.fromJson<int>(json['lastSyncedRevision']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      autoDownload: serializer.fromJson<bool>(json['autoDownload']),
      driveChangeToken: serializer.fromJson<String?>(json['driveChangeToken']),
      lastFullScanAt: serializer.fromJson<DateTime?>(json['lastFullScanAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'localRootPath': serializer.toJson<String>(localRootPath),
      'driveFolderId': serializer.toJson<String?>(driveFolderId),
      'drivePath': serializer.toJson<String?>(drivePath),
      'ownerEmail': serializer.toJson<String?>(ownerEmail),
      'sharedDriveId': serializer.toJson<String?>(sharedDriveId),
      'lastSyncedRevision': serializer.toJson<int>(lastSyncedRevision),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'autoDownload': serializer.toJson<bool>(autoDownload),
      'driveChangeToken': serializer.toJson<String?>(driveChangeToken),
      'lastFullScanAt': serializer.toJson<DateTime?>(lastFullScanAt),
    };
  }

  Library copyWith({
    int? id,
    String? name,
    String? localRootPath,
    Value<String?> driveFolderId = const Value.absent(),
    Value<String?> drivePath = const Value.absent(),
    Value<String?> ownerEmail = const Value.absent(),
    Value<String?> sharedDriveId = const Value.absent(),
    int? lastSyncedRevision,
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    DateTime? createdAt,
    bool? autoDownload,
    Value<String?> driveChangeToken = const Value.absent(),
    Value<DateTime?> lastFullScanAt = const Value.absent(),
  }) => Library(
    id: id ?? this.id,
    name: name ?? this.name,
    localRootPath: localRootPath ?? this.localRootPath,
    driveFolderId: driveFolderId.present
        ? driveFolderId.value
        : this.driveFolderId,
    drivePath: drivePath.present ? drivePath.value : this.drivePath,
    ownerEmail: ownerEmail.present ? ownerEmail.value : this.ownerEmail,
    sharedDriveId: sharedDriveId.present
        ? sharedDriveId.value
        : this.sharedDriveId,
    lastSyncedRevision: lastSyncedRevision ?? this.lastSyncedRevision,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    createdAt: createdAt ?? this.createdAt,
    autoDownload: autoDownload ?? this.autoDownload,
    driveChangeToken: driveChangeToken.present
        ? driveChangeToken.value
        : this.driveChangeToken,
    lastFullScanAt: lastFullScanAt.present
        ? lastFullScanAt.value
        : this.lastFullScanAt,
  );
  Library copyWithCompanion(LibrariesCompanion data) {
    return Library(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      localRootPath: data.localRootPath.present
          ? data.localRootPath.value
          : this.localRootPath,
      driveFolderId: data.driveFolderId.present
          ? data.driveFolderId.value
          : this.driveFolderId,
      drivePath: data.drivePath.present ? data.drivePath.value : this.drivePath,
      ownerEmail: data.ownerEmail.present
          ? data.ownerEmail.value
          : this.ownerEmail,
      sharedDriveId: data.sharedDriveId.present
          ? data.sharedDriveId.value
          : this.sharedDriveId,
      lastSyncedRevision: data.lastSyncedRevision.present
          ? data.lastSyncedRevision.value
          : this.lastSyncedRevision,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      autoDownload: data.autoDownload.present
          ? data.autoDownload.value
          : this.autoDownload,
      driveChangeToken: data.driveChangeToken.present
          ? data.driveChangeToken.value
          : this.driveChangeToken,
      lastFullScanAt: data.lastFullScanAt.present
          ? data.lastFullScanAt.value
          : this.lastFullScanAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Library(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('localRootPath: $localRootPath, ')
          ..write('driveFolderId: $driveFolderId, ')
          ..write('drivePath: $drivePath, ')
          ..write('ownerEmail: $ownerEmail, ')
          ..write('sharedDriveId: $sharedDriveId, ')
          ..write('lastSyncedRevision: $lastSyncedRevision, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('autoDownload: $autoDownload, ')
          ..write('driveChangeToken: $driveChangeToken, ')
          ..write('lastFullScanAt: $lastFullScanAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    localRootPath,
    driveFolderId,
    drivePath,
    ownerEmail,
    sharedDriveId,
    lastSyncedRevision,
    lastSyncedAt,
    createdAt,
    autoDownload,
    driveChangeToken,
    lastFullScanAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Library &&
          other.id == this.id &&
          other.name == this.name &&
          other.localRootPath == this.localRootPath &&
          other.driveFolderId == this.driveFolderId &&
          other.drivePath == this.drivePath &&
          other.ownerEmail == this.ownerEmail &&
          other.sharedDriveId == this.sharedDriveId &&
          other.lastSyncedRevision == this.lastSyncedRevision &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.createdAt == this.createdAt &&
          other.autoDownload == this.autoDownload &&
          other.driveChangeToken == this.driveChangeToken &&
          other.lastFullScanAt == this.lastFullScanAt);
}

class LibrariesCompanion extends UpdateCompanion<Library> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> localRootPath;
  final Value<String?> driveFolderId;
  final Value<String?> drivePath;
  final Value<String?> ownerEmail;
  final Value<String?> sharedDriveId;
  final Value<int> lastSyncedRevision;
  final Value<DateTime?> lastSyncedAt;
  final Value<DateTime> createdAt;
  final Value<bool> autoDownload;
  final Value<String?> driveChangeToken;
  final Value<DateTime?> lastFullScanAt;
  const LibrariesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.localRootPath = const Value.absent(),
    this.driveFolderId = const Value.absent(),
    this.drivePath = const Value.absent(),
    this.ownerEmail = const Value.absent(),
    this.sharedDriveId = const Value.absent(),
    this.lastSyncedRevision = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.autoDownload = const Value.absent(),
    this.driveChangeToken = const Value.absent(),
    this.lastFullScanAt = const Value.absent(),
  });
  LibrariesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String localRootPath,
    this.driveFolderId = const Value.absent(),
    this.drivePath = const Value.absent(),
    this.ownerEmail = const Value.absent(),
    this.sharedDriveId = const Value.absent(),
    this.lastSyncedRevision = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.autoDownload = const Value.absent(),
    this.driveChangeToken = const Value.absent(),
    this.lastFullScanAt = const Value.absent(),
  }) : name = Value(name),
       localRootPath = Value(localRootPath);
  static Insertable<Library> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? localRootPath,
    Expression<String>? driveFolderId,
    Expression<String>? drivePath,
    Expression<String>? ownerEmail,
    Expression<String>? sharedDriveId,
    Expression<int>? lastSyncedRevision,
    Expression<DateTime>? lastSyncedAt,
    Expression<DateTime>? createdAt,
    Expression<bool>? autoDownload,
    Expression<String>? driveChangeToken,
    Expression<DateTime>? lastFullScanAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (localRootPath != null) 'local_root_path': localRootPath,
      if (driveFolderId != null) 'drive_folder_id': driveFolderId,
      if (drivePath != null) 'drive_path': drivePath,
      if (ownerEmail != null) 'owner_email': ownerEmail,
      if (sharedDriveId != null) 'shared_drive_id': sharedDriveId,
      if (lastSyncedRevision != null)
        'last_synced_revision': lastSyncedRevision,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (autoDownload != null) 'auto_download': autoDownload,
      if (driveChangeToken != null) 'drive_change_token': driveChangeToken,
      if (lastFullScanAt != null) 'last_full_scan_at': lastFullScanAt,
    });
  }

  LibrariesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? localRootPath,
    Value<String?>? driveFolderId,
    Value<String?>? drivePath,
    Value<String?>? ownerEmail,
    Value<String?>? sharedDriveId,
    Value<int>? lastSyncedRevision,
    Value<DateTime?>? lastSyncedAt,
    Value<DateTime>? createdAt,
    Value<bool>? autoDownload,
    Value<String?>? driveChangeToken,
    Value<DateTime?>? lastFullScanAt,
  }) {
    return LibrariesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      localRootPath: localRootPath ?? this.localRootPath,
      driveFolderId: driveFolderId ?? this.driveFolderId,
      drivePath: drivePath ?? this.drivePath,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      sharedDriveId: sharedDriveId ?? this.sharedDriveId,
      lastSyncedRevision: lastSyncedRevision ?? this.lastSyncedRevision,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      createdAt: createdAt ?? this.createdAt,
      autoDownload: autoDownload ?? this.autoDownload,
      driveChangeToken: driveChangeToken ?? this.driveChangeToken,
      lastFullScanAt: lastFullScanAt ?? this.lastFullScanAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (localRootPath.present) {
      map['local_root_path'] = Variable<String>(localRootPath.value);
    }
    if (driveFolderId.present) {
      map['drive_folder_id'] = Variable<String>(driveFolderId.value);
    }
    if (drivePath.present) {
      map['drive_path'] = Variable<String>(drivePath.value);
    }
    if (ownerEmail.present) {
      map['owner_email'] = Variable<String>(ownerEmail.value);
    }
    if (sharedDriveId.present) {
      map['shared_drive_id'] = Variable<String>(sharedDriveId.value);
    }
    if (lastSyncedRevision.present) {
      map['last_synced_revision'] = Variable<int>(lastSyncedRevision.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (autoDownload.present) {
      map['auto_download'] = Variable<bool>(autoDownload.value);
    }
    if (driveChangeToken.present) {
      map['drive_change_token'] = Variable<String>(driveChangeToken.value);
    }
    if (lastFullScanAt.present) {
      map['last_full_scan_at'] = Variable<DateTime>(lastFullScanAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibrariesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('localRootPath: $localRootPath, ')
          ..write('driveFolderId: $driveFolderId, ')
          ..write('drivePath: $drivePath, ')
          ..write('ownerEmail: $ownerEmail, ')
          ..write('sharedDriveId: $sharedDriveId, ')
          ..write('lastSyncedRevision: $lastSyncedRevision, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('autoDownload: $autoDownload, ')
          ..write('driveChangeToken: $driveChangeToken, ')
          ..write('lastFullScanAt: $lastFullScanAt')
          ..write(')'))
        .toString();
  }
}

class $LibraryFoldersTable extends LibraryFolders
    with TableInfo<$LibraryFoldersTable, LibraryFolder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryFoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _libraryIdMeta = const VerificationMeta(
    'libraryId',
  );
  @override
  late final GeneratedColumn<int> libraryId = GeneratedColumn<int>(
    'library_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libraries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _driveFolderIdMeta = const VerificationMeta(
    'driveFolderId',
  );
  @override
  late final GeneratedColumn<String> driveFolderId = GeneratedColumn<String>(
    'drive_folder_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastSyncedRevisionMeta =
      const VerificationMeta('lastSyncedRevision');
  @override
  late final GeneratedColumn<int> lastSyncedRevision = GeneratedColumn<int>(
    'last_synced_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manifestProbeTokenMeta =
      const VerificationMeta('manifestProbeToken');
  @override
  late final GeneratedColumn<String> manifestProbeToken =
      GeneratedColumn<String>(
        'manifest_probe_token',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    libraryId,
    driveFolderId,
    relativePath,
    lastSyncedRevision,
    lastSyncedAt,
    manifestProbeToken,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryFolder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('library_id')) {
      context.handle(
        _libraryIdMeta,
        libraryId.isAcceptableOrUnknown(data['library_id']!, _libraryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libraryIdMeta);
    }
    if (data.containsKey('drive_folder_id')) {
      context.handle(
        _driveFolderIdMeta,
        driveFolderId.isAcceptableOrUnknown(
          data['drive_folder_id']!,
          _driveFolderIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_driveFolderIdMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_revision')) {
      context.handle(
        _lastSyncedRevisionMeta,
        lastSyncedRevision.isAcceptableOrUnknown(
          data['last_synced_revision']!,
          _lastSyncedRevisionMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('manifest_probe_token')) {
      context.handle(
        _manifestProbeTokenMeta,
        manifestProbeToken.isAcceptableOrUnknown(
          data['manifest_probe_token']!,
          _manifestProbeTokenMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {libraryId, driveFolderId},
  ];
  @override
  LibraryFolder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryFolder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      libraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}library_id'],
      )!,
      driveFolderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drive_folder_id'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      lastSyncedRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_synced_revision'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
      manifestProbeToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manifest_probe_token'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LibraryFoldersTable createAlias(String alias) {
    return $LibraryFoldersTable(attachedDatabase, alias);
  }
}

class LibraryFolder extends DataClass implements Insertable<LibraryFolder> {
  final int id;
  final int libraryId;

  /// Identifiant du dossier Drive (immuable) — ancre de l'emplacement de la BDD.
  final String driveFolderId;

  /// Chemin du dossier relatif à la racine de la bibliothèque ('' = racine).
  final String relativePath;

  /// Révision de snapshot connue pour CE dossier (bookkeeping par-dossier).
  final int lastSyncedRevision;
  final DateTime? lastSyncedAt;

  /// Jeton de sonde du manifest au dernier pull CONCLUANT de ce nœud (fusionné
  /// ou constaté à jour) : le `modifiedTime` Drive sérialisé en ISO-8601 UTC.
  /// Le pull s'en sert pour ne pas retélécharger un manifest inchangé — le
  /// listing groupé ramène déjà ce champ gratuitement.
  ///
  /// **Texte et non `dateTime()` à dessein.** C'est une clé de cache opaque, que
  /// l'on ne compare que par égalité, jamais par ordre. Une colonne `dateTime()`
  /// serait un piège : Drift la stocke en secondes epoch (la précision
  /// milliseconde de Drive serait perdue) et la relit en heure LOCALE, alors que
  /// Drive émet de l'UTC — `==` sur `DateTime` distinguant les deux fuseaux, la
  /// comparaison échouerait toujours et le cache ne servirait jamais, sans que
  /// rien ne le signale. `null` = jamais sondé → on télécharge.
  final String? manifestProbeToken;
  final DateTime createdAt;
  const LibraryFolder({
    required this.id,
    required this.libraryId,
    required this.driveFolderId,
    required this.relativePath,
    required this.lastSyncedRevision,
    this.lastSyncedAt,
    this.manifestProbeToken,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['library_id'] = Variable<int>(libraryId);
    map['drive_folder_id'] = Variable<String>(driveFolderId);
    map['relative_path'] = Variable<String>(relativePath);
    map['last_synced_revision'] = Variable<int>(lastSyncedRevision);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    if (!nullToAbsent || manifestProbeToken != null) {
      map['manifest_probe_token'] = Variable<String>(manifestProbeToken);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LibraryFoldersCompanion toCompanion(bool nullToAbsent) {
    return LibraryFoldersCompanion(
      id: Value(id),
      libraryId: Value(libraryId),
      driveFolderId: Value(driveFolderId),
      relativePath: Value(relativePath),
      lastSyncedRevision: Value(lastSyncedRevision),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      manifestProbeToken: manifestProbeToken == null && nullToAbsent
          ? const Value.absent()
          : Value(manifestProbeToken),
      createdAt: Value(createdAt),
    );
  }

  factory LibraryFolder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryFolder(
      id: serializer.fromJson<int>(json['id']),
      libraryId: serializer.fromJson<int>(json['libraryId']),
      driveFolderId: serializer.fromJson<String>(json['driveFolderId']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      lastSyncedRevision: serializer.fromJson<int>(json['lastSyncedRevision']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      manifestProbeToken: serializer.fromJson<String?>(
        json['manifestProbeToken'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'libraryId': serializer.toJson<int>(libraryId),
      'driveFolderId': serializer.toJson<String>(driveFolderId),
      'relativePath': serializer.toJson<String>(relativePath),
      'lastSyncedRevision': serializer.toJson<int>(lastSyncedRevision),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'manifestProbeToken': serializer.toJson<String?>(manifestProbeToken),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LibraryFolder copyWith({
    int? id,
    int? libraryId,
    String? driveFolderId,
    String? relativePath,
    int? lastSyncedRevision,
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    Value<String?> manifestProbeToken = const Value.absent(),
    DateTime? createdAt,
  }) => LibraryFolder(
    id: id ?? this.id,
    libraryId: libraryId ?? this.libraryId,
    driveFolderId: driveFolderId ?? this.driveFolderId,
    relativePath: relativePath ?? this.relativePath,
    lastSyncedRevision: lastSyncedRevision ?? this.lastSyncedRevision,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    manifestProbeToken: manifestProbeToken.present
        ? manifestProbeToken.value
        : this.manifestProbeToken,
    createdAt: createdAt ?? this.createdAt,
  );
  LibraryFolder copyWithCompanion(LibraryFoldersCompanion data) {
    return LibraryFolder(
      id: data.id.present ? data.id.value : this.id,
      libraryId: data.libraryId.present ? data.libraryId.value : this.libraryId,
      driveFolderId: data.driveFolderId.present
          ? data.driveFolderId.value
          : this.driveFolderId,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      lastSyncedRevision: data.lastSyncedRevision.present
          ? data.lastSyncedRevision.value
          : this.lastSyncedRevision,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      manifestProbeToken: data.manifestProbeToken.present
          ? data.manifestProbeToken.value
          : this.manifestProbeToken,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryFolder(')
          ..write('id: $id, ')
          ..write('libraryId: $libraryId, ')
          ..write('driveFolderId: $driveFolderId, ')
          ..write('relativePath: $relativePath, ')
          ..write('lastSyncedRevision: $lastSyncedRevision, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('manifestProbeToken: $manifestProbeToken, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    libraryId,
    driveFolderId,
    relativePath,
    lastSyncedRevision,
    lastSyncedAt,
    manifestProbeToken,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryFolder &&
          other.id == this.id &&
          other.libraryId == this.libraryId &&
          other.driveFolderId == this.driveFolderId &&
          other.relativePath == this.relativePath &&
          other.lastSyncedRevision == this.lastSyncedRevision &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.manifestProbeToken == this.manifestProbeToken &&
          other.createdAt == this.createdAt);
}

class LibraryFoldersCompanion extends UpdateCompanion<LibraryFolder> {
  final Value<int> id;
  final Value<int> libraryId;
  final Value<String> driveFolderId;
  final Value<String> relativePath;
  final Value<int> lastSyncedRevision;
  final Value<DateTime?> lastSyncedAt;
  final Value<String?> manifestProbeToken;
  final Value<DateTime> createdAt;
  const LibraryFoldersCompanion({
    this.id = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.driveFolderId = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.lastSyncedRevision = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.manifestProbeToken = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LibraryFoldersCompanion.insert({
    this.id = const Value.absent(),
    required int libraryId,
    required String driveFolderId,
    this.relativePath = const Value.absent(),
    this.lastSyncedRevision = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.manifestProbeToken = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : libraryId = Value(libraryId),
       driveFolderId = Value(driveFolderId);
  static Insertable<LibraryFolder> custom({
    Expression<int>? id,
    Expression<int>? libraryId,
    Expression<String>? driveFolderId,
    Expression<String>? relativePath,
    Expression<int>? lastSyncedRevision,
    Expression<DateTime>? lastSyncedAt,
    Expression<String>? manifestProbeToken,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (libraryId != null) 'library_id': libraryId,
      if (driveFolderId != null) 'drive_folder_id': driveFolderId,
      if (relativePath != null) 'relative_path': relativePath,
      if (lastSyncedRevision != null)
        'last_synced_revision': lastSyncedRevision,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (manifestProbeToken != null)
        'manifest_probe_token': manifestProbeToken,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LibraryFoldersCompanion copyWith({
    Value<int>? id,
    Value<int>? libraryId,
    Value<String>? driveFolderId,
    Value<String>? relativePath,
    Value<int>? lastSyncedRevision,
    Value<DateTime?>? lastSyncedAt,
    Value<String?>? manifestProbeToken,
    Value<DateTime>? createdAt,
  }) {
    return LibraryFoldersCompanion(
      id: id ?? this.id,
      libraryId: libraryId ?? this.libraryId,
      driveFolderId: driveFolderId ?? this.driveFolderId,
      relativePath: relativePath ?? this.relativePath,
      lastSyncedRevision: lastSyncedRevision ?? this.lastSyncedRevision,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      manifestProbeToken: manifestProbeToken ?? this.manifestProbeToken,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (libraryId.present) {
      map['library_id'] = Variable<int>(libraryId.value);
    }
    if (driveFolderId.present) {
      map['drive_folder_id'] = Variable<String>(driveFolderId.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (lastSyncedRevision.present) {
      map['last_synced_revision'] = Variable<int>(lastSyncedRevision.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (manifestProbeToken.present) {
      map['manifest_probe_token'] = Variable<String>(manifestProbeToken.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryFoldersCompanion(')
          ..write('id: $id, ')
          ..write('libraryId: $libraryId, ')
          ..write('driveFolderId: $driveFolderId, ')
          ..write('relativePath: $relativePath, ')
          ..write('lastSyncedRevision: $lastSyncedRevision, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('manifestProbeToken: $manifestProbeToken, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $FolderMembershipsTable extends FolderMemberships
    with TableInfo<$FolderMembershipsTable, FolderMembership> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FolderMembershipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _libraryIdMeta = const VerificationMeta(
    'libraryId',
  );
  @override
  late final GeneratedColumn<int> libraryId = GeneratedColumn<int>(
    'library_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libraries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<int> folderId = GeneratedColumn<int>(
    'folder_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES library_folders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [libraryId, folderId, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'folder_memberships';
  @override
  VerificationContext validateIntegrity(
    Insertable<FolderMembership> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('library_id')) {
      context.handle(
        _libraryIdMeta,
        libraryId.isAcceptableOrUnknown(data['library_id']!, _libraryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libraryIdMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_folderIdMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {libraryId, folderId};
  @override
  FolderMembership map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FolderMembership(
      libraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}library_id'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}folder_id'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $FolderMembershipsTable createAlias(String alias) {
    return $FolderMembershipsTable(attachedDatabase, alias);
  }
}

class FolderMembership extends DataClass
    implements Insertable<FolderMembership> {
  final int libraryId;
  final int folderId;
  final DateTime addedAt;
  const FolderMembership({
    required this.libraryId,
    required this.folderId,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['library_id'] = Variable<int>(libraryId);
    map['folder_id'] = Variable<int>(folderId);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  FolderMembershipsCompanion toCompanion(bool nullToAbsent) {
    return FolderMembershipsCompanion(
      libraryId: Value(libraryId),
      folderId: Value(folderId),
      addedAt: Value(addedAt),
    );
  }

  factory FolderMembership.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FolderMembership(
      libraryId: serializer.fromJson<int>(json['libraryId']),
      folderId: serializer.fromJson<int>(json['folderId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'libraryId': serializer.toJson<int>(libraryId),
      'folderId': serializer.toJson<int>(folderId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  FolderMembership copyWith({
    int? libraryId,
    int? folderId,
    DateTime? addedAt,
  }) => FolderMembership(
    libraryId: libraryId ?? this.libraryId,
    folderId: folderId ?? this.folderId,
    addedAt: addedAt ?? this.addedAt,
  );
  FolderMembership copyWithCompanion(FolderMembershipsCompanion data) {
    return FolderMembership(
      libraryId: data.libraryId.present ? data.libraryId.value : this.libraryId,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FolderMembership(')
          ..write('libraryId: $libraryId, ')
          ..write('folderId: $folderId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(libraryId, folderId, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FolderMembership &&
          other.libraryId == this.libraryId &&
          other.folderId == this.folderId &&
          other.addedAt == this.addedAt);
}

class FolderMembershipsCompanion extends UpdateCompanion<FolderMembership> {
  final Value<int> libraryId;
  final Value<int> folderId;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const FolderMembershipsCompanion({
    this.libraryId = const Value.absent(),
    this.folderId = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FolderMembershipsCompanion.insert({
    required int libraryId,
    required int folderId,
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : libraryId = Value(libraryId),
       folderId = Value(folderId);
  static Insertable<FolderMembership> custom({
    Expression<int>? libraryId,
    Expression<int>? folderId,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (libraryId != null) 'library_id': libraryId,
      if (folderId != null) 'folder_id': folderId,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FolderMembershipsCompanion copyWith({
    Value<int>? libraryId,
    Value<int>? folderId,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return FolderMembershipsCompanion(
      libraryId: libraryId ?? this.libraryId,
      folderId: folderId ?? this.folderId,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (libraryId.present) {
      map['library_id'] = Variable<int>(libraryId.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<int>(folderId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FolderMembershipsCompanion(')
          ..write('libraryId: $libraryId, ')
          ..write('folderId: $folderId, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SoundsTable extends Sounds with TableInfo<$SoundsTable, Sound> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SoundType?, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<SoundType?>($SoundsTable.$convertertypen);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gainMeta = const VerificationMeta('gain');
  @override
  late final GeneratedColumn<double> gain = GeneratedColumn<double>(
    'gain',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _libraryIdMeta = const VerificationMeta(
    'libraryId',
  );
  @override
  late final GeneratedColumn<int> libraryId = GeneratedColumn<int>(
    'library_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libraries (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _driveFileIdMeta = const VerificationMeta(
    'driveFileId',
  );
  @override
  late final GeneratedColumn<String> driveFileId = GeneratedColumn<String>(
    'drive_file_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _driveMd5Meta = const VerificationMeta(
    'driveMd5',
  );
  @override
  late final GeneratedColumn<String> driveMd5 = GeneratedColumn<String>(
    'drive_md5',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<int> folderId = GeneratedColumn<int>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES library_folders (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastPlayedAtMeta = const VerificationMeta(
    'lastPlayedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPlayedAt = GeneratedColumn<DateTime>(
    'last_played_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waveformMeta = const VerificationMeta(
    'waveform',
  );
  @override
  late final GeneratedColumn<Uint8List> waveform = GeneratedColumn<Uint8List>(
    'waveform',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waveformProbeGenerationMeta =
      const VerificationMeta('waveformProbeGeneration');
  @override
  late final GeneratedColumn<int> waveformProbeGeneration =
      GeneratedColumn<int>(
        'waveform_probe_generation',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _startOffsetMsMeta = const VerificationMeta(
    'startOffsetMs',
  );
  @override
  late final GeneratedColumn<int> startOffsetMs = GeneratedColumn<int>(
    'start_offset_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isProcessedMeta = const VerificationMeta(
    'isProcessed',
  );
  @override
  late final GeneratedColumn<bool> isProcessed = GeneratedColumn<bool>(
    'is_processed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_processed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _autoTaggedAtMeta = const VerificationMeta(
    'autoTaggedAt',
  );
  @override
  late final GeneratedColumn<DateTime> autoTaggedAt = GeneratedColumn<DateTime>(
    'auto_tagged_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _autoEmbeddingMeta = const VerificationMeta(
    'autoEmbedding',
  );
  @override
  late final GeneratedColumn<Uint8List> autoEmbedding =
      GeneratedColumn<Uint8List>(
        'auto_embedding',
        aliasedName,
        true,
        type: DriftSqlType.blob,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _gainMeasureGenerationMeta =
      const VerificationMeta('gainMeasureGeneration');
  @override
  late final GeneratedColumn<int> gainMeasureGeneration = GeneratedColumn<int>(
    'gain_measure_generation',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    displayName,
    filePath,
    type,
    color,
    gain,
    createdAt,
    libraryId,
    relativePath,
    contentHash,
    driveFileId,
    driveMd5,
    folderId,
    isFavorite,
    lastPlayedAt,
    waveform,
    waveformProbeGeneration,
    startOffsetMs,
    isProcessed,
    autoTaggedAt,
    autoEmbedding,
    gainMeasureGeneration,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sounds';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sound> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('gain')) {
      context.handle(
        _gainMeta,
        gain.isAcceptableOrUnknown(data['gain']!, _gainMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('library_id')) {
      context.handle(
        _libraryIdMeta,
        libraryId.isAcceptableOrUnknown(data['library_id']!, _libraryIdMeta),
      );
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('drive_file_id')) {
      context.handle(
        _driveFileIdMeta,
        driveFileId.isAcceptableOrUnknown(
          data['drive_file_id']!,
          _driveFileIdMeta,
        ),
      );
    }
    if (data.containsKey('drive_md5')) {
      context.handle(
        _driveMd5Meta,
        driveMd5.isAcceptableOrUnknown(data['drive_md5']!, _driveMd5Meta),
      );
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('last_played_at')) {
      context.handle(
        _lastPlayedAtMeta,
        lastPlayedAt.isAcceptableOrUnknown(
          data['last_played_at']!,
          _lastPlayedAtMeta,
        ),
      );
    }
    if (data.containsKey('waveform')) {
      context.handle(
        _waveformMeta,
        waveform.isAcceptableOrUnknown(data['waveform']!, _waveformMeta),
      );
    }
    if (data.containsKey('waveform_probe_generation')) {
      context.handle(
        _waveformProbeGenerationMeta,
        waveformProbeGeneration.isAcceptableOrUnknown(
          data['waveform_probe_generation']!,
          _waveformProbeGenerationMeta,
        ),
      );
    }
    if (data.containsKey('start_offset_ms')) {
      context.handle(
        _startOffsetMsMeta,
        startOffsetMs.isAcceptableOrUnknown(
          data['start_offset_ms']!,
          _startOffsetMsMeta,
        ),
      );
    }
    if (data.containsKey('is_processed')) {
      context.handle(
        _isProcessedMeta,
        isProcessed.isAcceptableOrUnknown(
          data['is_processed']!,
          _isProcessedMeta,
        ),
      );
    }
    if (data.containsKey('auto_tagged_at')) {
      context.handle(
        _autoTaggedAtMeta,
        autoTaggedAt.isAcceptableOrUnknown(
          data['auto_tagged_at']!,
          _autoTaggedAtMeta,
        ),
      );
    }
    if (data.containsKey('auto_embedding')) {
      context.handle(
        _autoEmbeddingMeta,
        autoEmbedding.isAcceptableOrUnknown(
          data['auto_embedding']!,
          _autoEmbeddingMeta,
        ),
      );
    }
    if (data.containsKey('gain_measure_generation')) {
      context.handle(
        _gainMeasureGenerationMeta,
        gainMeasureGeneration.isAcceptableOrUnknown(
          data['gain_measure_generation']!,
          _gainMeasureGenerationMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sound map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sound(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      type: $SoundsTable.$convertertypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        ),
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      ),
      gain: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gain'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      libraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}library_id'],
      ),
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      ),
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      ),
      driveFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drive_file_id'],
      ),
      driveMd5: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drive_md5'],
      ),
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}folder_id'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      lastPlayedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_played_at'],
      ),
      waveform: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}waveform'],
      ),
      waveformProbeGeneration: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}waveform_probe_generation'],
      ),
      startOffsetMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_offset_ms'],
      )!,
      isProcessed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_processed'],
      )!,
      autoTaggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}auto_tagged_at'],
      ),
      autoEmbedding: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}auto_embedding'],
      ),
      gainMeasureGeneration: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gain_measure_generation'],
      ),
    );
  }

  @override
  $SoundsTable createAlias(String alias) {
    return $SoundsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SoundType, int, int> $convertertype =
      const EnumIndexConverter<SoundType>(SoundType.values);
  static JsonTypeConverter2<SoundType?, int?, int?> $convertertypen =
      JsonTypeConverter2.asNullable($convertertype);
}

class Sound extends DataClass implements Insertable<Sound> {
  final int id;
  final String title;
  final String displayName;
  final String filePath;
  final SoundType? type;
  final int? color;

  /// Gain du son (décision 0045) : facteur linéaire (≥ 0, peut dépasser 1.0),
  /// le **seul** niveau propre à un son, appliqué **une fois** à la lecture.
  /// 1.0 = le fichier tel quel. Réglé dans la fiche de la bibliothèque (en dB,
  /// −24 à +12) ou par « Auto » (sonie mesurée, décisions 0036 et 0044) ; aucun
  /// autre écran ne le change. Propriété de contenu : voyage dans le snapshot de
  /// dossier. Remplace `volume` (0–1) et `loudness_gain` d'avant la v50.
  final double gain;
  final DateTime createdAt;
  final int? libraryId;
  final String? relativePath;
  final String? contentHash;
  final String? driveFileId;
  final String? driveMd5;
  final int? folderId;

  /// Marqué favori par l'opérateur : accès 1-tap aux sons du spectacle.
  final bool isFavorite;

  /// Dernière lecture (pré-écoute ou déclenchement) — tri par récence.
  final DateTime? lastPlayedAt;

  /// Enveloppe RMS pré-calculée (1 octet 0–255 par barre) pour dessiner la
  /// waveform en régie musique — clé implicite = contenu (immuable). null tant
  /// que non calculée (son non-musique, fichier absent, ou probe échoué) ;
  /// remplie paresseusement au premier chargement du son musique.
  final Uint8List? waveform;

  /// Génération de l'extraction (`kWaveformProbeGeneration`) en vigueur lors de
  /// la DERNIÈRE tentative aboutie, succès (enveloppe) comme échec « format ».
  /// `null` = jamais tenté, ou enveloppe antérieure au marquage des succès : à
  /// (re)tenter. Permet de ne PAS re-sonder en boucle un fichier que le backend
  /// de sampling refuse, tout en re-tentant AUTOMATIQUEMENT après une
  /// amélioration de l'extraction (ex. upgrade flutter_soloud, nouvel
  /// algorithme) — échecs comme enveloppes obsolètes.
  final int? waveformProbeGeneration;

  /// Point d'entrée de lecture, en millisecondes depuis le début du fichier :
  /// tout déclenchement (bruitage ou régie musique) démarre ici au lieu du
  /// sample 0. 0 = début du fichier. Propriété de contenu comme [waveform].
  final int startOffsetMs;

  /// Son « traité » : passe à true au premier « Enregistrer »/« Valider »
  /// depuis la fiche de la bibliothèque (y compris sans modification), ou par
  /// validation en masse de la file « À traiter » ; ne revient jamais à
  /// false. Annotation locale comme
  /// [isFavorite] : absente de l'export du snapshot dossier.
  final bool isProcessed;

  /// Date de la dernière analyse automatique du son (tags posés par le modèle
  /// embarqué, cf. décision 0029). `null` = jamais analysé : candidat à
  /// l'analyse. Renseignée même si l'analyse n'a posé aucun tag, pour ne pas
  /// ré-analyser en boucle. Annotation locale comme [isProcessed] : absente de
  /// l'export du snapshot dossier.
  final DateTime? autoTaggedAt;

  /// Empreinte audio calculée par le modèle d'analyse (MuQ-MuLan, décision
  /// 0029) : 512 flottants 32 bits petit-boutiste, moyenne des latents des
  /// clips, non renormalisée. `null` = jamais analysé, ou non analysable (alors
  /// [autoTaggedAt] est renseignée). Conservée pour que le recentrage par
  /// ambiance sur la bibliothèque (et un vocabulaire d'ambiances élargi) se
  /// recalcule sans ré-analyser le son. Annotation locale comme [autoTaggedAt] :
  /// absente de l'export du snapshot dossier.
  final Uint8List? autoEmbedding;

  /// Génération de la mesure « auto » (`kGainMeasureGeneration`, décisions 0036
  /// et 0044) dont [gain] est issu : écrite avec chaque gain mesuré par l'app
  /// (création, premier fichier, « Auto » de la fiche, recalcul en masse).
  /// `null` = jamais mesuré : gain par défaut, réglé à la main, ou hérité d'avant
  /// la v51. Un gain à 1.0 **et** `null` est un son que l'app n'a jamais mesuré,
  /// ce qu'un 1.0 seul ne dit pas (0 dB voulu ou son intact). Annotation locale
  /// comme [autoTaggedAt] : absente de l'export du snapshot dossier ; un appareil
  /// qui importe un gain ≠ 1.0 n'en a pas besoin, et un 1.0 reçu se remesure au
  /// pire une fois.
  final int? gainMeasureGeneration;
  const Sound({
    required this.id,
    required this.title,
    required this.displayName,
    required this.filePath,
    this.type,
    this.color,
    required this.gain,
    required this.createdAt,
    this.libraryId,
    this.relativePath,
    this.contentHash,
    this.driveFileId,
    this.driveMd5,
    this.folderId,
    required this.isFavorite,
    this.lastPlayedAt,
    this.waveform,
    this.waveformProbeGeneration,
    required this.startOffsetMs,
    required this.isProcessed,
    this.autoTaggedAt,
    this.autoEmbedding,
    this.gainMeasureGeneration,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['display_name'] = Variable<String>(displayName);
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<int>($SoundsTable.$convertertypen.toSql(type));
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<int>(color);
    }
    map['gain'] = Variable<double>(gain);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || libraryId != null) {
      map['library_id'] = Variable<int>(libraryId);
    }
    if (!nullToAbsent || relativePath != null) {
      map['relative_path'] = Variable<String>(relativePath);
    }
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    if (!nullToAbsent || driveFileId != null) {
      map['drive_file_id'] = Variable<String>(driveFileId);
    }
    if (!nullToAbsent || driveMd5 != null) {
      map['drive_md5'] = Variable<String>(driveMd5);
    }
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<int>(folderId);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    if (!nullToAbsent || lastPlayedAt != null) {
      map['last_played_at'] = Variable<DateTime>(lastPlayedAt);
    }
    if (!nullToAbsent || waveform != null) {
      map['waveform'] = Variable<Uint8List>(waveform);
    }
    if (!nullToAbsent || waveformProbeGeneration != null) {
      map['waveform_probe_generation'] = Variable<int>(waveformProbeGeneration);
    }
    map['start_offset_ms'] = Variable<int>(startOffsetMs);
    map['is_processed'] = Variable<bool>(isProcessed);
    if (!nullToAbsent || autoTaggedAt != null) {
      map['auto_tagged_at'] = Variable<DateTime>(autoTaggedAt);
    }
    if (!nullToAbsent || autoEmbedding != null) {
      map['auto_embedding'] = Variable<Uint8List>(autoEmbedding);
    }
    if (!nullToAbsent || gainMeasureGeneration != null) {
      map['gain_measure_generation'] = Variable<int>(gainMeasureGeneration);
    }
    return map;
  }

  SoundsCompanion toCompanion(bool nullToAbsent) {
    return SoundsCompanion(
      id: Value(id),
      title: Value(title),
      displayName: Value(displayName),
      filePath: Value(filePath),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      gain: Value(gain),
      createdAt: Value(createdAt),
      libraryId: libraryId == null && nullToAbsent
          ? const Value.absent()
          : Value(libraryId),
      relativePath: relativePath == null && nullToAbsent
          ? const Value.absent()
          : Value(relativePath),
      contentHash: contentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHash),
      driveFileId: driveFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(driveFileId),
      driveMd5: driveMd5 == null && nullToAbsent
          ? const Value.absent()
          : Value(driveMd5),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      isFavorite: Value(isFavorite),
      lastPlayedAt: lastPlayedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPlayedAt),
      waveform: waveform == null && nullToAbsent
          ? const Value.absent()
          : Value(waveform),
      waveformProbeGeneration: waveformProbeGeneration == null && nullToAbsent
          ? const Value.absent()
          : Value(waveformProbeGeneration),
      startOffsetMs: Value(startOffsetMs),
      isProcessed: Value(isProcessed),
      autoTaggedAt: autoTaggedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(autoTaggedAt),
      autoEmbedding: autoEmbedding == null && nullToAbsent
          ? const Value.absent()
          : Value(autoEmbedding),
      gainMeasureGeneration: gainMeasureGeneration == null && nullToAbsent
          ? const Value.absent()
          : Value(gainMeasureGeneration),
    );
  }

  factory Sound.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sound(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      displayName: serializer.fromJson<String>(json['displayName']),
      filePath: serializer.fromJson<String>(json['filePath']),
      type: $SoundsTable.$convertertypen.fromJson(
        serializer.fromJson<int?>(json['type']),
      ),
      color: serializer.fromJson<int?>(json['color']),
      gain: serializer.fromJson<double>(json['gain']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      libraryId: serializer.fromJson<int?>(json['libraryId']),
      relativePath: serializer.fromJson<String?>(json['relativePath']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
      driveFileId: serializer.fromJson<String?>(json['driveFileId']),
      driveMd5: serializer.fromJson<String?>(json['driveMd5']),
      folderId: serializer.fromJson<int?>(json['folderId']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      lastPlayedAt: serializer.fromJson<DateTime?>(json['lastPlayedAt']),
      waveform: serializer.fromJson<Uint8List?>(json['waveform']),
      waveformProbeGeneration: serializer.fromJson<int?>(
        json['waveformProbeGeneration'],
      ),
      startOffsetMs: serializer.fromJson<int>(json['startOffsetMs']),
      isProcessed: serializer.fromJson<bool>(json['isProcessed']),
      autoTaggedAt: serializer.fromJson<DateTime?>(json['autoTaggedAt']),
      autoEmbedding: serializer.fromJson<Uint8List?>(json['autoEmbedding']),
      gainMeasureGeneration: serializer.fromJson<int?>(
        json['gainMeasureGeneration'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'displayName': serializer.toJson<String>(displayName),
      'filePath': serializer.toJson<String>(filePath),
      'type': serializer.toJson<int?>(
        $SoundsTable.$convertertypen.toJson(type),
      ),
      'color': serializer.toJson<int?>(color),
      'gain': serializer.toJson<double>(gain),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'libraryId': serializer.toJson<int?>(libraryId),
      'relativePath': serializer.toJson<String?>(relativePath),
      'contentHash': serializer.toJson<String?>(contentHash),
      'driveFileId': serializer.toJson<String?>(driveFileId),
      'driveMd5': serializer.toJson<String?>(driveMd5),
      'folderId': serializer.toJson<int?>(folderId),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'lastPlayedAt': serializer.toJson<DateTime?>(lastPlayedAt),
      'waveform': serializer.toJson<Uint8List?>(waveform),
      'waveformProbeGeneration': serializer.toJson<int?>(
        waveformProbeGeneration,
      ),
      'startOffsetMs': serializer.toJson<int>(startOffsetMs),
      'isProcessed': serializer.toJson<bool>(isProcessed),
      'autoTaggedAt': serializer.toJson<DateTime?>(autoTaggedAt),
      'autoEmbedding': serializer.toJson<Uint8List?>(autoEmbedding),
      'gainMeasureGeneration': serializer.toJson<int?>(gainMeasureGeneration),
    };
  }

  Sound copyWith({
    int? id,
    String? title,
    String? displayName,
    String? filePath,
    Value<SoundType?> type = const Value.absent(),
    Value<int?> color = const Value.absent(),
    double? gain,
    DateTime? createdAt,
    Value<int?> libraryId = const Value.absent(),
    Value<String?> relativePath = const Value.absent(),
    Value<String?> contentHash = const Value.absent(),
    Value<String?> driveFileId = const Value.absent(),
    Value<String?> driveMd5 = const Value.absent(),
    Value<int?> folderId = const Value.absent(),
    bool? isFavorite,
    Value<DateTime?> lastPlayedAt = const Value.absent(),
    Value<Uint8List?> waveform = const Value.absent(),
    Value<int?> waveformProbeGeneration = const Value.absent(),
    int? startOffsetMs,
    bool? isProcessed,
    Value<DateTime?> autoTaggedAt = const Value.absent(),
    Value<Uint8List?> autoEmbedding = const Value.absent(),
    Value<int?> gainMeasureGeneration = const Value.absent(),
  }) => Sound(
    id: id ?? this.id,
    title: title ?? this.title,
    displayName: displayName ?? this.displayName,
    filePath: filePath ?? this.filePath,
    type: type.present ? type.value : this.type,
    color: color.present ? color.value : this.color,
    gain: gain ?? this.gain,
    createdAt: createdAt ?? this.createdAt,
    libraryId: libraryId.present ? libraryId.value : this.libraryId,
    relativePath: relativePath.present ? relativePath.value : this.relativePath,
    contentHash: contentHash.present ? contentHash.value : this.contentHash,
    driveFileId: driveFileId.present ? driveFileId.value : this.driveFileId,
    driveMd5: driveMd5.present ? driveMd5.value : this.driveMd5,
    folderId: folderId.present ? folderId.value : this.folderId,
    isFavorite: isFavorite ?? this.isFavorite,
    lastPlayedAt: lastPlayedAt.present ? lastPlayedAt.value : this.lastPlayedAt,
    waveform: waveform.present ? waveform.value : this.waveform,
    waveformProbeGeneration: waveformProbeGeneration.present
        ? waveformProbeGeneration.value
        : this.waveformProbeGeneration,
    startOffsetMs: startOffsetMs ?? this.startOffsetMs,
    isProcessed: isProcessed ?? this.isProcessed,
    autoTaggedAt: autoTaggedAt.present ? autoTaggedAt.value : this.autoTaggedAt,
    autoEmbedding: autoEmbedding.present
        ? autoEmbedding.value
        : this.autoEmbedding,
    gainMeasureGeneration: gainMeasureGeneration.present
        ? gainMeasureGeneration.value
        : this.gainMeasureGeneration,
  );
  Sound copyWithCompanion(SoundsCompanion data) {
    return Sound(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      type: data.type.present ? data.type.value : this.type,
      color: data.color.present ? data.color.value : this.color,
      gain: data.gain.present ? data.gain.value : this.gain,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      libraryId: data.libraryId.present ? data.libraryId.value : this.libraryId,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      driveFileId: data.driveFileId.present
          ? data.driveFileId.value
          : this.driveFileId,
      driveMd5: data.driveMd5.present ? data.driveMd5.value : this.driveMd5,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      lastPlayedAt: data.lastPlayedAt.present
          ? data.lastPlayedAt.value
          : this.lastPlayedAt,
      waveform: data.waveform.present ? data.waveform.value : this.waveform,
      waveformProbeGeneration: data.waveformProbeGeneration.present
          ? data.waveformProbeGeneration.value
          : this.waveformProbeGeneration,
      startOffsetMs: data.startOffsetMs.present
          ? data.startOffsetMs.value
          : this.startOffsetMs,
      isProcessed: data.isProcessed.present
          ? data.isProcessed.value
          : this.isProcessed,
      autoTaggedAt: data.autoTaggedAt.present
          ? data.autoTaggedAt.value
          : this.autoTaggedAt,
      autoEmbedding: data.autoEmbedding.present
          ? data.autoEmbedding.value
          : this.autoEmbedding,
      gainMeasureGeneration: data.gainMeasureGeneration.present
          ? data.gainMeasureGeneration.value
          : this.gainMeasureGeneration,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sound(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('displayName: $displayName, ')
          ..write('filePath: $filePath, ')
          ..write('type: $type, ')
          ..write('color: $color, ')
          ..write('gain: $gain, ')
          ..write('createdAt: $createdAt, ')
          ..write('libraryId: $libraryId, ')
          ..write('relativePath: $relativePath, ')
          ..write('contentHash: $contentHash, ')
          ..write('driveFileId: $driveFileId, ')
          ..write('driveMd5: $driveMd5, ')
          ..write('folderId: $folderId, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('lastPlayedAt: $lastPlayedAt, ')
          ..write('waveform: $waveform, ')
          ..write('waveformProbeGeneration: $waveformProbeGeneration, ')
          ..write('startOffsetMs: $startOffsetMs, ')
          ..write('isProcessed: $isProcessed, ')
          ..write('autoTaggedAt: $autoTaggedAt, ')
          ..write('autoEmbedding: $autoEmbedding, ')
          ..write('gainMeasureGeneration: $gainMeasureGeneration')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    displayName,
    filePath,
    type,
    color,
    gain,
    createdAt,
    libraryId,
    relativePath,
    contentHash,
    driveFileId,
    driveMd5,
    folderId,
    isFavorite,
    lastPlayedAt,
    $driftBlobEquality.hash(waveform),
    waveformProbeGeneration,
    startOffsetMs,
    isProcessed,
    autoTaggedAt,
    $driftBlobEquality.hash(autoEmbedding),
    gainMeasureGeneration,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sound &&
          other.id == this.id &&
          other.title == this.title &&
          other.displayName == this.displayName &&
          other.filePath == this.filePath &&
          other.type == this.type &&
          other.color == this.color &&
          other.gain == this.gain &&
          other.createdAt == this.createdAt &&
          other.libraryId == this.libraryId &&
          other.relativePath == this.relativePath &&
          other.contentHash == this.contentHash &&
          other.driveFileId == this.driveFileId &&
          other.driveMd5 == this.driveMd5 &&
          other.folderId == this.folderId &&
          other.isFavorite == this.isFavorite &&
          other.lastPlayedAt == this.lastPlayedAt &&
          $driftBlobEquality.equals(other.waveform, this.waveform) &&
          other.waveformProbeGeneration == this.waveformProbeGeneration &&
          other.startOffsetMs == this.startOffsetMs &&
          other.isProcessed == this.isProcessed &&
          other.autoTaggedAt == this.autoTaggedAt &&
          $driftBlobEquality.equals(other.autoEmbedding, this.autoEmbedding) &&
          other.gainMeasureGeneration == this.gainMeasureGeneration);
}

class SoundsCompanion extends UpdateCompanion<Sound> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> displayName;
  final Value<String> filePath;
  final Value<SoundType?> type;
  final Value<int?> color;
  final Value<double> gain;
  final Value<DateTime> createdAt;
  final Value<int?> libraryId;
  final Value<String?> relativePath;
  final Value<String?> contentHash;
  final Value<String?> driveFileId;
  final Value<String?> driveMd5;
  final Value<int?> folderId;
  final Value<bool> isFavorite;
  final Value<DateTime?> lastPlayedAt;
  final Value<Uint8List?> waveform;
  final Value<int?> waveformProbeGeneration;
  final Value<int> startOffsetMs;
  final Value<bool> isProcessed;
  final Value<DateTime?> autoTaggedAt;
  final Value<Uint8List?> autoEmbedding;
  final Value<int?> gainMeasureGeneration;
  const SoundsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.displayName = const Value.absent(),
    this.filePath = const Value.absent(),
    this.type = const Value.absent(),
    this.color = const Value.absent(),
    this.gain = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.driveFileId = const Value.absent(),
    this.driveMd5 = const Value.absent(),
    this.folderId = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
    this.waveform = const Value.absent(),
    this.waveformProbeGeneration = const Value.absent(),
    this.startOffsetMs = const Value.absent(),
    this.isProcessed = const Value.absent(),
    this.autoTaggedAt = const Value.absent(),
    this.autoEmbedding = const Value.absent(),
    this.gainMeasureGeneration = const Value.absent(),
  });
  SoundsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String displayName,
    required String filePath,
    this.type = const Value.absent(),
    this.color = const Value.absent(),
    this.gain = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.driveFileId = const Value.absent(),
    this.driveMd5 = const Value.absent(),
    this.folderId = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
    this.waveform = const Value.absent(),
    this.waveformProbeGeneration = const Value.absent(),
    this.startOffsetMs = const Value.absent(),
    this.isProcessed = const Value.absent(),
    this.autoTaggedAt = const Value.absent(),
    this.autoEmbedding = const Value.absent(),
    this.gainMeasureGeneration = const Value.absent(),
  }) : title = Value(title),
       displayName = Value(displayName),
       filePath = Value(filePath);
  static Insertable<Sound> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? displayName,
    Expression<String>? filePath,
    Expression<int>? type,
    Expression<int>? color,
    Expression<double>? gain,
    Expression<DateTime>? createdAt,
    Expression<int>? libraryId,
    Expression<String>? relativePath,
    Expression<String>? contentHash,
    Expression<String>? driveFileId,
    Expression<String>? driveMd5,
    Expression<int>? folderId,
    Expression<bool>? isFavorite,
    Expression<DateTime>? lastPlayedAt,
    Expression<Uint8List>? waveform,
    Expression<int>? waveformProbeGeneration,
    Expression<int>? startOffsetMs,
    Expression<bool>? isProcessed,
    Expression<DateTime>? autoTaggedAt,
    Expression<Uint8List>? autoEmbedding,
    Expression<int>? gainMeasureGeneration,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (displayName != null) 'display_name': displayName,
      if (filePath != null) 'file_path': filePath,
      if (type != null) 'type': type,
      if (color != null) 'color': color,
      if (gain != null) 'gain': gain,
      if (createdAt != null) 'created_at': createdAt,
      if (libraryId != null) 'library_id': libraryId,
      if (relativePath != null) 'relative_path': relativePath,
      if (contentHash != null) 'content_hash': contentHash,
      if (driveFileId != null) 'drive_file_id': driveFileId,
      if (driveMd5 != null) 'drive_md5': driveMd5,
      if (folderId != null) 'folder_id': folderId,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (lastPlayedAt != null) 'last_played_at': lastPlayedAt,
      if (waveform != null) 'waveform': waveform,
      if (waveformProbeGeneration != null)
        'waveform_probe_generation': waveformProbeGeneration,
      if (startOffsetMs != null) 'start_offset_ms': startOffsetMs,
      if (isProcessed != null) 'is_processed': isProcessed,
      if (autoTaggedAt != null) 'auto_tagged_at': autoTaggedAt,
      if (autoEmbedding != null) 'auto_embedding': autoEmbedding,
      if (gainMeasureGeneration != null)
        'gain_measure_generation': gainMeasureGeneration,
    });
  }

  SoundsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? displayName,
    Value<String>? filePath,
    Value<SoundType?>? type,
    Value<int?>? color,
    Value<double>? gain,
    Value<DateTime>? createdAt,
    Value<int?>? libraryId,
    Value<String?>? relativePath,
    Value<String?>? contentHash,
    Value<String?>? driveFileId,
    Value<String?>? driveMd5,
    Value<int?>? folderId,
    Value<bool>? isFavorite,
    Value<DateTime?>? lastPlayedAt,
    Value<Uint8List?>? waveform,
    Value<int?>? waveformProbeGeneration,
    Value<int>? startOffsetMs,
    Value<bool>? isProcessed,
    Value<DateTime?>? autoTaggedAt,
    Value<Uint8List?>? autoEmbedding,
    Value<int?>? gainMeasureGeneration,
  }) {
    return SoundsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      displayName: displayName ?? this.displayName,
      filePath: filePath ?? this.filePath,
      type: type ?? this.type,
      color: color ?? this.color,
      gain: gain ?? this.gain,
      createdAt: createdAt ?? this.createdAt,
      libraryId: libraryId ?? this.libraryId,
      relativePath: relativePath ?? this.relativePath,
      contentHash: contentHash ?? this.contentHash,
      driveFileId: driveFileId ?? this.driveFileId,
      driveMd5: driveMd5 ?? this.driveMd5,
      folderId: folderId ?? this.folderId,
      isFavorite: isFavorite ?? this.isFavorite,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      waveform: waveform ?? this.waveform,
      waveformProbeGeneration:
          waveformProbeGeneration ?? this.waveformProbeGeneration,
      startOffsetMs: startOffsetMs ?? this.startOffsetMs,
      isProcessed: isProcessed ?? this.isProcessed,
      autoTaggedAt: autoTaggedAt ?? this.autoTaggedAt,
      autoEmbedding: autoEmbedding ?? this.autoEmbedding,
      gainMeasureGeneration:
          gainMeasureGeneration ?? this.gainMeasureGeneration,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(
        $SoundsTable.$convertertypen.toSql(type.value),
      );
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (gain.present) {
      map['gain'] = Variable<double>(gain.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (libraryId.present) {
      map['library_id'] = Variable<int>(libraryId.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (driveFileId.present) {
      map['drive_file_id'] = Variable<String>(driveFileId.value);
    }
    if (driveMd5.present) {
      map['drive_md5'] = Variable<String>(driveMd5.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<int>(folderId.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (lastPlayedAt.present) {
      map['last_played_at'] = Variable<DateTime>(lastPlayedAt.value);
    }
    if (waveform.present) {
      map['waveform'] = Variable<Uint8List>(waveform.value);
    }
    if (waveformProbeGeneration.present) {
      map['waveform_probe_generation'] = Variable<int>(
        waveformProbeGeneration.value,
      );
    }
    if (startOffsetMs.present) {
      map['start_offset_ms'] = Variable<int>(startOffsetMs.value);
    }
    if (isProcessed.present) {
      map['is_processed'] = Variable<bool>(isProcessed.value);
    }
    if (autoTaggedAt.present) {
      map['auto_tagged_at'] = Variable<DateTime>(autoTaggedAt.value);
    }
    if (autoEmbedding.present) {
      map['auto_embedding'] = Variable<Uint8List>(autoEmbedding.value);
    }
    if (gainMeasureGeneration.present) {
      map['gain_measure_generation'] = Variable<int>(
        gainMeasureGeneration.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoundsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('displayName: $displayName, ')
          ..write('filePath: $filePath, ')
          ..write('type: $type, ')
          ..write('color: $color, ')
          ..write('gain: $gain, ')
          ..write('createdAt: $createdAt, ')
          ..write('libraryId: $libraryId, ')
          ..write('relativePath: $relativePath, ')
          ..write('contentHash: $contentHash, ')
          ..write('driveFileId: $driveFileId, ')
          ..write('driveMd5: $driveMd5, ')
          ..write('folderId: $folderId, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('lastPlayedAt: $lastPlayedAt, ')
          ..write('waveform: $waveform, ')
          ..write('waveformProbeGeneration: $waveformProbeGeneration, ')
          ..write('startOffsetMs: $startOffsetMs, ')
          ..write('isProcessed: $isProcessed, ')
          ..write('autoTaggedAt: $autoTaggedAt, ')
          ..write('autoEmbedding: $autoEmbedding, ')
          ..write('gainMeasureGeneration: $gainMeasureGeneration')
          ..write(')'))
        .toString();
  }
}

class $SoundBoardsTable extends SoundBoards
    with TableInfo<$SoundBoardsTable, SoundBoard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoundBoardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<int> icon = GeneratedColumn<int>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _libraryIdMeta = const VerificationMeta(
    'libraryId',
  );
  @override
  late final GeneratedColumn<int> libraryId = GeneratedColumn<int>(
    'library_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libraries (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _boardKeyMeta = const VerificationMeta(
    'boardKey',
  );
  @override
  late final GeneratedColumn<String> boardKey = GeneratedColumn<String>(
    'board_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _layoutsMeta = const VerificationMeta(
    'layouts',
  );
  @override
  late final GeneratedColumn<String> layouts = GeneratedColumn<String>(
    'layouts',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('grid'),
  );
  static const VerificationMeta _freeColsMeta = const VerificationMeta(
    'freeCols',
  );
  @override
  late final GeneratedColumn<int> freeCols = GeneratedColumn<int>(
    'free_cols',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(6),
  );
  static const VerificationMeta _freeRowsMeta = const VerificationMeta(
    'freeRows',
  );
  @override
  late final GeneratedColumn<int> freeRows = GeneratedColumn<int>(
    'free_rows',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    color,
    icon,
    libraryId,
    createdAt,
    boardKey,
    updatedAt,
    layouts,
    freeCols,
    freeRows,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sound_boards';
  @override
  VerificationContext validateIntegrity(
    Insertable<SoundBoard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('library_id')) {
      context.handle(
        _libraryIdMeta,
        libraryId.isAcceptableOrUnknown(data['library_id']!, _libraryIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('board_key')) {
      context.handle(
        _boardKeyMeta,
        boardKey.isAcceptableOrUnknown(data['board_key']!, _boardKeyMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('layouts')) {
      context.handle(
        _layoutsMeta,
        layouts.isAcceptableOrUnknown(data['layouts']!, _layoutsMeta),
      );
    }
    if (data.containsKey('free_cols')) {
      context.handle(
        _freeColsMeta,
        freeCols.isAcceptableOrUnknown(data['free_cols']!, _freeColsMeta),
      );
    }
    if (data.containsKey('free_rows')) {
      context.handle(
        _freeRowsMeta,
        freeRows.isAcceptableOrUnknown(data['free_rows']!, _freeRowsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SoundBoard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SoundBoard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      ),
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon'],
      ),
      libraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}library_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      boardKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}board_key'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      layouts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}layouts'],
      )!,
      freeCols: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_cols'],
      )!,
      freeRows: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_rows'],
      )!,
    );
  }

  @override
  $SoundBoardsTable createAlias(String alias) {
    return $SoundBoardsTable(attachedDatabase, alias);
  }
}

class SoundBoard extends DataClass implements Insertable<SoundBoard> {
  final int id;
  final String name;
  final int? color;
  final int? icon;

  /// Bibliothèque Drive propriétaire ; null = scène locale non synchronisée.
  /// Retirer la bibliothèque rend la scène locale (elle n'est pas supprimée).
  final int? libraryId;
  final DateTime createdAt;

  /// Identité stable et PORTABLE du board (UUID). Permet de reconnaître le même
  /// board d'un appareil à l'autre lors de la fusion, indépendamment de l'`id`
  /// local (qui diffère entre appareils). null pour les boards antérieurs à v27
  /// pas encore réconciliés ; un backfill leur en attribue un.
  final String? boardKey;

  /// Dernière modification locale du board OU de ses pads. Arbitre la fusion
  /// « dernier écrivain gagne » PAR BOARD : deux régisseurs qui éditent deux
  /// scènes différentes ne s'écrasent plus (fusion), et sur une même scène la
  /// version la plus récente l'emporte.
  final DateTime updatedAt;

  /// Vues de la scène (décision 0054) : clés de `BoardView` séparées par des
  /// virgules, dans l'ordre canonique de l'enum (`BoardView.encodeSet`). Une
  /// scène n'a que celles qu'on lui a données ; jamais vide. Voyage avec le
  /// board dans le snapshot racine.
  final String layouts;

  /// Taille de la grille de la vue « Libre » (décision 0055), en cellules.
  /// Bornée à 1–12 par l'application, jamais par le schéma.
  final int freeCols;
  final int freeRows;
  const SoundBoard({
    required this.id,
    required this.name,
    this.color,
    this.icon,
    this.libraryId,
    required this.createdAt,
    this.boardKey,
    required this.updatedAt,
    required this.layouts,
    required this.freeCols,
    required this.freeRows,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<int>(color);
    }
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<int>(icon);
    }
    if (!nullToAbsent || libraryId != null) {
      map['library_id'] = Variable<int>(libraryId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || boardKey != null) {
      map['board_key'] = Variable<String>(boardKey);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['layouts'] = Variable<String>(layouts);
    map['free_cols'] = Variable<int>(freeCols);
    map['free_rows'] = Variable<int>(freeRows);
    return map;
  }

  SoundBoardsCompanion toCompanion(bool nullToAbsent) {
    return SoundBoardsCompanion(
      id: Value(id),
      name: Value(name),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      libraryId: libraryId == null && nullToAbsent
          ? const Value.absent()
          : Value(libraryId),
      createdAt: Value(createdAt),
      boardKey: boardKey == null && nullToAbsent
          ? const Value.absent()
          : Value(boardKey),
      updatedAt: Value(updatedAt),
      layouts: Value(layouts),
      freeCols: Value(freeCols),
      freeRows: Value(freeRows),
    );
  }

  factory SoundBoard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SoundBoard(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<int?>(json['color']),
      icon: serializer.fromJson<int?>(json['icon']),
      libraryId: serializer.fromJson<int?>(json['libraryId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      boardKey: serializer.fromJson<String?>(json['boardKey']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      layouts: serializer.fromJson<String>(json['layouts']),
      freeCols: serializer.fromJson<int>(json['freeCols']),
      freeRows: serializer.fromJson<int>(json['freeRows']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<int?>(color),
      'icon': serializer.toJson<int?>(icon),
      'libraryId': serializer.toJson<int?>(libraryId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'boardKey': serializer.toJson<String?>(boardKey),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'layouts': serializer.toJson<String>(layouts),
      'freeCols': serializer.toJson<int>(freeCols),
      'freeRows': serializer.toJson<int>(freeRows),
    };
  }

  SoundBoard copyWith({
    int? id,
    String? name,
    Value<int?> color = const Value.absent(),
    Value<int?> icon = const Value.absent(),
    Value<int?> libraryId = const Value.absent(),
    DateTime? createdAt,
    Value<String?> boardKey = const Value.absent(),
    DateTime? updatedAt,
    String? layouts,
    int? freeCols,
    int? freeRows,
  }) => SoundBoard(
    id: id ?? this.id,
    name: name ?? this.name,
    color: color.present ? color.value : this.color,
    icon: icon.present ? icon.value : this.icon,
    libraryId: libraryId.present ? libraryId.value : this.libraryId,
    createdAt: createdAt ?? this.createdAt,
    boardKey: boardKey.present ? boardKey.value : this.boardKey,
    updatedAt: updatedAt ?? this.updatedAt,
    layouts: layouts ?? this.layouts,
    freeCols: freeCols ?? this.freeCols,
    freeRows: freeRows ?? this.freeRows,
  );
  SoundBoard copyWithCompanion(SoundBoardsCompanion data) {
    return SoundBoard(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      icon: data.icon.present ? data.icon.value : this.icon,
      libraryId: data.libraryId.present ? data.libraryId.value : this.libraryId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      boardKey: data.boardKey.present ? data.boardKey.value : this.boardKey,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      layouts: data.layouts.present ? data.layouts.value : this.layouts,
      freeCols: data.freeCols.present ? data.freeCols.value : this.freeCols,
      freeRows: data.freeRows.present ? data.freeRows.value : this.freeRows,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SoundBoard(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('libraryId: $libraryId, ')
          ..write('createdAt: $createdAt, ')
          ..write('boardKey: $boardKey, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('layouts: $layouts, ')
          ..write('freeCols: $freeCols, ')
          ..write('freeRows: $freeRows')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    color,
    icon,
    libraryId,
    createdAt,
    boardKey,
    updatedAt,
    layouts,
    freeCols,
    freeRows,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SoundBoard &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color &&
          other.icon == this.icon &&
          other.libraryId == this.libraryId &&
          other.createdAt == this.createdAt &&
          other.boardKey == this.boardKey &&
          other.updatedAt == this.updatedAt &&
          other.layouts == this.layouts &&
          other.freeCols == this.freeCols &&
          other.freeRows == this.freeRows);
}

class SoundBoardsCompanion extends UpdateCompanion<SoundBoard> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> color;
  final Value<int?> icon;
  final Value<int?> libraryId;
  final Value<DateTime> createdAt;
  final Value<String?> boardKey;
  final Value<DateTime> updatedAt;
  final Value<String> layouts;
  final Value<int> freeCols;
  final Value<int> freeRows;
  const SoundBoardsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.boardKey = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.layouts = const Value.absent(),
    this.freeCols = const Value.absent(),
    this.freeRows = const Value.absent(),
  });
  SoundBoardsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.boardKey = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.layouts = const Value.absent(),
    this.freeCols = const Value.absent(),
    this.freeRows = const Value.absent(),
  }) : name = Value(name);
  static Insertable<SoundBoard> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? color,
    Expression<int>? icon,
    Expression<int>? libraryId,
    Expression<DateTime>? createdAt,
    Expression<String>? boardKey,
    Expression<DateTime>? updatedAt,
    Expression<String>? layouts,
    Expression<int>? freeCols,
    Expression<int>? freeRows,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (icon != null) 'icon': icon,
      if (libraryId != null) 'library_id': libraryId,
      if (createdAt != null) 'created_at': createdAt,
      if (boardKey != null) 'board_key': boardKey,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (layouts != null) 'layouts': layouts,
      if (freeCols != null) 'free_cols': freeCols,
      if (freeRows != null) 'free_rows': freeRows,
    });
  }

  SoundBoardsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? color,
    Value<int?>? icon,
    Value<int?>? libraryId,
    Value<DateTime>? createdAt,
    Value<String?>? boardKey,
    Value<DateTime>? updatedAt,
    Value<String>? layouts,
    Value<int>? freeCols,
    Value<int>? freeRows,
  }) {
    return SoundBoardsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      libraryId: libraryId ?? this.libraryId,
      createdAt: createdAt ?? this.createdAt,
      boardKey: boardKey ?? this.boardKey,
      updatedAt: updatedAt ?? this.updatedAt,
      layouts: layouts ?? this.layouts,
      freeCols: freeCols ?? this.freeCols,
      freeRows: freeRows ?? this.freeRows,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (icon.present) {
      map['icon'] = Variable<int>(icon.value);
    }
    if (libraryId.present) {
      map['library_id'] = Variable<int>(libraryId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (boardKey.present) {
      map['board_key'] = Variable<String>(boardKey.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (layouts.present) {
      map['layouts'] = Variable<String>(layouts.value);
    }
    if (freeCols.present) {
      map['free_cols'] = Variable<int>(freeCols.value);
    }
    if (freeRows.present) {
      map['free_rows'] = Variable<int>(freeRows.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoundBoardsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('libraryId: $libraryId, ')
          ..write('createdAt: $createdAt, ')
          ..write('boardKey: $boardKey, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('layouts: $layouts, ')
          ..write('freeCols: $freeCols, ')
          ..write('freeRows: $freeRows')
          ..write(')'))
        .toString();
  }
}

class $WatchedPathsTable extends WatchedPaths
    with TableInfo<$WatchedPathsTable, WatchedPath> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchedPathsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDirectoryMeta = const VerificationMeta(
    'isDirectory',
  );
  @override
  late final GeneratedColumn<bool> isDirectory = GeneratedColumn<bool>(
    'is_directory',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_directory" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _accountEmailMeta = const VerificationMeta(
    'accountEmail',
  );
  @override
  late final GeneratedColumn<String> accountEmail = GeneratedColumn<String>(
    'account_email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _driveFileIdMeta = const VerificationMeta(
    'driveFileId',
  );
  @override
  late final GeneratedColumn<String> driveFileId = GeneratedColumn<String>(
    'drive_file_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    path,
    isDirectory,
    accountEmail,
    driveFileId,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watched_paths';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchedPath> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('is_directory')) {
      context.handle(
        _isDirectoryMeta,
        isDirectory.isAcceptableOrUnknown(
          data['is_directory']!,
          _isDirectoryMeta,
        ),
      );
    }
    if (data.containsKey('account_email')) {
      context.handle(
        _accountEmailMeta,
        accountEmail.isAcceptableOrUnknown(
          data['account_email']!,
          _accountEmailMeta,
        ),
      );
    }
    if (data.containsKey('drive_file_id')) {
      context.handle(
        _driveFileIdMeta,
        driveFileId.isAcceptableOrUnknown(
          data['drive_file_id']!,
          _driveFileIdMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WatchedPath map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchedPath(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      isDirectory: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_directory'],
      )!,
      accountEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_email'],
      ),
      driveFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drive_file_id'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $WatchedPathsTable createAlias(String alias) {
    return $WatchedPathsTable(attachedDatabase, alias);
  }
}

class WatchedPath extends DataClass implements Insertable<WatchedPath> {
  final int id;
  final String path;
  final bool isDirectory;

  /// E-mail du propriétaire Drive (dossiers SAF cloud), si résolu.
  final String? accountEmail;

  /// Identifiant fichier Drive extrait de l'URI SAF, pour résolution API.
  final String? driveFileId;
  final DateTime addedAt;
  const WatchedPath({
    required this.id,
    required this.path,
    required this.isDirectory,
    this.accountEmail,
    this.driveFileId,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['path'] = Variable<String>(path);
    map['is_directory'] = Variable<bool>(isDirectory);
    if (!nullToAbsent || accountEmail != null) {
      map['account_email'] = Variable<String>(accountEmail);
    }
    if (!nullToAbsent || driveFileId != null) {
      map['drive_file_id'] = Variable<String>(driveFileId);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  WatchedPathsCompanion toCompanion(bool nullToAbsent) {
    return WatchedPathsCompanion(
      id: Value(id),
      path: Value(path),
      isDirectory: Value(isDirectory),
      accountEmail: accountEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(accountEmail),
      driveFileId: driveFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(driveFileId),
      addedAt: Value(addedAt),
    );
  }

  factory WatchedPath.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchedPath(
      id: serializer.fromJson<int>(json['id']),
      path: serializer.fromJson<String>(json['path']),
      isDirectory: serializer.fromJson<bool>(json['isDirectory']),
      accountEmail: serializer.fromJson<String?>(json['accountEmail']),
      driveFileId: serializer.fromJson<String?>(json['driveFileId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'path': serializer.toJson<String>(path),
      'isDirectory': serializer.toJson<bool>(isDirectory),
      'accountEmail': serializer.toJson<String?>(accountEmail),
      'driveFileId': serializer.toJson<String?>(driveFileId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  WatchedPath copyWith({
    int? id,
    String? path,
    bool? isDirectory,
    Value<String?> accountEmail = const Value.absent(),
    Value<String?> driveFileId = const Value.absent(),
    DateTime? addedAt,
  }) => WatchedPath(
    id: id ?? this.id,
    path: path ?? this.path,
    isDirectory: isDirectory ?? this.isDirectory,
    accountEmail: accountEmail.present ? accountEmail.value : this.accountEmail,
    driveFileId: driveFileId.present ? driveFileId.value : this.driveFileId,
    addedAt: addedAt ?? this.addedAt,
  );
  WatchedPath copyWithCompanion(WatchedPathsCompanion data) {
    return WatchedPath(
      id: data.id.present ? data.id.value : this.id,
      path: data.path.present ? data.path.value : this.path,
      isDirectory: data.isDirectory.present
          ? data.isDirectory.value
          : this.isDirectory,
      accountEmail: data.accountEmail.present
          ? data.accountEmail.value
          : this.accountEmail,
      driveFileId: data.driveFileId.present
          ? data.driveFileId.value
          : this.driveFileId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchedPath(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('isDirectory: $isDirectory, ')
          ..write('accountEmail: $accountEmail, ')
          ..write('driveFileId: $driveFileId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, path, isDirectory, accountEmail, driveFileId, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchedPath &&
          other.id == this.id &&
          other.path == this.path &&
          other.isDirectory == this.isDirectory &&
          other.accountEmail == this.accountEmail &&
          other.driveFileId == this.driveFileId &&
          other.addedAt == this.addedAt);
}

class WatchedPathsCompanion extends UpdateCompanion<WatchedPath> {
  final Value<int> id;
  final Value<String> path;
  final Value<bool> isDirectory;
  final Value<String?> accountEmail;
  final Value<String?> driveFileId;
  final Value<DateTime> addedAt;
  const WatchedPathsCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.isDirectory = const Value.absent(),
    this.accountEmail = const Value.absent(),
    this.driveFileId = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  WatchedPathsCompanion.insert({
    this.id = const Value.absent(),
    required String path,
    this.isDirectory = const Value.absent(),
    this.accountEmail = const Value.absent(),
    this.driveFileId = const Value.absent(),
    this.addedAt = const Value.absent(),
  }) : path = Value(path);
  static Insertable<WatchedPath> custom({
    Expression<int>? id,
    Expression<String>? path,
    Expression<bool>? isDirectory,
    Expression<String>? accountEmail,
    Expression<String>? driveFileId,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (isDirectory != null) 'is_directory': isDirectory,
      if (accountEmail != null) 'account_email': accountEmail,
      if (driveFileId != null) 'drive_file_id': driveFileId,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  WatchedPathsCompanion copyWith({
    Value<int>? id,
    Value<String>? path,
    Value<bool>? isDirectory,
    Value<String?>? accountEmail,
    Value<String?>? driveFileId,
    Value<DateTime>? addedAt,
  }) {
    return WatchedPathsCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      isDirectory: isDirectory ?? this.isDirectory,
      accountEmail: accountEmail ?? this.accountEmail,
      driveFileId: driveFileId ?? this.driveFileId,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (isDirectory.present) {
      map['is_directory'] = Variable<bool>(isDirectory.value);
    }
    if (accountEmail.present) {
      map['account_email'] = Variable<String>(accountEmail.value);
    }
    if (driveFileId.present) {
      map['drive_file_id'] = Variable<String>(driveFileId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchedPathsCompanion(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('isDirectory: $isDirectory, ')
          ..write('accountEmail: $accountEmail, ')
          ..write('driveFileId: $driveFileId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $PadsTable extends Pads with TableInfo<$PadsTable, Pad> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _boardIdMeta = const VerificationMeta(
    'boardId',
  );
  @override
  late final GeneratedColumn<int> boardId = GeneratedColumn<int>(
    'board_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sound_boards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rowIndexMeta = const VerificationMeta(
    'rowIndex',
  );
  @override
  late final GeneratedColumn<int> rowIndex = GeneratedColumn<int>(
    'row_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PadPlayMode, int> playMode =
      GeneratedColumn<int>(
        'play_mode',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<PadPlayMode>($PadsTable.$converterplayMode);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _hotkeyMeta = const VerificationMeta('hotkey');
  @override
  late final GeneratedColumn<int> hotkey = GeneratedColumn<int>(
    'hotkey',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _freeColMeta = const VerificationMeta(
    'freeCol',
  );
  @override
  late final GeneratedColumn<int> freeCol = GeneratedColumn<int>(
    'free_col',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _freeRowMeta = const VerificationMeta(
    'freeRow',
  );
  @override
  late final GeneratedColumn<int> freeRow = GeneratedColumn<int>(
    'free_row',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    boardId,
    name,
    color,
    sortOrder,
    rowIndex,
    playMode,
    createdAt,
    hotkey,
    freeCol,
    freeRow,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pads';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pad> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('board_id')) {
      context.handle(
        _boardIdMeta,
        boardId.isAcceptableOrUnknown(data['board_id']!, _boardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_boardIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('row_index')) {
      context.handle(
        _rowIndexMeta,
        rowIndex.isAcceptableOrUnknown(data['row_index']!, _rowIndexMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('hotkey')) {
      context.handle(
        _hotkeyMeta,
        hotkey.isAcceptableOrUnknown(data['hotkey']!, _hotkeyMeta),
      );
    }
    if (data.containsKey('free_col')) {
      context.handle(
        _freeColMeta,
        freeCol.isAcceptableOrUnknown(data['free_col']!, _freeColMeta),
      );
    }
    if (data.containsKey('free_row')) {
      context.handle(
        _freeRowMeta,
        freeRow.isAcceptableOrUnknown(data['free_row']!, _freeRowMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pad map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pad(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      boardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}board_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      rowIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_index'],
      )!,
      playMode: $PadsTable.$converterplayMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}play_mode'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      hotkey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hotkey'],
      ),
      freeCol: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_col'],
      ),
      freeRow: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_row'],
      ),
    );
  }

  @override
  $PadsTable createAlias(String alias) {
    return $PadsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PadPlayMode, int, int> $converterplayMode =
      const EnumIndexConverter<PadPlayMode>(PadPlayMode.values);
}

class Pad extends DataClass implements Insertable<Pad> {
  final int id;
  final int boardId;
  final String? name;
  final int? color;
  final int sortOrder;
  final int rowIndex;
  final PadPlayMode playMode;
  final DateTime createdAt;

  /// Touche qui déclenche le pad (`LogicalKeyboardKey.keyId`), sa place dans la
  /// vue clavier de la scène (décision 0054) ; null = aucune. Appartient au pad
  /// donc à son board : elle voyage avec lui dans le snapshot racine.
  final int? hotkey;

  /// Cellule du pad dans la vue « Libre » de la scène (décision 0055) : colonne
  /// et rangée, 0-based, toujours ensemble ; null = pas posé (dans la réserve).
  final int? freeCol;
  final int? freeRow;
  const Pad({
    required this.id,
    required this.boardId,
    this.name,
    this.color,
    required this.sortOrder,
    required this.rowIndex,
    required this.playMode,
    required this.createdAt,
    this.hotkey,
    this.freeCol,
    this.freeRow,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['board_id'] = Variable<int>(boardId);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<int>(color);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['row_index'] = Variable<int>(rowIndex);
    {
      map['play_mode'] = Variable<int>(
        $PadsTable.$converterplayMode.toSql(playMode),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || hotkey != null) {
      map['hotkey'] = Variable<int>(hotkey);
    }
    if (!nullToAbsent || freeCol != null) {
      map['free_col'] = Variable<int>(freeCol);
    }
    if (!nullToAbsent || freeRow != null) {
      map['free_row'] = Variable<int>(freeRow);
    }
    return map;
  }

  PadsCompanion toCompanion(bool nullToAbsent) {
    return PadsCompanion(
      id: Value(id),
      boardId: Value(boardId),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      sortOrder: Value(sortOrder),
      rowIndex: Value(rowIndex),
      playMode: Value(playMode),
      createdAt: Value(createdAt),
      hotkey: hotkey == null && nullToAbsent
          ? const Value.absent()
          : Value(hotkey),
      freeCol: freeCol == null && nullToAbsent
          ? const Value.absent()
          : Value(freeCol),
      freeRow: freeRow == null && nullToAbsent
          ? const Value.absent()
          : Value(freeRow),
    );
  }

  factory Pad.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pad(
      id: serializer.fromJson<int>(json['id']),
      boardId: serializer.fromJson<int>(json['boardId']),
      name: serializer.fromJson<String?>(json['name']),
      color: serializer.fromJson<int?>(json['color']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      rowIndex: serializer.fromJson<int>(json['rowIndex']),
      playMode: $PadsTable.$converterplayMode.fromJson(
        serializer.fromJson<int>(json['playMode']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      hotkey: serializer.fromJson<int?>(json['hotkey']),
      freeCol: serializer.fromJson<int?>(json['freeCol']),
      freeRow: serializer.fromJson<int?>(json['freeRow']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'boardId': serializer.toJson<int>(boardId),
      'name': serializer.toJson<String?>(name),
      'color': serializer.toJson<int?>(color),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'rowIndex': serializer.toJson<int>(rowIndex),
      'playMode': serializer.toJson<int>(
        $PadsTable.$converterplayMode.toJson(playMode),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'hotkey': serializer.toJson<int?>(hotkey),
      'freeCol': serializer.toJson<int?>(freeCol),
      'freeRow': serializer.toJson<int?>(freeRow),
    };
  }

  Pad copyWith({
    int? id,
    int? boardId,
    Value<String?> name = const Value.absent(),
    Value<int?> color = const Value.absent(),
    int? sortOrder,
    int? rowIndex,
    PadPlayMode? playMode,
    DateTime? createdAt,
    Value<int?> hotkey = const Value.absent(),
    Value<int?> freeCol = const Value.absent(),
    Value<int?> freeRow = const Value.absent(),
  }) => Pad(
    id: id ?? this.id,
    boardId: boardId ?? this.boardId,
    name: name.present ? name.value : this.name,
    color: color.present ? color.value : this.color,
    sortOrder: sortOrder ?? this.sortOrder,
    rowIndex: rowIndex ?? this.rowIndex,
    playMode: playMode ?? this.playMode,
    createdAt: createdAt ?? this.createdAt,
    hotkey: hotkey.present ? hotkey.value : this.hotkey,
    freeCol: freeCol.present ? freeCol.value : this.freeCol,
    freeRow: freeRow.present ? freeRow.value : this.freeRow,
  );
  Pad copyWithCompanion(PadsCompanion data) {
    return Pad(
      id: data.id.present ? data.id.value : this.id,
      boardId: data.boardId.present ? data.boardId.value : this.boardId,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      rowIndex: data.rowIndex.present ? data.rowIndex.value : this.rowIndex,
      playMode: data.playMode.present ? data.playMode.value : this.playMode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      hotkey: data.hotkey.present ? data.hotkey.value : this.hotkey,
      freeCol: data.freeCol.present ? data.freeCol.value : this.freeCol,
      freeRow: data.freeRow.present ? data.freeRow.value : this.freeRow,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pad(')
          ..write('id: $id, ')
          ..write('boardId: $boardId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowIndex: $rowIndex, ')
          ..write('playMode: $playMode, ')
          ..write('createdAt: $createdAt, ')
          ..write('hotkey: $hotkey, ')
          ..write('freeCol: $freeCol, ')
          ..write('freeRow: $freeRow')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    boardId,
    name,
    color,
    sortOrder,
    rowIndex,
    playMode,
    createdAt,
    hotkey,
    freeCol,
    freeRow,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pad &&
          other.id == this.id &&
          other.boardId == this.boardId &&
          other.name == this.name &&
          other.color == this.color &&
          other.sortOrder == this.sortOrder &&
          other.rowIndex == this.rowIndex &&
          other.playMode == this.playMode &&
          other.createdAt == this.createdAt &&
          other.hotkey == this.hotkey &&
          other.freeCol == this.freeCol &&
          other.freeRow == this.freeRow);
}

class PadsCompanion extends UpdateCompanion<Pad> {
  final Value<int> id;
  final Value<int> boardId;
  final Value<String?> name;
  final Value<int?> color;
  final Value<int> sortOrder;
  final Value<int> rowIndex;
  final Value<PadPlayMode> playMode;
  final Value<DateTime> createdAt;
  final Value<int?> hotkey;
  final Value<int?> freeCol;
  final Value<int?> freeRow;
  const PadsCompanion({
    this.id = const Value.absent(),
    this.boardId = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowIndex = const Value.absent(),
    this.playMode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.hotkey = const Value.absent(),
    this.freeCol = const Value.absent(),
    this.freeRow = const Value.absent(),
  });
  PadsCompanion.insert({
    this.id = const Value.absent(),
    required int boardId,
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowIndex = const Value.absent(),
    this.playMode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.hotkey = const Value.absent(),
    this.freeCol = const Value.absent(),
    this.freeRow = const Value.absent(),
  }) : boardId = Value(boardId);
  static Insertable<Pad> custom({
    Expression<int>? id,
    Expression<int>? boardId,
    Expression<String>? name,
    Expression<int>? color,
    Expression<int>? sortOrder,
    Expression<int>? rowIndex,
    Expression<int>? playMode,
    Expression<DateTime>? createdAt,
    Expression<int>? hotkey,
    Expression<int>? freeCol,
    Expression<int>? freeRow,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boardId != null) 'board_id': boardId,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowIndex != null) 'row_index': rowIndex,
      if (playMode != null) 'play_mode': playMode,
      if (createdAt != null) 'created_at': createdAt,
      if (hotkey != null) 'hotkey': hotkey,
      if (freeCol != null) 'free_col': freeCol,
      if (freeRow != null) 'free_row': freeRow,
    });
  }

  PadsCompanion copyWith({
    Value<int>? id,
    Value<int>? boardId,
    Value<String?>? name,
    Value<int?>? color,
    Value<int>? sortOrder,
    Value<int>? rowIndex,
    Value<PadPlayMode>? playMode,
    Value<DateTime>? createdAt,
    Value<int?>? hotkey,
    Value<int?>? freeCol,
    Value<int?>? freeRow,
  }) {
    return PadsCompanion(
      id: id ?? this.id,
      boardId: boardId ?? this.boardId,
      name: name ?? this.name,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
      rowIndex: rowIndex ?? this.rowIndex,
      playMode: playMode ?? this.playMode,
      createdAt: createdAt ?? this.createdAt,
      hotkey: hotkey ?? this.hotkey,
      freeCol: freeCol ?? this.freeCol,
      freeRow: freeRow ?? this.freeRow,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (boardId.present) {
      map['board_id'] = Variable<int>(boardId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowIndex.present) {
      map['row_index'] = Variable<int>(rowIndex.value);
    }
    if (playMode.present) {
      map['play_mode'] = Variable<int>(
        $PadsTable.$converterplayMode.toSql(playMode.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (hotkey.present) {
      map['hotkey'] = Variable<int>(hotkey.value);
    }
    if (freeCol.present) {
      map['free_col'] = Variable<int>(freeCol.value);
    }
    if (freeRow.present) {
      map['free_row'] = Variable<int>(freeRow.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PadsCompanion(')
          ..write('id: $id, ')
          ..write('boardId: $boardId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowIndex: $rowIndex, ')
          ..write('playMode: $playMode, ')
          ..write('createdAt: $createdAt, ')
          ..write('hotkey: $hotkey, ')
          ..write('freeCol: $freeCol, ')
          ..write('freeRow: $freeRow')
          ..write(')'))
        .toString();
  }
}

class $PadSoundsTable extends PadSounds
    with TableInfo<$PadSoundsTable, PadSound> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PadSoundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _padIdMeta = const VerificationMeta('padId');
  @override
  late final GeneratedColumn<int> padId = GeneratedColumn<int>(
    'pad_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pads (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _soundIdMeta = const VerificationMeta(
    'soundId',
  );
  @override
  late final GeneratedColumn<int> soundId = GeneratedColumn<int>(
    'sound_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sounds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [padId, soundId, sortOrder, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pad_sounds';
  @override
  VerificationContext validateIntegrity(
    Insertable<PadSound> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pad_id')) {
      context.handle(
        _padIdMeta,
        padId.isAcceptableOrUnknown(data['pad_id']!, _padIdMeta),
      );
    } else if (isInserting) {
      context.missing(_padIdMeta);
    }
    if (data.containsKey('sound_id')) {
      context.handle(
        _soundIdMeta,
        soundId.isAcceptableOrUnknown(data['sound_id']!, _soundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_soundIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {padId, soundId};
  @override
  PadSound map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PadSound(
      padId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pad_id'],
      )!,
      soundId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sound_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $PadSoundsTable createAlias(String alias) {
    return $PadSoundsTable(attachedDatabase, alias);
  }
}

class PadSound extends DataClass implements Insertable<PadSound> {
  final int padId;
  final int soundId;
  final int sortOrder;
  final DateTime addedAt;
  const PadSound({
    required this.padId,
    required this.soundId,
    required this.sortOrder,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pad_id'] = Variable<int>(padId);
    map['sound_id'] = Variable<int>(soundId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  PadSoundsCompanion toCompanion(bool nullToAbsent) {
    return PadSoundsCompanion(
      padId: Value(padId),
      soundId: Value(soundId),
      sortOrder: Value(sortOrder),
      addedAt: Value(addedAt),
    );
  }

  factory PadSound.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PadSound(
      padId: serializer.fromJson<int>(json['padId']),
      soundId: serializer.fromJson<int>(json['soundId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'padId': serializer.toJson<int>(padId),
      'soundId': serializer.toJson<int>(soundId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  PadSound copyWith({
    int? padId,
    int? soundId,
    int? sortOrder,
    DateTime? addedAt,
  }) => PadSound(
    padId: padId ?? this.padId,
    soundId: soundId ?? this.soundId,
    sortOrder: sortOrder ?? this.sortOrder,
    addedAt: addedAt ?? this.addedAt,
  );
  PadSound copyWithCompanion(PadSoundsCompanion data) {
    return PadSound(
      padId: data.padId.present ? data.padId.value : this.padId,
      soundId: data.soundId.present ? data.soundId.value : this.soundId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PadSound(')
          ..write('padId: $padId, ')
          ..write('soundId: $soundId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(padId, soundId, sortOrder, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PadSound &&
          other.padId == this.padId &&
          other.soundId == this.soundId &&
          other.sortOrder == this.sortOrder &&
          other.addedAt == this.addedAt);
}

class PadSoundsCompanion extends UpdateCompanion<PadSound> {
  final Value<int> padId;
  final Value<int> soundId;
  final Value<int> sortOrder;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const PadSoundsCompanion({
    this.padId = const Value.absent(),
    this.soundId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PadSoundsCompanion.insert({
    required int padId,
    required int soundId,
    this.sortOrder = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : padId = Value(padId),
       soundId = Value(soundId);
  static Insertable<PadSound> custom({
    Expression<int>? padId,
    Expression<int>? soundId,
    Expression<int>? sortOrder,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (padId != null) 'pad_id': padId,
      if (soundId != null) 'sound_id': soundId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PadSoundsCompanion copyWith({
    Value<int>? padId,
    Value<int>? soundId,
    Value<int>? sortOrder,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return PadSoundsCompanion(
      padId: padId ?? this.padId,
      soundId: soundId ?? this.soundId,
      sortOrder: sortOrder ?? this.sortOrder,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (padId.present) {
      map['pad_id'] = Variable<int>(padId.value);
    }
    if (soundId.present) {
      map['sound_id'] = Variable<int>(soundId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PadSoundsCompanion(')
          ..write('padId: $padId, ')
          ..write('soundId: $soundId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedMultipadsTable extends SavedMultipads
    with TableInfo<$SavedMultipadsTable, SavedMultipad> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMultipadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _multipadKeyMeta = const VerificationMeta(
    'multipadKey',
  );
  @override
  late final GeneratedColumn<String> multipadKey = GeneratedColumn<String>(
    'multipad_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PadPlayMode, int> playMode =
      GeneratedColumn<int>(
        'play_mode',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<PadPlayMode>($SavedMultipadsTable.$converterplayMode);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _libraryIdMeta = const VerificationMeta(
    'libraryId',
  );
  @override
  late final GeneratedColumn<int> libraryId = GeneratedColumn<int>(
    'library_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libraries (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _lastPlayedAtMeta = const VerificationMeta(
    'lastPlayedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPlayedAt = GeneratedColumn<DateTime>(
    'last_played_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    multipadKey,
    name,
    color,
    playMode,
    createdAt,
    updatedAt,
    libraryId,
    lastPlayedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_multipads';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMultipad> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('multipad_key')) {
      context.handle(
        _multipadKeyMeta,
        multipadKey.isAcceptableOrUnknown(
          data['multipad_key']!,
          _multipadKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_multipadKeyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('library_id')) {
      context.handle(
        _libraryIdMeta,
        libraryId.isAcceptableOrUnknown(data['library_id']!, _libraryIdMeta),
      );
    }
    if (data.containsKey('last_played_at')) {
      context.handle(
        _lastPlayedAtMeta,
        lastPlayedAt.isAcceptableOrUnknown(
          data['last_played_at']!,
          _lastPlayedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {multipadKey},
  ];
  @override
  SavedMultipad map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMultipad(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      multipadKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}multipad_key'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      ),
      playMode: $SavedMultipadsTable.$converterplayMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}play_mode'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      libraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}library_id'],
      ),
      lastPlayedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_played_at'],
      ),
    );
  }

  @override
  $SavedMultipadsTable createAlias(String alias) {
    return $SavedMultipadsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PadPlayMode, int, int> $converterplayMode =
      const EnumIndexConverter<PadPlayMode>(PadPlayMode.values);
}

class SavedMultipad extends DataClass implements Insertable<SavedMultipad> {
  final int id;

  /// Identité stable et PORTABLE (UUID), pour reconnaître le même modèle d'un
  /// appareil à l'autre quand ils seront synchronisés. Unique.
  final String multipadKey;
  final String name;
  final int? color;
  final PadPlayMode playMode;
  final DateTime createdAt;

  /// Dernière modification : arbitre la fusion « dernier écrivain gagne ».
  final DateTime updatedAt;

  /// Bibliothèque Drive propriétaire (v53), celle du plateau d'où le modèle a
  /// été enregistré ; null = modèle local, jamais synchronisé. Retirer la
  /// bibliothèque le rend local (il n'est pas supprimé), comme une scène.
  final int? libraryId;

  /// Dernière lecture depuis la recherche-éclair (v54), pour le parcours des
  /// récents. Annotation locale, comme `sounds.last_played_at` : absente du
  /// snapshot, et écrite sans toucher `updated_at` (sinon chaque lecture
  /// gagnerait la fusion « dernier écrivain gagne » sur les autres appareils).
  final DateTime? lastPlayedAt;
  const SavedMultipad({
    required this.id,
    required this.multipadKey,
    required this.name,
    this.color,
    required this.playMode,
    required this.createdAt,
    required this.updatedAt,
    this.libraryId,
    this.lastPlayedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['multipad_key'] = Variable<String>(multipadKey);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<int>(color);
    }
    {
      map['play_mode'] = Variable<int>(
        $SavedMultipadsTable.$converterplayMode.toSql(playMode),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || libraryId != null) {
      map['library_id'] = Variable<int>(libraryId);
    }
    if (!nullToAbsent || lastPlayedAt != null) {
      map['last_played_at'] = Variable<DateTime>(lastPlayedAt);
    }
    return map;
  }

  SavedMultipadsCompanion toCompanion(bool nullToAbsent) {
    return SavedMultipadsCompanion(
      id: Value(id),
      multipadKey: Value(multipadKey),
      name: Value(name),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      playMode: Value(playMode),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      libraryId: libraryId == null && nullToAbsent
          ? const Value.absent()
          : Value(libraryId),
      lastPlayedAt: lastPlayedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPlayedAt),
    );
  }

  factory SavedMultipad.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMultipad(
      id: serializer.fromJson<int>(json['id']),
      multipadKey: serializer.fromJson<String>(json['multipadKey']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<int?>(json['color']),
      playMode: $SavedMultipadsTable.$converterplayMode.fromJson(
        serializer.fromJson<int>(json['playMode']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      libraryId: serializer.fromJson<int?>(json['libraryId']),
      lastPlayedAt: serializer.fromJson<DateTime?>(json['lastPlayedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'multipadKey': serializer.toJson<String>(multipadKey),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<int?>(color),
      'playMode': serializer.toJson<int>(
        $SavedMultipadsTable.$converterplayMode.toJson(playMode),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'libraryId': serializer.toJson<int?>(libraryId),
      'lastPlayedAt': serializer.toJson<DateTime?>(lastPlayedAt),
    };
  }

  SavedMultipad copyWith({
    int? id,
    String? multipadKey,
    String? name,
    Value<int?> color = const Value.absent(),
    PadPlayMode? playMode,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<int?> libraryId = const Value.absent(),
    Value<DateTime?> lastPlayedAt = const Value.absent(),
  }) => SavedMultipad(
    id: id ?? this.id,
    multipadKey: multipadKey ?? this.multipadKey,
    name: name ?? this.name,
    color: color.present ? color.value : this.color,
    playMode: playMode ?? this.playMode,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    libraryId: libraryId.present ? libraryId.value : this.libraryId,
    lastPlayedAt: lastPlayedAt.present ? lastPlayedAt.value : this.lastPlayedAt,
  );
  SavedMultipad copyWithCompanion(SavedMultipadsCompanion data) {
    return SavedMultipad(
      id: data.id.present ? data.id.value : this.id,
      multipadKey: data.multipadKey.present
          ? data.multipadKey.value
          : this.multipadKey,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      playMode: data.playMode.present ? data.playMode.value : this.playMode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      libraryId: data.libraryId.present ? data.libraryId.value : this.libraryId,
      lastPlayedAt: data.lastPlayedAt.present
          ? data.lastPlayedAt.value
          : this.lastPlayedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMultipad(')
          ..write('id: $id, ')
          ..write('multipadKey: $multipadKey, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('playMode: $playMode, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('libraryId: $libraryId, ')
          ..write('lastPlayedAt: $lastPlayedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    multipadKey,
    name,
    color,
    playMode,
    createdAt,
    updatedAt,
    libraryId,
    lastPlayedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMultipad &&
          other.id == this.id &&
          other.multipadKey == this.multipadKey &&
          other.name == this.name &&
          other.color == this.color &&
          other.playMode == this.playMode &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.libraryId == this.libraryId &&
          other.lastPlayedAt == this.lastPlayedAt);
}

class SavedMultipadsCompanion extends UpdateCompanion<SavedMultipad> {
  final Value<int> id;
  final Value<String> multipadKey;
  final Value<String> name;
  final Value<int?> color;
  final Value<PadPlayMode> playMode;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int?> libraryId;
  final Value<DateTime?> lastPlayedAt;
  const SavedMultipadsCompanion({
    this.id = const Value.absent(),
    this.multipadKey = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.playMode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
  });
  SavedMultipadsCompanion.insert({
    this.id = const Value.absent(),
    required String multipadKey,
    required String name,
    this.color = const Value.absent(),
    this.playMode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
  }) : multipadKey = Value(multipadKey),
       name = Value(name);
  static Insertable<SavedMultipad> custom({
    Expression<int>? id,
    Expression<String>? multipadKey,
    Expression<String>? name,
    Expression<int>? color,
    Expression<int>? playMode,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? libraryId,
    Expression<DateTime>? lastPlayedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (multipadKey != null) 'multipad_key': multipadKey,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (playMode != null) 'play_mode': playMode,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (libraryId != null) 'library_id': libraryId,
      if (lastPlayedAt != null) 'last_played_at': lastPlayedAt,
    });
  }

  SavedMultipadsCompanion copyWith({
    Value<int>? id,
    Value<String>? multipadKey,
    Value<String>? name,
    Value<int?>? color,
    Value<PadPlayMode>? playMode,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int?>? libraryId,
    Value<DateTime?>? lastPlayedAt,
  }) {
    return SavedMultipadsCompanion(
      id: id ?? this.id,
      multipadKey: multipadKey ?? this.multipadKey,
      name: name ?? this.name,
      color: color ?? this.color,
      playMode: playMode ?? this.playMode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      libraryId: libraryId ?? this.libraryId,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (multipadKey.present) {
      map['multipad_key'] = Variable<String>(multipadKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (playMode.present) {
      map['play_mode'] = Variable<int>(
        $SavedMultipadsTable.$converterplayMode.toSql(playMode.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (libraryId.present) {
      map['library_id'] = Variable<int>(libraryId.value);
    }
    if (lastPlayedAt.present) {
      map['last_played_at'] = Variable<DateTime>(lastPlayedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMultipadsCompanion(')
          ..write('id: $id, ')
          ..write('multipadKey: $multipadKey, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('playMode: $playMode, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('libraryId: $libraryId, ')
          ..write('lastPlayedAt: $lastPlayedAt')
          ..write(')'))
        .toString();
  }
}

class $SavedMultipadSoundsTable extends SavedMultipadSounds
    with TableInfo<$SavedMultipadSoundsTable, SavedMultipadSound> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMultipadSoundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _multipadIdMeta = const VerificationMeta(
    'multipadId',
  );
  @override
  late final GeneratedColumn<int> multipadId = GeneratedColumn<int>(
    'multipad_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES saved_multipads (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _soundIdMeta = const VerificationMeta(
    'soundId',
  );
  @override
  late final GeneratedColumn<int> soundId = GeneratedColumn<int>(
    'sound_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sounds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [multipadId, soundId, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_multipad_sounds';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMultipadSound> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('multipad_id')) {
      context.handle(
        _multipadIdMeta,
        multipadId.isAcceptableOrUnknown(data['multipad_id']!, _multipadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_multipadIdMeta);
    }
    if (data.containsKey('sound_id')) {
      context.handle(
        _soundIdMeta,
        soundId.isAcceptableOrUnknown(data['sound_id']!, _soundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_soundIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {multipadId, soundId};
  @override
  SavedMultipadSound map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMultipadSound(
      multipadId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}multipad_id'],
      )!,
      soundId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sound_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $SavedMultipadSoundsTable createAlias(String alias) {
    return $SavedMultipadSoundsTable(attachedDatabase, alias);
  }
}

class SavedMultipadSound extends DataClass
    implements Insertable<SavedMultipadSound> {
  final int multipadId;
  final int soundId;
  final int sortOrder;
  const SavedMultipadSound({
    required this.multipadId,
    required this.soundId,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['multipad_id'] = Variable<int>(multipadId);
    map['sound_id'] = Variable<int>(soundId);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SavedMultipadSoundsCompanion toCompanion(bool nullToAbsent) {
    return SavedMultipadSoundsCompanion(
      multipadId: Value(multipadId),
      soundId: Value(soundId),
      sortOrder: Value(sortOrder),
    );
  }

  factory SavedMultipadSound.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMultipadSound(
      multipadId: serializer.fromJson<int>(json['multipadId']),
      soundId: serializer.fromJson<int>(json['soundId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'multipadId': serializer.toJson<int>(multipadId),
      'soundId': serializer.toJson<int>(soundId),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  SavedMultipadSound copyWith({
    int? multipadId,
    int? soundId,
    int? sortOrder,
  }) => SavedMultipadSound(
    multipadId: multipadId ?? this.multipadId,
    soundId: soundId ?? this.soundId,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  SavedMultipadSound copyWithCompanion(SavedMultipadSoundsCompanion data) {
    return SavedMultipadSound(
      multipadId: data.multipadId.present
          ? data.multipadId.value
          : this.multipadId,
      soundId: data.soundId.present ? data.soundId.value : this.soundId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMultipadSound(')
          ..write('multipadId: $multipadId, ')
          ..write('soundId: $soundId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(multipadId, soundId, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMultipadSound &&
          other.multipadId == this.multipadId &&
          other.soundId == this.soundId &&
          other.sortOrder == this.sortOrder);
}

class SavedMultipadSoundsCompanion extends UpdateCompanion<SavedMultipadSound> {
  final Value<int> multipadId;
  final Value<int> soundId;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const SavedMultipadSoundsCompanion({
    this.multipadId = const Value.absent(),
    this.soundId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedMultipadSoundsCompanion.insert({
    required int multipadId,
    required int soundId,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : multipadId = Value(multipadId),
       soundId = Value(soundId);
  static Insertable<SavedMultipadSound> custom({
    Expression<int>? multipadId,
    Expression<int>? soundId,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (multipadId != null) 'multipad_id': multipadId,
      if (soundId != null) 'sound_id': soundId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedMultipadSoundsCompanion copyWith({
    Value<int>? multipadId,
    Value<int>? soundId,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return SavedMultipadSoundsCompanion(
      multipadId: multipadId ?? this.multipadId,
      soundId: soundId ?? this.soundId,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (multipadId.present) {
      map['multipad_id'] = Variable<int>(multipadId.value);
    }
    if (soundId.present) {
      map['sound_id'] = Variable<int>(soundId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMultipadSoundsCompanion(')
          ..write('multipadId: $multipadId, ')
          ..write('soundId: $soundId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedMultipadTombstonesTable extends SavedMultipadTombstones
    with TableInfo<$SavedMultipadTombstonesTable, SavedMultipadTombstone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMultipadTombstonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _multipadKeyMeta = const VerificationMeta(
    'multipadKey',
  );
  @override
  late final GeneratedColumn<String> multipadKey = GeneratedColumn<String>(
    'multipad_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _libraryIdMeta = const VerificationMeta(
    'libraryId',
  );
  @override
  late final GeneratedColumn<int> libraryId = GeneratedColumn<int>(
    'library_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES libraries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [multipadKey, libraryId, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_multipad_tombstones';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMultipadTombstone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('multipad_key')) {
      context.handle(
        _multipadKeyMeta,
        multipadKey.isAcceptableOrUnknown(
          data['multipad_key']!,
          _multipadKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_multipadKeyMeta);
    }
    if (data.containsKey('library_id')) {
      context.handle(
        _libraryIdMeta,
        libraryId.isAcceptableOrUnknown(data['library_id']!, _libraryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libraryIdMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {multipadKey};
  @override
  SavedMultipadTombstone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMultipadTombstone(
      multipadKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}multipad_key'],
      )!,
      libraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}library_id'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      )!,
    );
  }

  @override
  $SavedMultipadTombstonesTable createAlias(String alias) {
    return $SavedMultipadTombstonesTable(attachedDatabase, alias);
  }
}

class SavedMultipadTombstone extends DataClass
    implements Insertable<SavedMultipadTombstone> {
  final String multipadKey;
  final int libraryId;
  final DateTime deletedAt;
  const SavedMultipadTombstone({
    required this.multipadKey,
    required this.libraryId,
    required this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['multipad_key'] = Variable<String>(multipadKey);
    map['library_id'] = Variable<int>(libraryId);
    map['deleted_at'] = Variable<DateTime>(deletedAt);
    return map;
  }

  SavedMultipadTombstonesCompanion toCompanion(bool nullToAbsent) {
    return SavedMultipadTombstonesCompanion(
      multipadKey: Value(multipadKey),
      libraryId: Value(libraryId),
      deletedAt: Value(deletedAt),
    );
  }

  factory SavedMultipadTombstone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMultipadTombstone(
      multipadKey: serializer.fromJson<String>(json['multipadKey']),
      libraryId: serializer.fromJson<int>(json['libraryId']),
      deletedAt: serializer.fromJson<DateTime>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'multipadKey': serializer.toJson<String>(multipadKey),
      'libraryId': serializer.toJson<int>(libraryId),
      'deletedAt': serializer.toJson<DateTime>(deletedAt),
    };
  }

  SavedMultipadTombstone copyWith({
    String? multipadKey,
    int? libraryId,
    DateTime? deletedAt,
  }) => SavedMultipadTombstone(
    multipadKey: multipadKey ?? this.multipadKey,
    libraryId: libraryId ?? this.libraryId,
    deletedAt: deletedAt ?? this.deletedAt,
  );
  SavedMultipadTombstone copyWithCompanion(
    SavedMultipadTombstonesCompanion data,
  ) {
    return SavedMultipadTombstone(
      multipadKey: data.multipadKey.present
          ? data.multipadKey.value
          : this.multipadKey,
      libraryId: data.libraryId.present ? data.libraryId.value : this.libraryId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMultipadTombstone(')
          ..write('multipadKey: $multipadKey, ')
          ..write('libraryId: $libraryId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(multipadKey, libraryId, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMultipadTombstone &&
          other.multipadKey == this.multipadKey &&
          other.libraryId == this.libraryId &&
          other.deletedAt == this.deletedAt);
}

class SavedMultipadTombstonesCompanion
    extends UpdateCompanion<SavedMultipadTombstone> {
  final Value<String> multipadKey;
  final Value<int> libraryId;
  final Value<DateTime> deletedAt;
  final Value<int> rowid;
  const SavedMultipadTombstonesCompanion({
    this.multipadKey = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedMultipadTombstonesCompanion.insert({
    required String multipadKey,
    required int libraryId,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : multipadKey = Value(multipadKey),
       libraryId = Value(libraryId);
  static Insertable<SavedMultipadTombstone> custom({
    Expression<String>? multipadKey,
    Expression<int>? libraryId,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (multipadKey != null) 'multipad_key': multipadKey,
      if (libraryId != null) 'library_id': libraryId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedMultipadTombstonesCompanion copyWith({
    Value<String>? multipadKey,
    Value<int>? libraryId,
    Value<DateTime>? deletedAt,
    Value<int>? rowid,
  }) {
    return SavedMultipadTombstonesCompanion(
      multipadKey: multipadKey ?? this.multipadKey,
      libraryId: libraryId ?? this.libraryId,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (multipadKey.present) {
      map['multipad_key'] = Variable<String>(multipadKey.value);
    }
    if (libraryId.present) {
      map['library_id'] = Variable<int>(libraryId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMultipadTombstonesCompanion(')
          ..write('multipadKey: $multipadKey, ')
          ..write('libraryId: $libraryId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagCategoriesTable extends TagCategories
    with TableInfo<$TagCategoriesTable, TagCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    color,
    sortOrder,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tag_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $TagCategoriesTable createAlias(String alias) {
    return $TagCategoriesTable(attachedDatabase, alias);
  }
}

class TagCategory extends DataClass implements Insertable<TagCategory> {
  final int id;
  final String name;
  final int color;
  final int sortOrder;
  final String? description;
  const TagCategory({
    required this.id,
    required this.name,
    required this.color,
    required this.sortOrder,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<int>(color);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  TagCategoriesCompanion toCompanion(bool nullToAbsent) {
    return TagCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      color: Value(color),
      sortOrder: Value(sortOrder),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory TagCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagCategory(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<int>(json['color']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<int>(color),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'description': serializer.toJson<String?>(description),
    };
  }

  TagCategory copyWith({
    int? id,
    String? name,
    int? color,
    int? sortOrder,
    Value<String?> description = const Value.absent(),
  }) => TagCategory(
    id: id ?? this.id,
    name: name ?? this.name,
    color: color ?? this.color,
    sortOrder: sortOrder ?? this.sortOrder,
    description: description.present ? description.value : this.description,
  );
  TagCategory copyWithCompanion(TagCategoriesCompanion data) {
    return TagCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagCategory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, color, sortOrder, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagCategory &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color &&
          other.sortOrder == this.sortOrder &&
          other.description == this.description);
}

class TagCategoriesCompanion extends UpdateCompanion<TagCategory> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> color;
  final Value<int> sortOrder;
  final Value<String?> description;
  const TagCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.description = const Value.absent(),
  });
  TagCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int color,
    this.sortOrder = const Value.absent(),
    this.description = const Value.absent(),
  }) : name = Value(name),
       color = Value(color);
  static Insertable<TagCategory> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? color,
    Expression<int>? sortOrder,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (description != null) 'description': description,
    });
  }

  TagCategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? color,
    Value<int>? sortOrder,
    Value<String?>? description,
  }) {
    return TagCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

class $TagItemsTable extends TagItems with TableInfo<$TagItemsTable, TagItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tag_categories (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    name,
    normalizedName,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {categoryId, normalizedName},
  ];
  @override
  TagItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $TagItemsTable createAlias(String alias) {
    return $TagItemsTable(attachedDatabase, alias);
  }
}

class TagItem extends DataClass implements Insertable<TagItem> {
  final int id;
  final int categoryId;
  final String name;
  final String normalizedName;
  final String? description;
  const TagItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.normalizedName,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<int>(categoryId);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  TagItemsCompanion toCompanion(bool nullToAbsent) {
    return TagItemsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      name: Value(name),
      normalizedName: Value(normalizedName),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory TagItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagItem(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int>(categoryId),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'description': serializer.toJson<String?>(description),
    };
  }

  TagItem copyWith({
    int? id,
    int? categoryId,
    String? name,
    String? normalizedName,
    Value<String?> description = const Value.absent(),
  }) => TagItem(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    description: description.present ? description.value : this.description,
  );
  TagItem copyWithCompanion(TagItemsCompanion data) {
    return TagItem(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagItem(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, categoryId, name, normalizedName, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagItem &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.description == this.description);
}

class TagItemsCompanion extends UpdateCompanion<TagItem> {
  final Value<int> id;
  final Value<int> categoryId;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<String?> description;
  const TagItemsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.description = const Value.absent(),
  });
  TagItemsCompanion.insert({
    this.id = const Value.absent(),
    required int categoryId,
    required String name,
    required String normalizedName,
    this.description = const Value.absent(),
  }) : categoryId = Value(categoryId),
       name = Value(name),
       normalizedName = Value(normalizedName);
  static Insertable<TagItem> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (description != null) 'description': description,
    });
  }

  TagItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? categoryId,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<String?>? description,
  }) {
    return TagItemsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagItemsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

class $SoundTagsTable extends SoundTags
    with TableInfo<$SoundTagsTable, SoundTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoundTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _soundIdMeta = const VerificationMeta(
    'soundId',
  );
  @override
  late final GeneratedColumn<int> soundId = GeneratedColumn<int>(
    'sound_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sounds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [soundId, tagId, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sound_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<SoundTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sound_id')) {
      context.handle(
        _soundIdMeta,
        soundId.isAcceptableOrUnknown(data['sound_id']!, _soundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_soundIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {soundId, tagId};
  @override
  SoundTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SoundTag(
      soundId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sound_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $SoundTagsTable createAlias(String alias) {
    return $SoundTagsTable(attachedDatabase, alias);
  }
}

class SoundTag extends DataClass implements Insertable<SoundTag> {
  final int soundId;
  final int tagId;
  final DateTime addedAt;
  const SoundTag({
    required this.soundId,
    required this.tagId,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sound_id'] = Variable<int>(soundId);
    map['tag_id'] = Variable<int>(tagId);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  SoundTagsCompanion toCompanion(bool nullToAbsent) {
    return SoundTagsCompanion(
      soundId: Value(soundId),
      tagId: Value(tagId),
      addedAt: Value(addedAt),
    );
  }

  factory SoundTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SoundTag(
      soundId: serializer.fromJson<int>(json['soundId']),
      tagId: serializer.fromJson<int>(json['tagId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'soundId': serializer.toJson<int>(soundId),
      'tagId': serializer.toJson<int>(tagId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  SoundTag copyWith({int? soundId, int? tagId, DateTime? addedAt}) => SoundTag(
    soundId: soundId ?? this.soundId,
    tagId: tagId ?? this.tagId,
    addedAt: addedAt ?? this.addedAt,
  );
  SoundTag copyWithCompanion(SoundTagsCompanion data) {
    return SoundTag(
      soundId: data.soundId.present ? data.soundId.value : this.soundId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SoundTag(')
          ..write('soundId: $soundId, ')
          ..write('tagId: $tagId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(soundId, tagId, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SoundTag &&
          other.soundId == this.soundId &&
          other.tagId == this.tagId &&
          other.addedAt == this.addedAt);
}

class SoundTagsCompanion extends UpdateCompanion<SoundTag> {
  final Value<int> soundId;
  final Value<int> tagId;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const SoundTagsCompanion({
    this.soundId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SoundTagsCompanion.insert({
    required int soundId,
    required int tagId,
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : soundId = Value(soundId),
       tagId = Value(tagId);
  static Insertable<SoundTag> custom({
    Expression<int>? soundId,
    Expression<int>? tagId,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (soundId != null) 'sound_id': soundId,
      if (tagId != null) 'tag_id': tagId,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SoundTagsCompanion copyWith({
    Value<int>? soundId,
    Value<int>? tagId,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return SoundTagsCompanion(
      soundId: soundId ?? this.soundId,
      tagId: tagId ?? this.tagId,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (soundId.present) {
      map['sound_id'] = Variable<int>(soundId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoundTagsCompanion(')
          ..write('soundId: $soundId, ')
          ..write('tagId: $tagId, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SoundAutoTagsTable extends SoundAutoTags
    with TableInfo<$SoundAutoTagsTable, SoundAutoTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoundAutoTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _soundIdMeta = const VerificationMeta(
    'soundId',
  );
  @override
  late final GeneratedColumn<int> soundId = GeneratedColumn<int>(
    'sound_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sounds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [soundId, tagId, score, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sound_auto_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<SoundAutoTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sound_id')) {
      context.handle(
        _soundIdMeta,
        soundId.isAcceptableOrUnknown(data['sound_id']!, _soundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_soundIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {soundId, tagId};
  @override
  SoundAutoTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SoundAutoTag(
      soundId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sound_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SoundAutoTagsTable createAlias(String alias) {
    return $SoundAutoTagsTable(attachedDatabase, alias);
  }
}

class SoundAutoTag extends DataClass implements Insertable<SoundAutoTag> {
  final int soundId;
  final int tagId;

  /// Confiance relative du modèle, entre 0 et 1 (`MoodTagRule` : part de
  /// l'ambiance dans la répartition du son). Pas une probabilité calibrée.
  final double score;

  /// Date de la pose — arbitre la fusion de synchro (dernière écriture gagnante).
  final DateTime updatedAt;
  const SoundAutoTag({
    required this.soundId,
    required this.tagId,
    required this.score,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sound_id'] = Variable<int>(soundId);
    map['tag_id'] = Variable<int>(tagId);
    map['score'] = Variable<double>(score);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SoundAutoTagsCompanion toCompanion(bool nullToAbsent) {
    return SoundAutoTagsCompanion(
      soundId: Value(soundId),
      tagId: Value(tagId),
      score: Value(score),
      updatedAt: Value(updatedAt),
    );
  }

  factory SoundAutoTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SoundAutoTag(
      soundId: serializer.fromJson<int>(json['soundId']),
      tagId: serializer.fromJson<int>(json['tagId']),
      score: serializer.fromJson<double>(json['score']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'soundId': serializer.toJson<int>(soundId),
      'tagId': serializer.toJson<int>(tagId),
      'score': serializer.toJson<double>(score),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SoundAutoTag copyWith({
    int? soundId,
    int? tagId,
    double? score,
    DateTime? updatedAt,
  }) => SoundAutoTag(
    soundId: soundId ?? this.soundId,
    tagId: tagId ?? this.tagId,
    score: score ?? this.score,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SoundAutoTag copyWithCompanion(SoundAutoTagsCompanion data) {
    return SoundAutoTag(
      soundId: data.soundId.present ? data.soundId.value : this.soundId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      score: data.score.present ? data.score.value : this.score,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SoundAutoTag(')
          ..write('soundId: $soundId, ')
          ..write('tagId: $tagId, ')
          ..write('score: $score, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(soundId, tagId, score, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SoundAutoTag &&
          other.soundId == this.soundId &&
          other.tagId == this.tagId &&
          other.score == this.score &&
          other.updatedAt == this.updatedAt);
}

class SoundAutoTagsCompanion extends UpdateCompanion<SoundAutoTag> {
  final Value<int> soundId;
  final Value<int> tagId;
  final Value<double> score;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SoundAutoTagsCompanion({
    this.soundId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.score = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SoundAutoTagsCompanion.insert({
    required int soundId,
    required int tagId,
    required double score,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : soundId = Value(soundId),
       tagId = Value(tagId),
       score = Value(score);
  static Insertable<SoundAutoTag> custom({
    Expression<int>? soundId,
    Expression<int>? tagId,
    Expression<double>? score,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (soundId != null) 'sound_id': soundId,
      if (tagId != null) 'tag_id': tagId,
      if (score != null) 'score': score,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SoundAutoTagsCompanion copyWith({
    Value<int>? soundId,
    Value<int>? tagId,
    Value<double>? score,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SoundAutoTagsCompanion(
      soundId: soundId ?? this.soundId,
      tagId: tagId ?? this.tagId,
      score: score ?? this.score,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (soundId.present) {
      map['sound_id'] = Variable<int>(soundId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoundAutoTagsCompanion(')
          ..write('soundId: $soundId, ')
          ..write('tagId: $tagId, ')
          ..write('score: $score, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagAliasesTable extends TagAliases
    with TableInfo<$TagAliasesTable, TagAliase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagAliasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  @override
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
    'alias',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedAliasMeta = const VerificationMeta(
    'normalizedAlias',
  );
  @override
  late final GeneratedColumn<String> normalizedAlias = GeneratedColumn<String>(
    'normalized_alias',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, tagId, alias, normalizedAlias];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tag_aliases';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagAliase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    if (data.containsKey('alias')) {
      context.handle(
        _aliasMeta,
        alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta),
      );
    } else if (isInserting) {
      context.missing(_aliasMeta);
    }
    if (data.containsKey('normalized_alias')) {
      context.handle(
        _normalizedAliasMeta,
        normalizedAlias.isAcceptableOrUnknown(
          data['normalized_alias']!,
          _normalizedAliasMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedAliasMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {normalizedAlias},
  ];
  @override
  TagAliase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagAliase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
      alias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias'],
      )!,
      normalizedAlias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_alias'],
      )!,
    );
  }

  @override
  $TagAliasesTable createAlias(String alias) {
    return $TagAliasesTable(attachedDatabase, alias);
  }
}

class TagAliase extends DataClass implements Insertable<TagAliase> {
  final int id;
  final int tagId;
  final String alias;
  final String normalizedAlias;
  const TagAliase({
    required this.id,
    required this.tagId,
    required this.alias,
    required this.normalizedAlias,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tag_id'] = Variable<int>(tagId);
    map['alias'] = Variable<String>(alias);
    map['normalized_alias'] = Variable<String>(normalizedAlias);
    return map;
  }

  TagAliasesCompanion toCompanion(bool nullToAbsent) {
    return TagAliasesCompanion(
      id: Value(id),
      tagId: Value(tagId),
      alias: Value(alias),
      normalizedAlias: Value(normalizedAlias),
    );
  }

  factory TagAliase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagAliase(
      id: serializer.fromJson<int>(json['id']),
      tagId: serializer.fromJson<int>(json['tagId']),
      alias: serializer.fromJson<String>(json['alias']),
      normalizedAlias: serializer.fromJson<String>(json['normalizedAlias']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tagId': serializer.toJson<int>(tagId),
      'alias': serializer.toJson<String>(alias),
      'normalizedAlias': serializer.toJson<String>(normalizedAlias),
    };
  }

  TagAliase copyWith({
    int? id,
    int? tagId,
    String? alias,
    String? normalizedAlias,
  }) => TagAliase(
    id: id ?? this.id,
    tagId: tagId ?? this.tagId,
    alias: alias ?? this.alias,
    normalizedAlias: normalizedAlias ?? this.normalizedAlias,
  );
  TagAliase copyWithCompanion(TagAliasesCompanion data) {
    return TagAliase(
      id: data.id.present ? data.id.value : this.id,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      alias: data.alias.present ? data.alias.value : this.alias,
      normalizedAlias: data.normalizedAlias.present
          ? data.normalizedAlias.value
          : this.normalizedAlias,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagAliase(')
          ..write('id: $id, ')
          ..write('tagId: $tagId, ')
          ..write('alias: $alias, ')
          ..write('normalizedAlias: $normalizedAlias')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tagId, alias, normalizedAlias);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagAliase &&
          other.id == this.id &&
          other.tagId == this.tagId &&
          other.alias == this.alias &&
          other.normalizedAlias == this.normalizedAlias);
}

class TagAliasesCompanion extends UpdateCompanion<TagAliase> {
  final Value<int> id;
  final Value<int> tagId;
  final Value<String> alias;
  final Value<String> normalizedAlias;
  const TagAliasesCompanion({
    this.id = const Value.absent(),
    this.tagId = const Value.absent(),
    this.alias = const Value.absent(),
    this.normalizedAlias = const Value.absent(),
  });
  TagAliasesCompanion.insert({
    this.id = const Value.absent(),
    required int tagId,
    required String alias,
    required String normalizedAlias,
  }) : tagId = Value(tagId),
       alias = Value(alias),
       normalizedAlias = Value(normalizedAlias);
  static Insertable<TagAliase> custom({
    Expression<int>? id,
    Expression<int>? tagId,
    Expression<String>? alias,
    Expression<String>? normalizedAlias,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tagId != null) 'tag_id': tagId,
      if (alias != null) 'alias': alias,
      if (normalizedAlias != null) 'normalized_alias': normalizedAlias,
    });
  }

  TagAliasesCompanion copyWith({
    Value<int>? id,
    Value<int>? tagId,
    Value<String>? alias,
    Value<String>? normalizedAlias,
  }) {
    return TagAliasesCompanion(
      id: id ?? this.id,
      tagId: tagId ?? this.tagId,
      alias: alias ?? this.alias,
      normalizedAlias: normalizedAlias ?? this.normalizedAlias,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (normalizedAlias.present) {
      map['normalized_alias'] = Variable<String>(normalizedAlias.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagAliasesCompanion(')
          ..write('id: $id, ')
          ..write('tagId: $tagId, ')
          ..write('alias: $alias, ')
          ..write('normalizedAlias: $normalizedAlias')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LibrariesTable libraries = $LibrariesTable(this);
  late final $LibraryFoldersTable libraryFolders = $LibraryFoldersTable(this);
  late final $FolderMembershipsTable folderMemberships =
      $FolderMembershipsTable(this);
  late final $SoundsTable sounds = $SoundsTable(this);
  late final $SoundBoardsTable soundBoards = $SoundBoardsTable(this);
  late final $WatchedPathsTable watchedPaths = $WatchedPathsTable(this);
  late final $PadsTable pads = $PadsTable(this);
  late final $PadSoundsTable padSounds = $PadSoundsTable(this);
  late final $SavedMultipadsTable savedMultipads = $SavedMultipadsTable(this);
  late final $SavedMultipadSoundsTable savedMultipadSounds =
      $SavedMultipadSoundsTable(this);
  late final $SavedMultipadTombstonesTable savedMultipadTombstones =
      $SavedMultipadTombstonesTable(this);
  late final $TagCategoriesTable tagCategories = $TagCategoriesTable(this);
  late final $TagItemsTable tagItems = $TagItemsTable(this);
  late final $SoundTagsTable soundTags = $SoundTagsTable(this);
  late final $SoundAutoTagsTable soundAutoTags = $SoundAutoTagsTable(this);
  late final $TagAliasesTable tagAliases = $TagAliasesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    libraries,
    libraryFolders,
    folderMemberships,
    sounds,
    soundBoards,
    watchedPaths,
    pads,
    padSounds,
    savedMultipads,
    savedMultipadSounds,
    savedMultipadTombstones,
    tagCategories,
    tagItems,
    soundTags,
    soundAutoTags,
    tagAliases,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libraries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('library_folders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libraries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('folder_memberships', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'library_folders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('folder_memberships', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libraries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sounds', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'library_folders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sounds', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libraries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sound_boards', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sound_boards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pads', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pads',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pad_sounds', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sounds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pad_sounds', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libraries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('saved_multipads', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'saved_multipads',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('saved_multipad_sounds', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sounds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('saved_multipad_sounds', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'libraries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('saved_multipad_tombstones', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tag_categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sounds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sound_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sound_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sounds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sound_auto_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sound_auto_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tag_aliases', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$LibrariesTableCreateCompanionBuilder =
    LibrariesCompanion Function({
      Value<int> id,
      required String name,
      required String localRootPath,
      Value<String?> driveFolderId,
      Value<String?> drivePath,
      Value<String?> ownerEmail,
      Value<String?> sharedDriveId,
      Value<int> lastSyncedRevision,
      Value<DateTime?> lastSyncedAt,
      Value<DateTime> createdAt,
      Value<bool> autoDownload,
      Value<String?> driveChangeToken,
      Value<DateTime?> lastFullScanAt,
    });
typedef $$LibrariesTableUpdateCompanionBuilder =
    LibrariesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> localRootPath,
      Value<String?> driveFolderId,
      Value<String?> drivePath,
      Value<String?> ownerEmail,
      Value<String?> sharedDriveId,
      Value<int> lastSyncedRevision,
      Value<DateTime?> lastSyncedAt,
      Value<DateTime> createdAt,
      Value<bool> autoDownload,
      Value<String?> driveChangeToken,
      Value<DateTime?> lastFullScanAt,
    });

final class $$LibrariesTableReferences
    extends BaseReferences<_$AppDatabase, $LibrariesTable, Library> {
  $$LibrariesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LibraryFoldersTable, List<LibraryFolder>>
  _libraryFoldersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.libraryFolders,
    aliasName: $_aliasNameGenerator(
      db.libraries.id,
      db.libraryFolders.libraryId,
    ),
  );

  $$LibraryFoldersTableProcessedTableManager get libraryFoldersRefs {
    final manager = $$LibraryFoldersTableTableManager(
      $_db,
      $_db.libraryFolders,
    ).filter((f) => f.libraryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_libraryFoldersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FolderMembershipsTable, List<FolderMembership>>
  _folderMembershipsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.folderMemberships,
        aliasName: $_aliasNameGenerator(
          db.libraries.id,
          db.folderMemberships.libraryId,
        ),
      );

  $$FolderMembershipsTableProcessedTableManager get folderMembershipsRefs {
    final manager = $$FolderMembershipsTableTableManager(
      $_db,
      $_db.folderMemberships,
    ).filter((f) => f.libraryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _folderMembershipsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SoundsTable, List<Sound>> _soundsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sounds,
    aliasName: $_aliasNameGenerator(db.libraries.id, db.sounds.libraryId),
  );

  $$SoundsTableProcessedTableManager get soundsRefs {
    final manager = $$SoundsTableTableManager(
      $_db,
      $_db.sounds,
    ).filter((f) => f.libraryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_soundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SoundBoardsTable, List<SoundBoard>>
  _soundBoardsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.soundBoards,
    aliasName: $_aliasNameGenerator(db.libraries.id, db.soundBoards.libraryId),
  );

  $$SoundBoardsTableProcessedTableManager get soundBoardsRefs {
    final manager = $$SoundBoardsTableTableManager(
      $_db,
      $_db.soundBoards,
    ).filter((f) => f.libraryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_soundBoardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavedMultipadsTable, List<SavedMultipad>>
  _savedMultipadsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savedMultipads,
    aliasName: $_aliasNameGenerator(
      db.libraries.id,
      db.savedMultipads.libraryId,
    ),
  );

  $$SavedMultipadsTableProcessedTableManager get savedMultipadsRefs {
    final manager = $$SavedMultipadsTableTableManager(
      $_db,
      $_db.savedMultipads,
    ).filter((f) => f.libraryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedMultipadsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $SavedMultipadTombstonesTable,
    List<SavedMultipadTombstone>
  >
  _savedMultipadTombstonesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.savedMultipadTombstones,
        aliasName: $_aliasNameGenerator(
          db.libraries.id,
          db.savedMultipadTombstones.libraryId,
        ),
      );

  $$SavedMultipadTombstonesTableProcessedTableManager
  get savedMultipadTombstonesRefs {
    final manager = $$SavedMultipadTombstonesTableTableManager(
      $_db,
      $_db.savedMultipadTombstones,
    ).filter((f) => f.libraryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _savedMultipadTombstonesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LibrariesTableFilterComposer
    extends Composer<_$AppDatabase, $LibrariesTable> {
  $$LibrariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localRootPath => $composableBuilder(
    column: $table.localRootPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get driveFolderId => $composableBuilder(
    column: $table.driveFolderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get drivePath => $composableBuilder(
    column: $table.drivePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerEmail => $composableBuilder(
    column: $table.ownerEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sharedDriveId => $composableBuilder(
    column: $table.sharedDriveId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSyncedRevision => $composableBuilder(
    column: $table.lastSyncedRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoDownload => $composableBuilder(
    column: $table.autoDownload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get driveChangeToken => $composableBuilder(
    column: $table.driveChangeToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastFullScanAt => $composableBuilder(
    column: $table.lastFullScanAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> libraryFoldersRefs(
    Expression<bool> Function($$LibraryFoldersTableFilterComposer f) f,
  ) {
    final $$LibraryFoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableFilterComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> folderMembershipsRefs(
    Expression<bool> Function($$FolderMembershipsTableFilterComposer f) f,
  ) {
    final $$FolderMembershipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.folderMemberships,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderMembershipsTableFilterComposer(
            $db: $db,
            $table: $db.folderMemberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> soundsRefs(
    Expression<bool> Function($$SoundsTableFilterComposer f) f,
  ) {
    final $$SoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableFilterComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> soundBoardsRefs(
    Expression<bool> Function($$SoundBoardsTableFilterComposer f) f,
  ) {
    final $$SoundBoardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundBoards,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundBoardsTableFilterComposer(
            $db: $db,
            $table: $db.soundBoards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savedMultipadsRefs(
    Expression<bool> Function($$SavedMultipadsTableFilterComposer f) f,
  ) {
    final $$SavedMultipadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMultipads,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMultipadsTableFilterComposer(
            $db: $db,
            $table: $db.savedMultipads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savedMultipadTombstonesRefs(
    Expression<bool> Function($$SavedMultipadTombstonesTableFilterComposer f) f,
  ) {
    final $$SavedMultipadTombstonesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.savedMultipadTombstones,
          getReferencedColumn: (t) => t.libraryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SavedMultipadTombstonesTableFilterComposer(
                $db: $db,
                $table: $db.savedMultipadTombstones,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$LibrariesTableOrderingComposer
    extends Composer<_$AppDatabase, $LibrariesTable> {
  $$LibrariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localRootPath => $composableBuilder(
    column: $table.localRootPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get driveFolderId => $composableBuilder(
    column: $table.driveFolderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get drivePath => $composableBuilder(
    column: $table.drivePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerEmail => $composableBuilder(
    column: $table.ownerEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sharedDriveId => $composableBuilder(
    column: $table.sharedDriveId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSyncedRevision => $composableBuilder(
    column: $table.lastSyncedRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoDownload => $composableBuilder(
    column: $table.autoDownload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get driveChangeToken => $composableBuilder(
    column: $table.driveChangeToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastFullScanAt => $composableBuilder(
    column: $table.lastFullScanAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibrariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibrariesTable> {
  $$LibrariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get localRootPath => $composableBuilder(
    column: $table.localRootPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get driveFolderId => $composableBuilder(
    column: $table.driveFolderId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get drivePath =>
      $composableBuilder(column: $table.drivePath, builder: (column) => column);

  GeneratedColumn<String> get ownerEmail => $composableBuilder(
    column: $table.ownerEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sharedDriveId => $composableBuilder(
    column: $table.sharedDriveId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSyncedRevision => $composableBuilder(
    column: $table.lastSyncedRevision,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get autoDownload => $composableBuilder(
    column: $table.autoDownload,
    builder: (column) => column,
  );

  GeneratedColumn<String> get driveChangeToken => $composableBuilder(
    column: $table.driveChangeToken,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastFullScanAt => $composableBuilder(
    column: $table.lastFullScanAt,
    builder: (column) => column,
  );

  Expression<T> libraryFoldersRefs<T extends Object>(
    Expression<T> Function($$LibraryFoldersTableAnnotationComposer a) f,
  ) {
    final $$LibraryFoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> folderMembershipsRefs<T extends Object>(
    Expression<T> Function($$FolderMembershipsTableAnnotationComposer a) f,
  ) {
    final $$FolderMembershipsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.folderMemberships,
          getReferencedColumn: (t) => t.libraryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FolderMembershipsTableAnnotationComposer(
                $db: $db,
                $table: $db.folderMemberships,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> soundsRefs<T extends Object>(
    Expression<T> Function($$SoundsTableAnnotationComposer a) f,
  ) {
    final $$SoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> soundBoardsRefs<T extends Object>(
    Expression<T> Function($$SoundBoardsTableAnnotationComposer a) f,
  ) {
    final $$SoundBoardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundBoards,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundBoardsTableAnnotationComposer(
            $db: $db,
            $table: $db.soundBoards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savedMultipadsRefs<T extends Object>(
    Expression<T> Function($$SavedMultipadsTableAnnotationComposer a) f,
  ) {
    final $$SavedMultipadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMultipads,
      getReferencedColumn: (t) => t.libraryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMultipadsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMultipads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savedMultipadTombstonesRefs<T extends Object>(
    Expression<T> Function($$SavedMultipadTombstonesTableAnnotationComposer a)
    f,
  ) {
    final $$SavedMultipadTombstonesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.savedMultipadTombstones,
          getReferencedColumn: (t) => t.libraryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SavedMultipadTombstonesTableAnnotationComposer(
                $db: $db,
                $table: $db.savedMultipadTombstones,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$LibrariesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibrariesTable,
          Library,
          $$LibrariesTableFilterComposer,
          $$LibrariesTableOrderingComposer,
          $$LibrariesTableAnnotationComposer,
          $$LibrariesTableCreateCompanionBuilder,
          $$LibrariesTableUpdateCompanionBuilder,
          (Library, $$LibrariesTableReferences),
          Library,
          PrefetchHooks Function({
            bool libraryFoldersRefs,
            bool folderMembershipsRefs,
            bool soundsRefs,
            bool soundBoardsRefs,
            bool savedMultipadsRefs,
            bool savedMultipadTombstonesRefs,
          })
        > {
  $$LibrariesTableTableManager(_$AppDatabase db, $LibrariesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibrariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibrariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibrariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> localRootPath = const Value.absent(),
                Value<String?> driveFolderId = const Value.absent(),
                Value<String?> drivePath = const Value.absent(),
                Value<String?> ownerEmail = const Value.absent(),
                Value<String?> sharedDriveId = const Value.absent(),
                Value<int> lastSyncedRevision = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> autoDownload = const Value.absent(),
                Value<String?> driveChangeToken = const Value.absent(),
                Value<DateTime?> lastFullScanAt = const Value.absent(),
              }) => LibrariesCompanion(
                id: id,
                name: name,
                localRootPath: localRootPath,
                driveFolderId: driveFolderId,
                drivePath: drivePath,
                ownerEmail: ownerEmail,
                sharedDriveId: sharedDriveId,
                lastSyncedRevision: lastSyncedRevision,
                lastSyncedAt: lastSyncedAt,
                createdAt: createdAt,
                autoDownload: autoDownload,
                driveChangeToken: driveChangeToken,
                lastFullScanAt: lastFullScanAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String localRootPath,
                Value<String?> driveFolderId = const Value.absent(),
                Value<String?> drivePath = const Value.absent(),
                Value<String?> ownerEmail = const Value.absent(),
                Value<String?> sharedDriveId = const Value.absent(),
                Value<int> lastSyncedRevision = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> autoDownload = const Value.absent(),
                Value<String?> driveChangeToken = const Value.absent(),
                Value<DateTime?> lastFullScanAt = const Value.absent(),
              }) => LibrariesCompanion.insert(
                id: id,
                name: name,
                localRootPath: localRootPath,
                driveFolderId: driveFolderId,
                drivePath: drivePath,
                ownerEmail: ownerEmail,
                sharedDriveId: sharedDriveId,
                lastSyncedRevision: lastSyncedRevision,
                lastSyncedAt: lastSyncedAt,
                createdAt: createdAt,
                autoDownload: autoDownload,
                driveChangeToken: driveChangeToken,
                lastFullScanAt: lastFullScanAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LibrariesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                libraryFoldersRefs = false,
                folderMembershipsRefs = false,
                soundsRefs = false,
                soundBoardsRefs = false,
                savedMultipadsRefs = false,
                savedMultipadTombstonesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (libraryFoldersRefs) db.libraryFolders,
                    if (folderMembershipsRefs) db.folderMemberships,
                    if (soundsRefs) db.sounds,
                    if (soundBoardsRefs) db.soundBoards,
                    if (savedMultipadsRefs) db.savedMultipads,
                    if (savedMultipadTombstonesRefs) db.savedMultipadTombstones,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (libraryFoldersRefs)
                        await $_getPrefetchedData<
                          Library,
                          $LibrariesTable,
                          LibraryFolder
                        >(
                          currentTable: table,
                          referencedTable: $$LibrariesTableReferences
                              ._libraryFoldersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrariesTableReferences(
                                db,
                                table,
                                p0,
                              ).libraryFoldersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.libraryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (folderMembershipsRefs)
                        await $_getPrefetchedData<
                          Library,
                          $LibrariesTable,
                          FolderMembership
                        >(
                          currentTable: table,
                          referencedTable: $$LibrariesTableReferences
                              ._folderMembershipsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrariesTableReferences(
                                db,
                                table,
                                p0,
                              ).folderMembershipsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.libraryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (soundsRefs)
                        await $_getPrefetchedData<
                          Library,
                          $LibrariesTable,
                          Sound
                        >(
                          currentTable: table,
                          referencedTable: $$LibrariesTableReferences
                              ._soundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrariesTableReferences(
                                db,
                                table,
                                p0,
                              ).soundsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.libraryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (soundBoardsRefs)
                        await $_getPrefetchedData<
                          Library,
                          $LibrariesTable,
                          SoundBoard
                        >(
                          currentTable: table,
                          referencedTable: $$LibrariesTableReferences
                              ._soundBoardsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrariesTableReferences(
                                db,
                                table,
                                p0,
                              ).soundBoardsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.libraryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (savedMultipadsRefs)
                        await $_getPrefetchedData<
                          Library,
                          $LibrariesTable,
                          SavedMultipad
                        >(
                          currentTable: table,
                          referencedTable: $$LibrariesTableReferences
                              ._savedMultipadsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrariesTableReferences(
                                db,
                                table,
                                p0,
                              ).savedMultipadsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.libraryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (savedMultipadTombstonesRefs)
                        await $_getPrefetchedData<
                          Library,
                          $LibrariesTable,
                          SavedMultipadTombstone
                        >(
                          currentTable: table,
                          referencedTable: $$LibrariesTableReferences
                              ._savedMultipadTombstonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrariesTableReferences(
                                db,
                                table,
                                p0,
                              ).savedMultipadTombstonesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.libraryId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LibrariesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibrariesTable,
      Library,
      $$LibrariesTableFilterComposer,
      $$LibrariesTableOrderingComposer,
      $$LibrariesTableAnnotationComposer,
      $$LibrariesTableCreateCompanionBuilder,
      $$LibrariesTableUpdateCompanionBuilder,
      (Library, $$LibrariesTableReferences),
      Library,
      PrefetchHooks Function({
        bool libraryFoldersRefs,
        bool folderMembershipsRefs,
        bool soundsRefs,
        bool soundBoardsRefs,
        bool savedMultipadsRefs,
        bool savedMultipadTombstonesRefs,
      })
    >;
typedef $$LibraryFoldersTableCreateCompanionBuilder =
    LibraryFoldersCompanion Function({
      Value<int> id,
      required int libraryId,
      required String driveFolderId,
      Value<String> relativePath,
      Value<int> lastSyncedRevision,
      Value<DateTime?> lastSyncedAt,
      Value<String?> manifestProbeToken,
      Value<DateTime> createdAt,
    });
typedef $$LibraryFoldersTableUpdateCompanionBuilder =
    LibraryFoldersCompanion Function({
      Value<int> id,
      Value<int> libraryId,
      Value<String> driveFolderId,
      Value<String> relativePath,
      Value<int> lastSyncedRevision,
      Value<DateTime?> lastSyncedAt,
      Value<String?> manifestProbeToken,
      Value<DateTime> createdAt,
    });

final class $$LibraryFoldersTableReferences
    extends BaseReferences<_$AppDatabase, $LibraryFoldersTable, LibraryFolder> {
  $$LibraryFoldersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibrariesTable _libraryIdTable(_$AppDatabase db) =>
      db.libraries.createAlias(
        $_aliasNameGenerator(db.libraryFolders.libraryId, db.libraries.id),
      );

  $$LibrariesTableProcessedTableManager get libraryId {
    final $_column = $_itemColumn<int>('library_id')!;

    final manager = $$LibrariesTableTableManager(
      $_db,
      $_db.libraries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libraryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$FolderMembershipsTable, List<FolderMembership>>
  _folderMembershipsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.folderMemberships,
        aliasName: $_aliasNameGenerator(
          db.libraryFolders.id,
          db.folderMemberships.folderId,
        ),
      );

  $$FolderMembershipsTableProcessedTableManager get folderMembershipsRefs {
    final manager = $$FolderMembershipsTableTableManager(
      $_db,
      $_db.folderMemberships,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _folderMembershipsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SoundsTable, List<Sound>> _soundsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sounds,
    aliasName: $_aliasNameGenerator(db.libraryFolders.id, db.sounds.folderId),
  );

  $$SoundsTableProcessedTableManager get soundsRefs {
    final manager = $$SoundsTableTableManager(
      $_db,
      $_db.sounds,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_soundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LibraryFoldersTableFilterComposer
    extends Composer<_$AppDatabase, $LibraryFoldersTable> {
  $$LibraryFoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get driveFolderId => $composableBuilder(
    column: $table.driveFolderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSyncedRevision => $composableBuilder(
    column: $table.lastSyncedRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manifestProbeToken => $composableBuilder(
    column: $table.manifestProbeToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LibrariesTableFilterComposer get libraryId {
    final $$LibrariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableFilterComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> folderMembershipsRefs(
    Expression<bool> Function($$FolderMembershipsTableFilterComposer f) f,
  ) {
    final $$FolderMembershipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.folderMemberships,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderMembershipsTableFilterComposer(
            $db: $db,
            $table: $db.folderMemberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> soundsRefs(
    Expression<bool> Function($$SoundsTableFilterComposer f) f,
  ) {
    final $$SoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableFilterComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibraryFoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $LibraryFoldersTable> {
  $$LibraryFoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get driveFolderId => $composableBuilder(
    column: $table.driveFolderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSyncedRevision => $composableBuilder(
    column: $table.lastSyncedRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manifestProbeToken => $composableBuilder(
    column: $table.manifestProbeToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibrariesTableOrderingComposer get libraryId {
    final $$LibrariesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableOrderingComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibraryFoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibraryFoldersTable> {
  $$LibraryFoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get driveFolderId => $composableBuilder(
    column: $table.driveFolderId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSyncedRevision => $composableBuilder(
    column: $table.lastSyncedRevision,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manifestProbeToken => $composableBuilder(
    column: $table.manifestProbeToken,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$LibrariesTableAnnotationComposer get libraryId {
    final $$LibrariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> folderMembershipsRefs<T extends Object>(
    Expression<T> Function($$FolderMembershipsTableAnnotationComposer a) f,
  ) {
    final $$FolderMembershipsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.folderMemberships,
          getReferencedColumn: (t) => t.folderId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FolderMembershipsTableAnnotationComposer(
                $db: $db,
                $table: $db.folderMemberships,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> soundsRefs<T extends Object>(
    Expression<T> Function($$SoundsTableAnnotationComposer a) f,
  ) {
    final $$SoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibraryFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibraryFoldersTable,
          LibraryFolder,
          $$LibraryFoldersTableFilterComposer,
          $$LibraryFoldersTableOrderingComposer,
          $$LibraryFoldersTableAnnotationComposer,
          $$LibraryFoldersTableCreateCompanionBuilder,
          $$LibraryFoldersTableUpdateCompanionBuilder,
          (LibraryFolder, $$LibraryFoldersTableReferences),
          LibraryFolder,
          PrefetchHooks Function({
            bool libraryId,
            bool folderMembershipsRefs,
            bool soundsRefs,
          })
        > {
  $$LibraryFoldersTableTableManager(
    _$AppDatabase db,
    $LibraryFoldersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> libraryId = const Value.absent(),
                Value<String> driveFolderId = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<int> lastSyncedRevision = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<String?> manifestProbeToken = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LibraryFoldersCompanion(
                id: id,
                libraryId: libraryId,
                driveFolderId: driveFolderId,
                relativePath: relativePath,
                lastSyncedRevision: lastSyncedRevision,
                lastSyncedAt: lastSyncedAt,
                manifestProbeToken: manifestProbeToken,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int libraryId,
                required String driveFolderId,
                Value<String> relativePath = const Value.absent(),
                Value<int> lastSyncedRevision = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<String?> manifestProbeToken = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LibraryFoldersCompanion.insert(
                id: id,
                libraryId: libraryId,
                driveFolderId: driveFolderId,
                relativePath: relativePath,
                lastSyncedRevision: lastSyncedRevision,
                lastSyncedAt: lastSyncedAt,
                manifestProbeToken: manifestProbeToken,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LibraryFoldersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                libraryId = false,
                folderMembershipsRefs = false,
                soundsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (folderMembershipsRefs) db.folderMemberships,
                    if (soundsRefs) db.sounds,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libraryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.libraryId,
                                    referencedTable:
                                        $$LibraryFoldersTableReferences
                                            ._libraryIdTable(db),
                                    referencedColumn:
                                        $$LibraryFoldersTableReferences
                                            ._libraryIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (folderMembershipsRefs)
                        await $_getPrefetchedData<
                          LibraryFolder,
                          $LibraryFoldersTable,
                          FolderMembership
                        >(
                          currentTable: table,
                          referencedTable: $$LibraryFoldersTableReferences
                              ._folderMembershipsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibraryFoldersTableReferences(
                                db,
                                table,
                                p0,
                              ).folderMembershipsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.folderId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (soundsRefs)
                        await $_getPrefetchedData<
                          LibraryFolder,
                          $LibraryFoldersTable,
                          Sound
                        >(
                          currentTable: table,
                          referencedTable: $$LibraryFoldersTableReferences
                              ._soundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibraryFoldersTableReferences(
                                db,
                                table,
                                p0,
                              ).soundsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.folderId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LibraryFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibraryFoldersTable,
      LibraryFolder,
      $$LibraryFoldersTableFilterComposer,
      $$LibraryFoldersTableOrderingComposer,
      $$LibraryFoldersTableAnnotationComposer,
      $$LibraryFoldersTableCreateCompanionBuilder,
      $$LibraryFoldersTableUpdateCompanionBuilder,
      (LibraryFolder, $$LibraryFoldersTableReferences),
      LibraryFolder,
      PrefetchHooks Function({
        bool libraryId,
        bool folderMembershipsRefs,
        bool soundsRefs,
      })
    >;
typedef $$FolderMembershipsTableCreateCompanionBuilder =
    FolderMembershipsCompanion Function({
      required int libraryId,
      required int folderId,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });
typedef $$FolderMembershipsTableUpdateCompanionBuilder =
    FolderMembershipsCompanion Function({
      Value<int> libraryId,
      Value<int> folderId,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

final class $$FolderMembershipsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FolderMembershipsTable,
          FolderMembership
        > {
  $$FolderMembershipsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibrariesTable _libraryIdTable(_$AppDatabase db) =>
      db.libraries.createAlias(
        $_aliasNameGenerator(db.folderMemberships.libraryId, db.libraries.id),
      );

  $$LibrariesTableProcessedTableManager get libraryId {
    final $_column = $_itemColumn<int>('library_id')!;

    final manager = $$LibrariesTableTableManager(
      $_db,
      $_db.libraries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libraryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LibraryFoldersTable _folderIdTable(_$AppDatabase db) =>
      db.libraryFolders.createAlias(
        $_aliasNameGenerator(
          db.folderMemberships.folderId,
          db.libraryFolders.id,
        ),
      );

  $$LibraryFoldersTableProcessedTableManager get folderId {
    final $_column = $_itemColumn<int>('folder_id')!;

    final manager = $$LibraryFoldersTableTableManager(
      $_db,
      $_db.libraryFolders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FolderMembershipsTableFilterComposer
    extends Composer<_$AppDatabase, $FolderMembershipsTable> {
  $$FolderMembershipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LibrariesTableFilterComposer get libraryId {
    final $$LibrariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableFilterComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryFoldersTableFilterComposer get folderId {
    final $$LibraryFoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableFilterComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FolderMembershipsTableOrderingComposer
    extends Composer<_$AppDatabase, $FolderMembershipsTable> {
  $$FolderMembershipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibrariesTableOrderingComposer get libraryId {
    final $$LibrariesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableOrderingComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryFoldersTableOrderingComposer get folderId {
    final $$LibraryFoldersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableOrderingComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FolderMembershipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FolderMembershipsTable> {
  $$FolderMembershipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$LibrariesTableAnnotationComposer get libraryId {
    final $$LibrariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryFoldersTableAnnotationComposer get folderId {
    final $$LibraryFoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FolderMembershipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FolderMembershipsTable,
          FolderMembership,
          $$FolderMembershipsTableFilterComposer,
          $$FolderMembershipsTableOrderingComposer,
          $$FolderMembershipsTableAnnotationComposer,
          $$FolderMembershipsTableCreateCompanionBuilder,
          $$FolderMembershipsTableUpdateCompanionBuilder,
          (FolderMembership, $$FolderMembershipsTableReferences),
          FolderMembership,
          PrefetchHooks Function({bool libraryId, bool folderId})
        > {
  $$FolderMembershipsTableTableManager(
    _$AppDatabase db,
    $FolderMembershipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FolderMembershipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FolderMembershipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FolderMembershipsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> libraryId = const Value.absent(),
                Value<int> folderId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FolderMembershipsCompanion(
                libraryId: libraryId,
                folderId: folderId,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int libraryId,
                required int folderId,
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FolderMembershipsCompanion.insert(
                libraryId: libraryId,
                folderId: folderId,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FolderMembershipsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({libraryId = false, folderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (libraryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.libraryId,
                                referencedTable:
                                    $$FolderMembershipsTableReferences
                                        ._libraryIdTable(db),
                                referencedColumn:
                                    $$FolderMembershipsTableReferences
                                        ._libraryIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (folderId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.folderId,
                                referencedTable:
                                    $$FolderMembershipsTableReferences
                                        ._folderIdTable(db),
                                referencedColumn:
                                    $$FolderMembershipsTableReferences
                                        ._folderIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FolderMembershipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FolderMembershipsTable,
      FolderMembership,
      $$FolderMembershipsTableFilterComposer,
      $$FolderMembershipsTableOrderingComposer,
      $$FolderMembershipsTableAnnotationComposer,
      $$FolderMembershipsTableCreateCompanionBuilder,
      $$FolderMembershipsTableUpdateCompanionBuilder,
      (FolderMembership, $$FolderMembershipsTableReferences),
      FolderMembership,
      PrefetchHooks Function({bool libraryId, bool folderId})
    >;
typedef $$SoundsTableCreateCompanionBuilder =
    SoundsCompanion Function({
      Value<int> id,
      required String title,
      required String displayName,
      required String filePath,
      Value<SoundType?> type,
      Value<int?> color,
      Value<double> gain,
      Value<DateTime> createdAt,
      Value<int?> libraryId,
      Value<String?> relativePath,
      Value<String?> contentHash,
      Value<String?> driveFileId,
      Value<String?> driveMd5,
      Value<int?> folderId,
      Value<bool> isFavorite,
      Value<DateTime?> lastPlayedAt,
      Value<Uint8List?> waveform,
      Value<int?> waveformProbeGeneration,
      Value<int> startOffsetMs,
      Value<bool> isProcessed,
      Value<DateTime?> autoTaggedAt,
      Value<Uint8List?> autoEmbedding,
      Value<int?> gainMeasureGeneration,
    });
typedef $$SoundsTableUpdateCompanionBuilder =
    SoundsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> displayName,
      Value<String> filePath,
      Value<SoundType?> type,
      Value<int?> color,
      Value<double> gain,
      Value<DateTime> createdAt,
      Value<int?> libraryId,
      Value<String?> relativePath,
      Value<String?> contentHash,
      Value<String?> driveFileId,
      Value<String?> driveMd5,
      Value<int?> folderId,
      Value<bool> isFavorite,
      Value<DateTime?> lastPlayedAt,
      Value<Uint8List?> waveform,
      Value<int?> waveformProbeGeneration,
      Value<int> startOffsetMs,
      Value<bool> isProcessed,
      Value<DateTime?> autoTaggedAt,
      Value<Uint8List?> autoEmbedding,
      Value<int?> gainMeasureGeneration,
    });

final class $$SoundsTableReferences
    extends BaseReferences<_$AppDatabase, $SoundsTable, Sound> {
  $$SoundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibrariesTable _libraryIdTable(_$AppDatabase db) => db.libraries
      .createAlias($_aliasNameGenerator(db.sounds.libraryId, db.libraries.id));

  $$LibrariesTableProcessedTableManager? get libraryId {
    final $_column = $_itemColumn<int>('library_id');
    if ($_column == null) return null;
    final manager = $$LibrariesTableTableManager(
      $_db,
      $_db.libraries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libraryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LibraryFoldersTable _folderIdTable(_$AppDatabase db) =>
      db.libraryFolders.createAlias(
        $_aliasNameGenerator(db.sounds.folderId, db.libraryFolders.id),
      );

  $$LibraryFoldersTableProcessedTableManager? get folderId {
    final $_column = $_itemColumn<int>('folder_id');
    if ($_column == null) return null;
    final manager = $$LibraryFoldersTableTableManager(
      $_db,
      $_db.libraryFolders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PadSoundsTable, List<PadSound>>
  _padSoundsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.padSounds,
    aliasName: $_aliasNameGenerator(db.sounds.id, db.padSounds.soundId),
  );

  $$PadSoundsTableProcessedTableManager get padSoundsRefs {
    final manager = $$PadSoundsTableTableManager(
      $_db,
      $_db.padSounds,
    ).filter((f) => f.soundId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_padSoundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $SavedMultipadSoundsTable,
    List<SavedMultipadSound>
  >
  _savedMultipadSoundsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.savedMultipadSounds,
        aliasName: $_aliasNameGenerator(
          db.sounds.id,
          db.savedMultipadSounds.soundId,
        ),
      );

  $$SavedMultipadSoundsTableProcessedTableManager get savedMultipadSoundsRefs {
    final manager = $$SavedMultipadSoundsTableTableManager(
      $_db,
      $_db.savedMultipadSounds,
    ).filter((f) => f.soundId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _savedMultipadSoundsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SoundTagsTable, List<SoundTag>>
  _soundTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.soundTags,
    aliasName: $_aliasNameGenerator(db.sounds.id, db.soundTags.soundId),
  );

  $$SoundTagsTableProcessedTableManager get soundTagsRefs {
    final manager = $$SoundTagsTableTableManager(
      $_db,
      $_db.soundTags,
    ).filter((f) => f.soundId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_soundTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SoundAutoTagsTable, List<SoundAutoTag>>
  _soundAutoTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.soundAutoTags,
    aliasName: $_aliasNameGenerator(db.sounds.id, db.soundAutoTags.soundId),
  );

  $$SoundAutoTagsTableProcessedTableManager get soundAutoTagsRefs {
    final manager = $$SoundAutoTagsTableTableManager(
      $_db,
      $_db.soundAutoTags,
    ).filter((f) => f.soundId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_soundAutoTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SoundsTableFilterComposer
    extends Composer<_$AppDatabase, $SoundsTable> {
  $$SoundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SoundType?, SoundType, int> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gain => $composableBuilder(
    column: $table.gain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get driveFileId => $composableBuilder(
    column: $table.driveFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get driveMd5 => $composableBuilder(
    column: $table.driveMd5,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get waveform => $composableBuilder(
    column: $table.waveform,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get waveformProbeGeneration => $composableBuilder(
    column: $table.waveformProbeGeneration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startOffsetMs => $composableBuilder(
    column: $table.startOffsetMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isProcessed => $composableBuilder(
    column: $table.isProcessed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get autoTaggedAt => $composableBuilder(
    column: $table.autoTaggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get autoEmbedding => $composableBuilder(
    column: $table.autoEmbedding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gainMeasureGeneration => $composableBuilder(
    column: $table.gainMeasureGeneration,
    builder: (column) => ColumnFilters(column),
  );

  $$LibrariesTableFilterComposer get libraryId {
    final $$LibrariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableFilterComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryFoldersTableFilterComposer get folderId {
    final $$LibraryFoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableFilterComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> padSoundsRefs(
    Expression<bool> Function($$PadSoundsTableFilterComposer f) f,
  ) {
    final $$PadSoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.padSounds,
      getReferencedColumn: (t) => t.soundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadSoundsTableFilterComposer(
            $db: $db,
            $table: $db.padSounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savedMultipadSoundsRefs(
    Expression<bool> Function($$SavedMultipadSoundsTableFilterComposer f) f,
  ) {
    final $$SavedMultipadSoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMultipadSounds,
      getReferencedColumn: (t) => t.soundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMultipadSoundsTableFilterComposer(
            $db: $db,
            $table: $db.savedMultipadSounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> soundTagsRefs(
    Expression<bool> Function($$SoundTagsTableFilterComposer f) f,
  ) {
    final $$SoundTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundTags,
      getReferencedColumn: (t) => t.soundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundTagsTableFilterComposer(
            $db: $db,
            $table: $db.soundTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> soundAutoTagsRefs(
    Expression<bool> Function($$SoundAutoTagsTableFilterComposer f) f,
  ) {
    final $$SoundAutoTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundAutoTags,
      getReferencedColumn: (t) => t.soundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundAutoTagsTableFilterComposer(
            $db: $db,
            $table: $db.soundAutoTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SoundsTableOrderingComposer
    extends Composer<_$AppDatabase, $SoundsTable> {
  $$SoundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gain => $composableBuilder(
    column: $table.gain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get driveFileId => $composableBuilder(
    column: $table.driveFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get driveMd5 => $composableBuilder(
    column: $table.driveMd5,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get waveform => $composableBuilder(
    column: $table.waveform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get waveformProbeGeneration => $composableBuilder(
    column: $table.waveformProbeGeneration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startOffsetMs => $composableBuilder(
    column: $table.startOffsetMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isProcessed => $composableBuilder(
    column: $table.isProcessed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get autoTaggedAt => $composableBuilder(
    column: $table.autoTaggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get autoEmbedding => $composableBuilder(
    column: $table.autoEmbedding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gainMeasureGeneration => $composableBuilder(
    column: $table.gainMeasureGeneration,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibrariesTableOrderingComposer get libraryId {
    final $$LibrariesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableOrderingComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryFoldersTableOrderingComposer get folderId {
    final $$LibraryFoldersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableOrderingComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SoundsTable> {
  $$SoundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SoundType?, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<double> get gain =>
      $composableBuilder(column: $table.gain, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get driveFileId => $composableBuilder(
    column: $table.driveFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get driveMd5 =>
      $composableBuilder(column: $table.driveMd5, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get waveform =>
      $composableBuilder(column: $table.waveform, builder: (column) => column);

  GeneratedColumn<int> get waveformProbeGeneration => $composableBuilder(
    column: $table.waveformProbeGeneration,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startOffsetMs => $composableBuilder(
    column: $table.startOffsetMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isProcessed => $composableBuilder(
    column: $table.isProcessed,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get autoTaggedAt => $composableBuilder(
    column: $table.autoTaggedAt,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get autoEmbedding => $composableBuilder(
    column: $table.autoEmbedding,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gainMeasureGeneration => $composableBuilder(
    column: $table.gainMeasureGeneration,
    builder: (column) => column,
  );

  $$LibrariesTableAnnotationComposer get libraryId {
    final $$LibrariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryFoldersTableAnnotationComposer get folderId {
    final $$LibraryFoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> padSoundsRefs<T extends Object>(
    Expression<T> Function($$PadSoundsTableAnnotationComposer a) f,
  ) {
    final $$PadSoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.padSounds,
      getReferencedColumn: (t) => t.soundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadSoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.padSounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savedMultipadSoundsRefs<T extends Object>(
    Expression<T> Function($$SavedMultipadSoundsTableAnnotationComposer a) f,
  ) {
    final $$SavedMultipadSoundsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.savedMultipadSounds,
          getReferencedColumn: (t) => t.soundId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SavedMultipadSoundsTableAnnotationComposer(
                $db: $db,
                $table: $db.savedMultipadSounds,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> soundTagsRefs<T extends Object>(
    Expression<T> Function($$SoundTagsTableAnnotationComposer a) f,
  ) {
    final $$SoundTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundTags,
      getReferencedColumn: (t) => t.soundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.soundTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> soundAutoTagsRefs<T extends Object>(
    Expression<T> Function($$SoundAutoTagsTableAnnotationComposer a) f,
  ) {
    final $$SoundAutoTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundAutoTags,
      getReferencedColumn: (t) => t.soundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundAutoTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.soundAutoTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SoundsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SoundsTable,
          Sound,
          $$SoundsTableFilterComposer,
          $$SoundsTableOrderingComposer,
          $$SoundsTableAnnotationComposer,
          $$SoundsTableCreateCompanionBuilder,
          $$SoundsTableUpdateCompanionBuilder,
          (Sound, $$SoundsTableReferences),
          Sound,
          PrefetchHooks Function({
            bool libraryId,
            bool folderId,
            bool padSoundsRefs,
            bool savedMultipadSoundsRefs,
            bool soundTagsRefs,
            bool soundAutoTagsRefs,
          })
        > {
  $$SoundsTableTableManager(_$AppDatabase db, $SoundsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<SoundType?> type = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<double> gain = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> libraryId = const Value.absent(),
                Value<String?> relativePath = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<String?> driveFileId = const Value.absent(),
                Value<String?> driveMd5 = const Value.absent(),
                Value<int?> folderId = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime?> lastPlayedAt = const Value.absent(),
                Value<Uint8List?> waveform = const Value.absent(),
                Value<int?> waveformProbeGeneration = const Value.absent(),
                Value<int> startOffsetMs = const Value.absent(),
                Value<bool> isProcessed = const Value.absent(),
                Value<DateTime?> autoTaggedAt = const Value.absent(),
                Value<Uint8List?> autoEmbedding = const Value.absent(),
                Value<int?> gainMeasureGeneration = const Value.absent(),
              }) => SoundsCompanion(
                id: id,
                title: title,
                displayName: displayName,
                filePath: filePath,
                type: type,
                color: color,
                gain: gain,
                createdAt: createdAt,
                libraryId: libraryId,
                relativePath: relativePath,
                contentHash: contentHash,
                driveFileId: driveFileId,
                driveMd5: driveMd5,
                folderId: folderId,
                isFavorite: isFavorite,
                lastPlayedAt: lastPlayedAt,
                waveform: waveform,
                waveformProbeGeneration: waveformProbeGeneration,
                startOffsetMs: startOffsetMs,
                isProcessed: isProcessed,
                autoTaggedAt: autoTaggedAt,
                autoEmbedding: autoEmbedding,
                gainMeasureGeneration: gainMeasureGeneration,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String displayName,
                required String filePath,
                Value<SoundType?> type = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<double> gain = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> libraryId = const Value.absent(),
                Value<String?> relativePath = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<String?> driveFileId = const Value.absent(),
                Value<String?> driveMd5 = const Value.absent(),
                Value<int?> folderId = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime?> lastPlayedAt = const Value.absent(),
                Value<Uint8List?> waveform = const Value.absent(),
                Value<int?> waveformProbeGeneration = const Value.absent(),
                Value<int> startOffsetMs = const Value.absent(),
                Value<bool> isProcessed = const Value.absent(),
                Value<DateTime?> autoTaggedAt = const Value.absent(),
                Value<Uint8List?> autoEmbedding = const Value.absent(),
                Value<int?> gainMeasureGeneration = const Value.absent(),
              }) => SoundsCompanion.insert(
                id: id,
                title: title,
                displayName: displayName,
                filePath: filePath,
                type: type,
                color: color,
                gain: gain,
                createdAt: createdAt,
                libraryId: libraryId,
                relativePath: relativePath,
                contentHash: contentHash,
                driveFileId: driveFileId,
                driveMd5: driveMd5,
                folderId: folderId,
                isFavorite: isFavorite,
                lastPlayedAt: lastPlayedAt,
                waveform: waveform,
                waveformProbeGeneration: waveformProbeGeneration,
                startOffsetMs: startOffsetMs,
                isProcessed: isProcessed,
                autoTaggedAt: autoTaggedAt,
                autoEmbedding: autoEmbedding,
                gainMeasureGeneration: gainMeasureGeneration,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$SoundsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                libraryId = false,
                folderId = false,
                padSoundsRefs = false,
                savedMultipadSoundsRefs = false,
                soundTagsRefs = false,
                soundAutoTagsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (padSoundsRefs) db.padSounds,
                    if (savedMultipadSoundsRefs) db.savedMultipadSounds,
                    if (soundTagsRefs) db.soundTags,
                    if (soundAutoTagsRefs) db.soundAutoTags,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libraryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.libraryId,
                                    referencedTable: $$SoundsTableReferences
                                        ._libraryIdTable(db),
                                    referencedColumn: $$SoundsTableReferences
                                        ._libraryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (folderId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.folderId,
                                    referencedTable: $$SoundsTableReferences
                                        ._folderIdTable(db),
                                    referencedColumn: $$SoundsTableReferences
                                        ._folderIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (padSoundsRefs)
                        await $_getPrefetchedData<
                          Sound,
                          $SoundsTable,
                          PadSound
                        >(
                          currentTable: table,
                          referencedTable: $$SoundsTableReferences
                              ._padSoundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SoundsTableReferences(
                                db,
                                table,
                                p0,
                              ).padSoundsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.soundId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (savedMultipadSoundsRefs)
                        await $_getPrefetchedData<
                          Sound,
                          $SoundsTable,
                          SavedMultipadSound
                        >(
                          currentTable: table,
                          referencedTable: $$SoundsTableReferences
                              ._savedMultipadSoundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SoundsTableReferences(
                                db,
                                table,
                                p0,
                              ).savedMultipadSoundsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.soundId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (soundTagsRefs)
                        await $_getPrefetchedData<
                          Sound,
                          $SoundsTable,
                          SoundTag
                        >(
                          currentTable: table,
                          referencedTable: $$SoundsTableReferences
                              ._soundTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SoundsTableReferences(
                                db,
                                table,
                                p0,
                              ).soundTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.soundId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (soundAutoTagsRefs)
                        await $_getPrefetchedData<
                          Sound,
                          $SoundsTable,
                          SoundAutoTag
                        >(
                          currentTable: table,
                          referencedTable: $$SoundsTableReferences
                              ._soundAutoTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SoundsTableReferences(
                                db,
                                table,
                                p0,
                              ).soundAutoTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.soundId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SoundsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SoundsTable,
      Sound,
      $$SoundsTableFilterComposer,
      $$SoundsTableOrderingComposer,
      $$SoundsTableAnnotationComposer,
      $$SoundsTableCreateCompanionBuilder,
      $$SoundsTableUpdateCompanionBuilder,
      (Sound, $$SoundsTableReferences),
      Sound,
      PrefetchHooks Function({
        bool libraryId,
        bool folderId,
        bool padSoundsRefs,
        bool savedMultipadSoundsRefs,
        bool soundTagsRefs,
        bool soundAutoTagsRefs,
      })
    >;
typedef $$SoundBoardsTableCreateCompanionBuilder =
    SoundBoardsCompanion Function({
      Value<int> id,
      required String name,
      Value<int?> color,
      Value<int?> icon,
      Value<int?> libraryId,
      Value<DateTime> createdAt,
      Value<String?> boardKey,
      Value<DateTime> updatedAt,
      Value<String> layouts,
      Value<int> freeCols,
      Value<int> freeRows,
    });
typedef $$SoundBoardsTableUpdateCompanionBuilder =
    SoundBoardsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int?> color,
      Value<int?> icon,
      Value<int?> libraryId,
      Value<DateTime> createdAt,
      Value<String?> boardKey,
      Value<DateTime> updatedAt,
      Value<String> layouts,
      Value<int> freeCols,
      Value<int> freeRows,
    });

final class $$SoundBoardsTableReferences
    extends BaseReferences<_$AppDatabase, $SoundBoardsTable, SoundBoard> {
  $$SoundBoardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibrariesTable _libraryIdTable(_$AppDatabase db) =>
      db.libraries.createAlias(
        $_aliasNameGenerator(db.soundBoards.libraryId, db.libraries.id),
      );

  $$LibrariesTableProcessedTableManager? get libraryId {
    final $_column = $_itemColumn<int>('library_id');
    if ($_column == null) return null;
    final manager = $$LibrariesTableTableManager(
      $_db,
      $_db.libraries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libraryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PadsTable, List<Pad>> _padsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pads,
    aliasName: $_aliasNameGenerator(db.soundBoards.id, db.pads.boardId),
  );

  $$PadsTableProcessedTableManager get padsRefs {
    final manager = $$PadsTableTableManager(
      $_db,
      $_db.pads,
    ).filter((f) => f.boardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_padsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SoundBoardsTableFilterComposer
    extends Composer<_$AppDatabase, $SoundBoardsTable> {
  $$SoundBoardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get boardKey => $composableBuilder(
    column: $table.boardKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get layouts => $composableBuilder(
    column: $table.layouts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get freeCols => $composableBuilder(
    column: $table.freeCols,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get freeRows => $composableBuilder(
    column: $table.freeRows,
    builder: (column) => ColumnFilters(column),
  );

  $$LibrariesTableFilterComposer get libraryId {
    final $$LibrariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableFilterComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> padsRefs(
    Expression<bool> Function($$PadsTableFilterComposer f) f,
  ) {
    final $$PadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pads,
      getReferencedColumn: (t) => t.boardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadsTableFilterComposer(
            $db: $db,
            $table: $db.pads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SoundBoardsTableOrderingComposer
    extends Composer<_$AppDatabase, $SoundBoardsTable> {
  $$SoundBoardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get boardKey => $composableBuilder(
    column: $table.boardKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get layouts => $composableBuilder(
    column: $table.layouts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get freeCols => $composableBuilder(
    column: $table.freeCols,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get freeRows => $composableBuilder(
    column: $table.freeRows,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibrariesTableOrderingComposer get libraryId {
    final $$LibrariesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableOrderingComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundBoardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SoundBoardsTable> {
  $$SoundBoardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get boardKey =>
      $composableBuilder(column: $table.boardKey, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get layouts =>
      $composableBuilder(column: $table.layouts, builder: (column) => column);

  GeneratedColumn<int> get freeCols =>
      $composableBuilder(column: $table.freeCols, builder: (column) => column);

  GeneratedColumn<int> get freeRows =>
      $composableBuilder(column: $table.freeRows, builder: (column) => column);

  $$LibrariesTableAnnotationComposer get libraryId {
    final $$LibrariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> padsRefs<T extends Object>(
    Expression<T> Function($$PadsTableAnnotationComposer a) f,
  ) {
    final $$PadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pads,
      getReferencedColumn: (t) => t.boardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadsTableAnnotationComposer(
            $db: $db,
            $table: $db.pads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SoundBoardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SoundBoardsTable,
          SoundBoard,
          $$SoundBoardsTableFilterComposer,
          $$SoundBoardsTableOrderingComposer,
          $$SoundBoardsTableAnnotationComposer,
          $$SoundBoardsTableCreateCompanionBuilder,
          $$SoundBoardsTableUpdateCompanionBuilder,
          (SoundBoard, $$SoundBoardsTableReferences),
          SoundBoard,
          PrefetchHooks Function({bool libraryId, bool padsRefs})
        > {
  $$SoundBoardsTableTableManager(_$AppDatabase db, $SoundBoardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoundBoardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoundBoardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoundBoardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<int?> icon = const Value.absent(),
                Value<int?> libraryId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> boardKey = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> layouts = const Value.absent(),
                Value<int> freeCols = const Value.absent(),
                Value<int> freeRows = const Value.absent(),
              }) => SoundBoardsCompanion(
                id: id,
                name: name,
                color: color,
                icon: icon,
                libraryId: libraryId,
                createdAt: createdAt,
                boardKey: boardKey,
                updatedAt: updatedAt,
                layouts: layouts,
                freeCols: freeCols,
                freeRows: freeRows,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> color = const Value.absent(),
                Value<int?> icon = const Value.absent(),
                Value<int?> libraryId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> boardKey = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> layouts = const Value.absent(),
                Value<int> freeCols = const Value.absent(),
                Value<int> freeRows = const Value.absent(),
              }) => SoundBoardsCompanion.insert(
                id: id,
                name: name,
                color: color,
                icon: icon,
                libraryId: libraryId,
                createdAt: createdAt,
                boardKey: boardKey,
                updatedAt: updatedAt,
                layouts: layouts,
                freeCols: freeCols,
                freeRows: freeRows,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SoundBoardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({libraryId = false, padsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (padsRefs) db.pads],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (libraryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.libraryId,
                                referencedTable: $$SoundBoardsTableReferences
                                    ._libraryIdTable(db),
                                referencedColumn: $$SoundBoardsTableReferences
                                    ._libraryIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (padsRefs)
                    await $_getPrefetchedData<
                      SoundBoard,
                      $SoundBoardsTable,
                      Pad
                    >(
                      currentTable: table,
                      referencedTable: $$SoundBoardsTableReferences
                          ._padsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SoundBoardsTableReferences(db, table, p0).padsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.boardId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SoundBoardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SoundBoardsTable,
      SoundBoard,
      $$SoundBoardsTableFilterComposer,
      $$SoundBoardsTableOrderingComposer,
      $$SoundBoardsTableAnnotationComposer,
      $$SoundBoardsTableCreateCompanionBuilder,
      $$SoundBoardsTableUpdateCompanionBuilder,
      (SoundBoard, $$SoundBoardsTableReferences),
      SoundBoard,
      PrefetchHooks Function({bool libraryId, bool padsRefs})
    >;
typedef $$WatchedPathsTableCreateCompanionBuilder =
    WatchedPathsCompanion Function({
      Value<int> id,
      required String path,
      Value<bool> isDirectory,
      Value<String?> accountEmail,
      Value<String?> driveFileId,
      Value<DateTime> addedAt,
    });
typedef $$WatchedPathsTableUpdateCompanionBuilder =
    WatchedPathsCompanion Function({
      Value<int> id,
      Value<String> path,
      Value<bool> isDirectory,
      Value<String?> accountEmail,
      Value<String?> driveFileId,
      Value<DateTime> addedAt,
    });

class $$WatchedPathsTableFilterComposer
    extends Composer<_$AppDatabase, $WatchedPathsTable> {
  $$WatchedPathsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirectory => $composableBuilder(
    column: $table.isDirectory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountEmail => $composableBuilder(
    column: $table.accountEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get driveFileId => $composableBuilder(
    column: $table.driveFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchedPathsTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchedPathsTable> {
  $$WatchedPathsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirectory => $composableBuilder(
    column: $table.isDirectory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountEmail => $composableBuilder(
    column: $table.accountEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get driveFileId => $composableBuilder(
    column: $table.driveFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchedPathsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchedPathsTable> {
  $$WatchedPathsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<bool> get isDirectory => $composableBuilder(
    column: $table.isDirectory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountEmail => $composableBuilder(
    column: $table.accountEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get driveFileId => $composableBuilder(
    column: $table.driveFileId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$WatchedPathsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchedPathsTable,
          WatchedPath,
          $$WatchedPathsTableFilterComposer,
          $$WatchedPathsTableOrderingComposer,
          $$WatchedPathsTableAnnotationComposer,
          $$WatchedPathsTableCreateCompanionBuilder,
          $$WatchedPathsTableUpdateCompanionBuilder,
          (
            WatchedPath,
            BaseReferences<_$AppDatabase, $WatchedPathsTable, WatchedPath>,
          ),
          WatchedPath,
          PrefetchHooks Function()
        > {
  $$WatchedPathsTableTableManager(_$AppDatabase db, $WatchedPathsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchedPathsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchedPathsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchedPathsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<bool> isDirectory = const Value.absent(),
                Value<String?> accountEmail = const Value.absent(),
                Value<String?> driveFileId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => WatchedPathsCompanion(
                id: id,
                path: path,
                isDirectory: isDirectory,
                accountEmail: accountEmail,
                driveFileId: driveFileId,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String path,
                Value<bool> isDirectory = const Value.absent(),
                Value<String?> accountEmail = const Value.absent(),
                Value<String?> driveFileId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => WatchedPathsCompanion.insert(
                id: id,
                path: path,
                isDirectory: isDirectory,
                accountEmail: accountEmail,
                driveFileId: driveFileId,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchedPathsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchedPathsTable,
      WatchedPath,
      $$WatchedPathsTableFilterComposer,
      $$WatchedPathsTableOrderingComposer,
      $$WatchedPathsTableAnnotationComposer,
      $$WatchedPathsTableCreateCompanionBuilder,
      $$WatchedPathsTableUpdateCompanionBuilder,
      (
        WatchedPath,
        BaseReferences<_$AppDatabase, $WatchedPathsTable, WatchedPath>,
      ),
      WatchedPath,
      PrefetchHooks Function()
    >;
typedef $$PadsTableCreateCompanionBuilder =
    PadsCompanion Function({
      Value<int> id,
      required int boardId,
      Value<String?> name,
      Value<int?> color,
      Value<int> sortOrder,
      Value<int> rowIndex,
      Value<PadPlayMode> playMode,
      Value<DateTime> createdAt,
      Value<int?> hotkey,
      Value<int?> freeCol,
      Value<int?> freeRow,
    });
typedef $$PadsTableUpdateCompanionBuilder =
    PadsCompanion Function({
      Value<int> id,
      Value<int> boardId,
      Value<String?> name,
      Value<int?> color,
      Value<int> sortOrder,
      Value<int> rowIndex,
      Value<PadPlayMode> playMode,
      Value<DateTime> createdAt,
      Value<int?> hotkey,
      Value<int?> freeCol,
      Value<int?> freeRow,
    });

final class $$PadsTableReferences
    extends BaseReferences<_$AppDatabase, $PadsTable, Pad> {
  $$PadsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SoundBoardsTable _boardIdTable(_$AppDatabase db) => db.soundBoards
      .createAlias($_aliasNameGenerator(db.pads.boardId, db.soundBoards.id));

  $$SoundBoardsTableProcessedTableManager get boardId {
    final $_column = $_itemColumn<int>('board_id')!;

    final manager = $$SoundBoardsTableTableManager(
      $_db,
      $_db.soundBoards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_boardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PadSoundsTable, List<PadSound>>
  _padSoundsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.padSounds,
    aliasName: $_aliasNameGenerator(db.pads.id, db.padSounds.padId),
  );

  $$PadSoundsTableProcessedTableManager get padSoundsRefs {
    final manager = $$PadSoundsTableTableManager(
      $_db,
      $_db.padSounds,
    ).filter((f) => f.padId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_padSoundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PadsTableFilterComposer extends Composer<_$AppDatabase, $PadsTable> {
  $$PadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowIndex => $composableBuilder(
    column: $table.rowIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PadPlayMode, PadPlayMode, int> get playMode =>
      $composableBuilder(
        column: $table.playMode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hotkey => $composableBuilder(
    column: $table.hotkey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get freeCol => $composableBuilder(
    column: $table.freeCol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get freeRow => $composableBuilder(
    column: $table.freeRow,
    builder: (column) => ColumnFilters(column),
  );

  $$SoundBoardsTableFilterComposer get boardId {
    final $$SoundBoardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.soundBoards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundBoardsTableFilterComposer(
            $db: $db,
            $table: $db.soundBoards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> padSoundsRefs(
    Expression<bool> Function($$PadSoundsTableFilterComposer f) f,
  ) {
    final $$PadSoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.padSounds,
      getReferencedColumn: (t) => t.padId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadSoundsTableFilterComposer(
            $db: $db,
            $table: $db.padSounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PadsTableOrderingComposer extends Composer<_$AppDatabase, $PadsTable> {
  $$PadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowIndex => $composableBuilder(
    column: $table.rowIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playMode => $composableBuilder(
    column: $table.playMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hotkey => $composableBuilder(
    column: $table.hotkey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get freeCol => $composableBuilder(
    column: $table.freeCol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get freeRow => $composableBuilder(
    column: $table.freeRow,
    builder: (column) => ColumnOrderings(column),
  );

  $$SoundBoardsTableOrderingComposer get boardId {
    final $$SoundBoardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.soundBoards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundBoardsTableOrderingComposer(
            $db: $db,
            $table: $db.soundBoards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PadsTable> {
  $$PadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get rowIndex =>
      $composableBuilder(column: $table.rowIndex, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PadPlayMode, int> get playMode =>
      $composableBuilder(column: $table.playMode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get hotkey =>
      $composableBuilder(column: $table.hotkey, builder: (column) => column);

  GeneratedColumn<int> get freeCol =>
      $composableBuilder(column: $table.freeCol, builder: (column) => column);

  GeneratedColumn<int> get freeRow =>
      $composableBuilder(column: $table.freeRow, builder: (column) => column);

  $$SoundBoardsTableAnnotationComposer get boardId {
    final $$SoundBoardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.soundBoards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundBoardsTableAnnotationComposer(
            $db: $db,
            $table: $db.soundBoards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> padSoundsRefs<T extends Object>(
    Expression<T> Function($$PadSoundsTableAnnotationComposer a) f,
  ) {
    final $$PadSoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.padSounds,
      getReferencedColumn: (t) => t.padId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadSoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.padSounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PadsTable,
          Pad,
          $$PadsTableFilterComposer,
          $$PadsTableOrderingComposer,
          $$PadsTableAnnotationComposer,
          $$PadsTableCreateCompanionBuilder,
          $$PadsTableUpdateCompanionBuilder,
          (Pad, $$PadsTableReferences),
          Pad,
          PrefetchHooks Function({bool boardId, bool padSoundsRefs})
        > {
  $$PadsTableTableManager(_$AppDatabase db, $PadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> boardId = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowIndex = const Value.absent(),
                Value<PadPlayMode> playMode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> hotkey = const Value.absent(),
                Value<int?> freeCol = const Value.absent(),
                Value<int?> freeRow = const Value.absent(),
              }) => PadsCompanion(
                id: id,
                boardId: boardId,
                name: name,
                color: color,
                sortOrder: sortOrder,
                rowIndex: rowIndex,
                playMode: playMode,
                createdAt: createdAt,
                hotkey: hotkey,
                freeCol: freeCol,
                freeRow: freeRow,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int boardId,
                Value<String?> name = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowIndex = const Value.absent(),
                Value<PadPlayMode> playMode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> hotkey = const Value.absent(),
                Value<int?> freeCol = const Value.absent(),
                Value<int?> freeRow = const Value.absent(),
              }) => PadsCompanion.insert(
                id: id,
                boardId: boardId,
                name: name,
                color: color,
                sortOrder: sortOrder,
                rowIndex: rowIndex,
                playMode: playMode,
                createdAt: createdAt,
                hotkey: hotkey,
                freeCol: freeCol,
                freeRow: freeRow,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$PadsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({boardId = false, padSoundsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (padSoundsRefs) db.padSounds],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (boardId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.boardId,
                                referencedTable: $$PadsTableReferences
                                    ._boardIdTable(db),
                                referencedColumn: $$PadsTableReferences
                                    ._boardIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (padSoundsRefs)
                    await $_getPrefetchedData<Pad, $PadsTable, PadSound>(
                      currentTable: table,
                      referencedTable: $$PadsTableReferences
                          ._padSoundsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PadsTableReferences(db, table, p0).padSoundsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.padId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PadsTable,
      Pad,
      $$PadsTableFilterComposer,
      $$PadsTableOrderingComposer,
      $$PadsTableAnnotationComposer,
      $$PadsTableCreateCompanionBuilder,
      $$PadsTableUpdateCompanionBuilder,
      (Pad, $$PadsTableReferences),
      Pad,
      PrefetchHooks Function({bool boardId, bool padSoundsRefs})
    >;
typedef $$PadSoundsTableCreateCompanionBuilder =
    PadSoundsCompanion Function({
      required int padId,
      required int soundId,
      Value<int> sortOrder,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });
typedef $$PadSoundsTableUpdateCompanionBuilder =
    PadSoundsCompanion Function({
      Value<int> padId,
      Value<int> soundId,
      Value<int> sortOrder,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

final class $$PadSoundsTableReferences
    extends BaseReferences<_$AppDatabase, $PadSoundsTable, PadSound> {
  $$PadSoundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PadsTable _padIdTable(_$AppDatabase db) =>
      db.pads.createAlias($_aliasNameGenerator(db.padSounds.padId, db.pads.id));

  $$PadsTableProcessedTableManager get padId {
    final $_column = $_itemColumn<int>('pad_id')!;

    final manager = $$PadsTableTableManager(
      $_db,
      $_db.pads,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_padIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SoundsTable _soundIdTable(_$AppDatabase db) => db.sounds.createAlias(
    $_aliasNameGenerator(db.padSounds.soundId, db.sounds.id),
  );

  $$SoundsTableProcessedTableManager get soundId {
    final $_column = $_itemColumn<int>('sound_id')!;

    final manager = $$SoundsTableTableManager(
      $_db,
      $_db.sounds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_soundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PadSoundsTableFilterComposer
    extends Composer<_$AppDatabase, $PadSoundsTable> {
  $$PadSoundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PadsTableFilterComposer get padId {
    final $$PadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.padId,
      referencedTable: $db.pads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadsTableFilterComposer(
            $db: $db,
            $table: $db.pads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SoundsTableFilterComposer get soundId {
    final $$SoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableFilterComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PadSoundsTableOrderingComposer
    extends Composer<_$AppDatabase, $PadSoundsTable> {
  $$PadSoundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PadsTableOrderingComposer get padId {
    final $$PadsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.padId,
      referencedTable: $db.pads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadsTableOrderingComposer(
            $db: $db,
            $table: $db.pads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SoundsTableOrderingComposer get soundId {
    final $$SoundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableOrderingComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PadSoundsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PadSoundsTable> {
  $$PadSoundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$PadsTableAnnotationComposer get padId {
    final $$PadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.padId,
      referencedTable: $db.pads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadsTableAnnotationComposer(
            $db: $db,
            $table: $db.pads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SoundsTableAnnotationComposer get soundId {
    final $$SoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PadSoundsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PadSoundsTable,
          PadSound,
          $$PadSoundsTableFilterComposer,
          $$PadSoundsTableOrderingComposer,
          $$PadSoundsTableAnnotationComposer,
          $$PadSoundsTableCreateCompanionBuilder,
          $$PadSoundsTableUpdateCompanionBuilder,
          (PadSound, $$PadSoundsTableReferences),
          PadSound,
          PrefetchHooks Function({bool padId, bool soundId})
        > {
  $$PadSoundsTableTableManager(_$AppDatabase db, $PadSoundsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PadSoundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PadSoundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PadSoundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> padId = const Value.absent(),
                Value<int> soundId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PadSoundsCompanion(
                padId: padId,
                soundId: soundId,
                sortOrder: sortOrder,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int padId,
                required int soundId,
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PadSoundsCompanion.insert(
                padId: padId,
                soundId: soundId,
                sortOrder: sortOrder,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PadSoundsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({padId = false, soundId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (padId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.padId,
                                referencedTable: $$PadSoundsTableReferences
                                    ._padIdTable(db),
                                referencedColumn: $$PadSoundsTableReferences
                                    ._padIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (soundId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.soundId,
                                referencedTable: $$PadSoundsTableReferences
                                    ._soundIdTable(db),
                                referencedColumn: $$PadSoundsTableReferences
                                    ._soundIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PadSoundsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PadSoundsTable,
      PadSound,
      $$PadSoundsTableFilterComposer,
      $$PadSoundsTableOrderingComposer,
      $$PadSoundsTableAnnotationComposer,
      $$PadSoundsTableCreateCompanionBuilder,
      $$PadSoundsTableUpdateCompanionBuilder,
      (PadSound, $$PadSoundsTableReferences),
      PadSound,
      PrefetchHooks Function({bool padId, bool soundId})
    >;
typedef $$SavedMultipadsTableCreateCompanionBuilder =
    SavedMultipadsCompanion Function({
      Value<int> id,
      required String multipadKey,
      required String name,
      Value<int?> color,
      Value<PadPlayMode> playMode,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int?> libraryId,
      Value<DateTime?> lastPlayedAt,
    });
typedef $$SavedMultipadsTableUpdateCompanionBuilder =
    SavedMultipadsCompanion Function({
      Value<int> id,
      Value<String> multipadKey,
      Value<String> name,
      Value<int?> color,
      Value<PadPlayMode> playMode,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int?> libraryId,
      Value<DateTime?> lastPlayedAt,
    });

final class $$SavedMultipadsTableReferences
    extends BaseReferences<_$AppDatabase, $SavedMultipadsTable, SavedMultipad> {
  $$SavedMultipadsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibrariesTable _libraryIdTable(_$AppDatabase db) =>
      db.libraries.createAlias(
        $_aliasNameGenerator(db.savedMultipads.libraryId, db.libraries.id),
      );

  $$LibrariesTableProcessedTableManager? get libraryId {
    final $_column = $_itemColumn<int>('library_id');
    if ($_column == null) return null;
    final manager = $$LibrariesTableTableManager(
      $_db,
      $_db.libraries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libraryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $SavedMultipadSoundsTable,
    List<SavedMultipadSound>
  >
  _savedMultipadSoundsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.savedMultipadSounds,
        aliasName: $_aliasNameGenerator(
          db.savedMultipads.id,
          db.savedMultipadSounds.multipadId,
        ),
      );

  $$SavedMultipadSoundsTableProcessedTableManager get savedMultipadSoundsRefs {
    final manager = $$SavedMultipadSoundsTableTableManager(
      $_db,
      $_db.savedMultipadSounds,
    ).filter((f) => f.multipadId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _savedMultipadSoundsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SavedMultipadsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMultipadsTable> {
  $$SavedMultipadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get multipadKey => $composableBuilder(
    column: $table.multipadKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PadPlayMode, PadPlayMode, int> get playMode =>
      $composableBuilder(
        column: $table.playMode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LibrariesTableFilterComposer get libraryId {
    final $$LibrariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableFilterComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> savedMultipadSoundsRefs(
    Expression<bool> Function($$SavedMultipadSoundsTableFilterComposer f) f,
  ) {
    final $$SavedMultipadSoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMultipadSounds,
      getReferencedColumn: (t) => t.multipadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMultipadSoundsTableFilterComposer(
            $db: $db,
            $table: $db.savedMultipadSounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavedMultipadsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMultipadsTable> {
  $$SavedMultipadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get multipadKey => $composableBuilder(
    column: $table.multipadKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playMode => $composableBuilder(
    column: $table.playMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibrariesTableOrderingComposer get libraryId {
    final $$LibrariesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableOrderingComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMultipadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMultipadsTable> {
  $$SavedMultipadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get multipadKey => $composableBuilder(
    column: $table.multipadKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PadPlayMode, int> get playMode =>
      $composableBuilder(column: $table.playMode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => column,
  );

  $$LibrariesTableAnnotationComposer get libraryId {
    final $$LibrariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> savedMultipadSoundsRefs<T extends Object>(
    Expression<T> Function($$SavedMultipadSoundsTableAnnotationComposer a) f,
  ) {
    final $$SavedMultipadSoundsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.savedMultipadSounds,
          getReferencedColumn: (t) => t.multipadId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SavedMultipadSoundsTableAnnotationComposer(
                $db: $db,
                $table: $db.savedMultipadSounds,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SavedMultipadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMultipadsTable,
          SavedMultipad,
          $$SavedMultipadsTableFilterComposer,
          $$SavedMultipadsTableOrderingComposer,
          $$SavedMultipadsTableAnnotationComposer,
          $$SavedMultipadsTableCreateCompanionBuilder,
          $$SavedMultipadsTableUpdateCompanionBuilder,
          (SavedMultipad, $$SavedMultipadsTableReferences),
          SavedMultipad,
          PrefetchHooks Function({bool libraryId, bool savedMultipadSoundsRefs})
        > {
  $$SavedMultipadsTableTableManager(
    _$AppDatabase db,
    $SavedMultipadsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMultipadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedMultipadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedMultipadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> multipadKey = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<PadPlayMode> playMode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> libraryId = const Value.absent(),
                Value<DateTime?> lastPlayedAt = const Value.absent(),
              }) => SavedMultipadsCompanion(
                id: id,
                multipadKey: multipadKey,
                name: name,
                color: color,
                playMode: playMode,
                createdAt: createdAt,
                updatedAt: updatedAt,
                libraryId: libraryId,
                lastPlayedAt: lastPlayedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String multipadKey,
                required String name,
                Value<int?> color = const Value.absent(),
                Value<PadPlayMode> playMode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> libraryId = const Value.absent(),
                Value<DateTime?> lastPlayedAt = const Value.absent(),
              }) => SavedMultipadsCompanion.insert(
                id: id,
                multipadKey: multipadKey,
                name: name,
                color: color,
                playMode: playMode,
                createdAt: createdAt,
                updatedAt: updatedAt,
                libraryId: libraryId,
                lastPlayedAt: lastPlayedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SavedMultipadsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({libraryId = false, savedMultipadSoundsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (savedMultipadSoundsRefs) db.savedMultipadSounds,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libraryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.libraryId,
                                    referencedTable:
                                        $$SavedMultipadsTableReferences
                                            ._libraryIdTable(db),
                                    referencedColumn:
                                        $$SavedMultipadsTableReferences
                                            ._libraryIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (savedMultipadSoundsRefs)
                        await $_getPrefetchedData<
                          SavedMultipad,
                          $SavedMultipadsTable,
                          SavedMultipadSound
                        >(
                          currentTable: table,
                          referencedTable: $$SavedMultipadsTableReferences
                              ._savedMultipadSoundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SavedMultipadsTableReferences(
                                db,
                                table,
                                p0,
                              ).savedMultipadSoundsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.multipadId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SavedMultipadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMultipadsTable,
      SavedMultipad,
      $$SavedMultipadsTableFilterComposer,
      $$SavedMultipadsTableOrderingComposer,
      $$SavedMultipadsTableAnnotationComposer,
      $$SavedMultipadsTableCreateCompanionBuilder,
      $$SavedMultipadsTableUpdateCompanionBuilder,
      (SavedMultipad, $$SavedMultipadsTableReferences),
      SavedMultipad,
      PrefetchHooks Function({bool libraryId, bool savedMultipadSoundsRefs})
    >;
typedef $$SavedMultipadSoundsTableCreateCompanionBuilder =
    SavedMultipadSoundsCompanion Function({
      required int multipadId,
      required int soundId,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$SavedMultipadSoundsTableUpdateCompanionBuilder =
    SavedMultipadSoundsCompanion Function({
      Value<int> multipadId,
      Value<int> soundId,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$SavedMultipadSoundsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SavedMultipadSoundsTable,
          SavedMultipadSound
        > {
  $$SavedMultipadSoundsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SavedMultipadsTable _multipadIdTable(_$AppDatabase db) =>
      db.savedMultipads.createAlias(
        $_aliasNameGenerator(
          db.savedMultipadSounds.multipadId,
          db.savedMultipads.id,
        ),
      );

  $$SavedMultipadsTableProcessedTableManager get multipadId {
    final $_column = $_itemColumn<int>('multipad_id')!;

    final manager = $$SavedMultipadsTableTableManager(
      $_db,
      $_db.savedMultipads,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_multipadIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SoundsTable _soundIdTable(_$AppDatabase db) => db.sounds.createAlias(
    $_aliasNameGenerator(db.savedMultipadSounds.soundId, db.sounds.id),
  );

  $$SoundsTableProcessedTableManager get soundId {
    final $_column = $_itemColumn<int>('sound_id')!;

    final manager = $$SoundsTableTableManager(
      $_db,
      $_db.sounds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_soundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavedMultipadSoundsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMultipadSoundsTable> {
  $$SavedMultipadSoundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$SavedMultipadsTableFilterComposer get multipadId {
    final $$SavedMultipadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.multipadId,
      referencedTable: $db.savedMultipads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMultipadsTableFilterComposer(
            $db: $db,
            $table: $db.savedMultipads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SoundsTableFilterComposer get soundId {
    final $$SoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableFilterComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMultipadSoundsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMultipadSoundsTable> {
  $$SavedMultipadSoundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$SavedMultipadsTableOrderingComposer get multipadId {
    final $$SavedMultipadsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.multipadId,
      referencedTable: $db.savedMultipads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMultipadsTableOrderingComposer(
            $db: $db,
            $table: $db.savedMultipads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SoundsTableOrderingComposer get soundId {
    final $$SoundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableOrderingComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMultipadSoundsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMultipadSoundsTable> {
  $$SavedMultipadSoundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$SavedMultipadsTableAnnotationComposer get multipadId {
    final $$SavedMultipadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.multipadId,
      referencedTable: $db.savedMultipads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMultipadsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMultipads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SoundsTableAnnotationComposer get soundId {
    final $$SoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMultipadSoundsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMultipadSoundsTable,
          SavedMultipadSound,
          $$SavedMultipadSoundsTableFilterComposer,
          $$SavedMultipadSoundsTableOrderingComposer,
          $$SavedMultipadSoundsTableAnnotationComposer,
          $$SavedMultipadSoundsTableCreateCompanionBuilder,
          $$SavedMultipadSoundsTableUpdateCompanionBuilder,
          (SavedMultipadSound, $$SavedMultipadSoundsTableReferences),
          SavedMultipadSound,
          PrefetchHooks Function({bool multipadId, bool soundId})
        > {
  $$SavedMultipadSoundsTableTableManager(
    _$AppDatabase db,
    $SavedMultipadSoundsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMultipadSoundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedMultipadSoundsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SavedMultipadSoundsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> multipadId = const Value.absent(),
                Value<int> soundId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedMultipadSoundsCompanion(
                multipadId: multipadId,
                soundId: soundId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int multipadId,
                required int soundId,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedMultipadSoundsCompanion.insert(
                multipadId: multipadId,
                soundId: soundId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SavedMultipadSoundsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({multipadId = false, soundId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (multipadId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.multipadId,
                                referencedTable:
                                    $$SavedMultipadSoundsTableReferences
                                        ._multipadIdTable(db),
                                referencedColumn:
                                    $$SavedMultipadSoundsTableReferences
                                        ._multipadIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (soundId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.soundId,
                                referencedTable:
                                    $$SavedMultipadSoundsTableReferences
                                        ._soundIdTable(db),
                                referencedColumn:
                                    $$SavedMultipadSoundsTableReferences
                                        ._soundIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SavedMultipadSoundsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMultipadSoundsTable,
      SavedMultipadSound,
      $$SavedMultipadSoundsTableFilterComposer,
      $$SavedMultipadSoundsTableOrderingComposer,
      $$SavedMultipadSoundsTableAnnotationComposer,
      $$SavedMultipadSoundsTableCreateCompanionBuilder,
      $$SavedMultipadSoundsTableUpdateCompanionBuilder,
      (SavedMultipadSound, $$SavedMultipadSoundsTableReferences),
      SavedMultipadSound,
      PrefetchHooks Function({bool multipadId, bool soundId})
    >;
typedef $$SavedMultipadTombstonesTableCreateCompanionBuilder =
    SavedMultipadTombstonesCompanion Function({
      required String multipadKey,
      required int libraryId,
      Value<DateTime> deletedAt,
      Value<int> rowid,
    });
typedef $$SavedMultipadTombstonesTableUpdateCompanionBuilder =
    SavedMultipadTombstonesCompanion Function({
      Value<String> multipadKey,
      Value<int> libraryId,
      Value<DateTime> deletedAt,
      Value<int> rowid,
    });

final class $$SavedMultipadTombstonesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SavedMultipadTombstonesTable,
          SavedMultipadTombstone
        > {
  $$SavedMultipadTombstonesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibrariesTable _libraryIdTable(_$AppDatabase db) =>
      db.libraries.createAlias(
        $_aliasNameGenerator(
          db.savedMultipadTombstones.libraryId,
          db.libraries.id,
        ),
      );

  $$LibrariesTableProcessedTableManager get libraryId {
    final $_column = $_itemColumn<int>('library_id')!;

    final manager = $$LibrariesTableTableManager(
      $_db,
      $_db.libraries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libraryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavedMultipadTombstonesTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMultipadTombstonesTable> {
  $$SavedMultipadTombstonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get multipadKey => $composableBuilder(
    column: $table.multipadKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LibrariesTableFilterComposer get libraryId {
    final $$LibrariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableFilterComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMultipadTombstonesTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMultipadTombstonesTable> {
  $$SavedMultipadTombstonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get multipadKey => $composableBuilder(
    column: $table.multipadKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibrariesTableOrderingComposer get libraryId {
    final $$LibrariesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableOrderingComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMultipadTombstonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMultipadTombstonesTable> {
  $$SavedMultipadTombstonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get multipadKey => $composableBuilder(
    column: $table.multipadKey,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$LibrariesTableAnnotationComposer get libraryId {
    final $$LibrariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryId,
      referencedTable: $db.libraries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibrariesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMultipadTombstonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMultipadTombstonesTable,
          SavedMultipadTombstone,
          $$SavedMultipadTombstonesTableFilterComposer,
          $$SavedMultipadTombstonesTableOrderingComposer,
          $$SavedMultipadTombstonesTableAnnotationComposer,
          $$SavedMultipadTombstonesTableCreateCompanionBuilder,
          $$SavedMultipadTombstonesTableUpdateCompanionBuilder,
          (SavedMultipadTombstone, $$SavedMultipadTombstonesTableReferences),
          SavedMultipadTombstone,
          PrefetchHooks Function({bool libraryId})
        > {
  $$SavedMultipadTombstonesTableTableManager(
    _$AppDatabase db,
    $SavedMultipadTombstonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMultipadTombstonesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SavedMultipadTombstonesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SavedMultipadTombstonesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> multipadKey = const Value.absent(),
                Value<int> libraryId = const Value.absent(),
                Value<DateTime> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedMultipadTombstonesCompanion(
                multipadKey: multipadKey,
                libraryId: libraryId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String multipadKey,
                required int libraryId,
                Value<DateTime> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedMultipadTombstonesCompanion.insert(
                multipadKey: multipadKey,
                libraryId: libraryId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SavedMultipadTombstonesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({libraryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (libraryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.libraryId,
                                referencedTable:
                                    $$SavedMultipadTombstonesTableReferences
                                        ._libraryIdTable(db),
                                referencedColumn:
                                    $$SavedMultipadTombstonesTableReferences
                                        ._libraryIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SavedMultipadTombstonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMultipadTombstonesTable,
      SavedMultipadTombstone,
      $$SavedMultipadTombstonesTableFilterComposer,
      $$SavedMultipadTombstonesTableOrderingComposer,
      $$SavedMultipadTombstonesTableAnnotationComposer,
      $$SavedMultipadTombstonesTableCreateCompanionBuilder,
      $$SavedMultipadTombstonesTableUpdateCompanionBuilder,
      (SavedMultipadTombstone, $$SavedMultipadTombstonesTableReferences),
      SavedMultipadTombstone,
      PrefetchHooks Function({bool libraryId})
    >;
typedef $$TagCategoriesTableCreateCompanionBuilder =
    TagCategoriesCompanion Function({
      Value<int> id,
      required String name,
      required int color,
      Value<int> sortOrder,
      Value<String?> description,
    });
typedef $$TagCategoriesTableUpdateCompanionBuilder =
    TagCategoriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> color,
      Value<int> sortOrder,
      Value<String?> description,
    });

final class $$TagCategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $TagCategoriesTable, TagCategory> {
  $$TagCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$TagItemsTable, List<TagItem>> _tagItemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tagItems,
    aliasName: $_aliasNameGenerator(
      db.tagCategories.id,
      db.tagItems.categoryId,
    ),
  );

  $$TagItemsTableProcessedTableManager get tagItemsRefs {
    final manager = $$TagItemsTableTableManager(
      $_db,
      $_db.tagItems,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tagItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $TagCategoriesTable> {
  $$TagCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tagItemsRefs(
    Expression<bool> Function($$TagItemsTableFilterComposer f) f,
  ) {
    final $$TagItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableFilterComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $TagCategoriesTable> {
  $$TagCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagCategoriesTable> {
  $$TagCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  Expression<T> tagItemsRefs<T extends Object>(
    Expression<T> Function($$TagItemsTableAnnotationComposer a) f,
  ) {
    final $$TagItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagCategoriesTable,
          TagCategory,
          $$TagCategoriesTableFilterComposer,
          $$TagCategoriesTableOrderingComposer,
          $$TagCategoriesTableAnnotationComposer,
          $$TagCategoriesTableCreateCompanionBuilder,
          $$TagCategoriesTableUpdateCompanionBuilder,
          (TagCategory, $$TagCategoriesTableReferences),
          TagCategory,
          PrefetchHooks Function({bool tagItemsRefs})
        > {
  $$TagCategoriesTableTableManager(_$AppDatabase db, $TagCategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => TagCategoriesCompanion(
                id: id,
                name: name,
                color: color,
                sortOrder: sortOrder,
                description: description,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int color,
                Value<int> sortOrder = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => TagCategoriesCompanion.insert(
                id: id,
                name: name,
                color: color,
                sortOrder: sortOrder,
                description: description,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TagCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tagItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tagItemsRefs) db.tagItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tagItemsRefs)
                    await $_getPrefetchedData<
                      TagCategory,
                      $TagCategoriesTable,
                      TagItem
                    >(
                      currentTable: table,
                      referencedTable: $$TagCategoriesTableReferences
                          ._tagItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TagCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).tagItemsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.categoryId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TagCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagCategoriesTable,
      TagCategory,
      $$TagCategoriesTableFilterComposer,
      $$TagCategoriesTableOrderingComposer,
      $$TagCategoriesTableAnnotationComposer,
      $$TagCategoriesTableCreateCompanionBuilder,
      $$TagCategoriesTableUpdateCompanionBuilder,
      (TagCategory, $$TagCategoriesTableReferences),
      TagCategory,
      PrefetchHooks Function({bool tagItemsRefs})
    >;
typedef $$TagItemsTableCreateCompanionBuilder =
    TagItemsCompanion Function({
      Value<int> id,
      required int categoryId,
      required String name,
      required String normalizedName,
      Value<String?> description,
    });
typedef $$TagItemsTableUpdateCompanionBuilder =
    TagItemsCompanion Function({
      Value<int> id,
      Value<int> categoryId,
      Value<String> name,
      Value<String> normalizedName,
      Value<String?> description,
    });

final class $$TagItemsTableReferences
    extends BaseReferences<_$AppDatabase, $TagItemsTable, TagItem> {
  $$TagItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TagCategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.tagCategories.createAlias(
        $_aliasNameGenerator(db.tagItems.categoryId, db.tagCategories.id),
      );

  $$TagCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$TagCategoriesTableTableManager(
      $_db,
      $_db.tagCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SoundTagsTable, List<SoundTag>>
  _soundTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.soundTags,
    aliasName: $_aliasNameGenerator(db.tagItems.id, db.soundTags.tagId),
  );

  $$SoundTagsTableProcessedTableManager get soundTagsRefs {
    final manager = $$SoundTagsTableTableManager(
      $_db,
      $_db.soundTags,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_soundTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SoundAutoTagsTable, List<SoundAutoTag>>
  _soundAutoTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.soundAutoTags,
    aliasName: $_aliasNameGenerator(db.tagItems.id, db.soundAutoTags.tagId),
  );

  $$SoundAutoTagsTableProcessedTableManager get soundAutoTagsRefs {
    final manager = $$SoundAutoTagsTableTableManager(
      $_db,
      $_db.soundAutoTags,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_soundAutoTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TagAliasesTable, List<TagAliase>>
  _tagAliasesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.tagAliases,
    aliasName: $_aliasNameGenerator(db.tagItems.id, db.tagAliases.tagId),
  );

  $$TagAliasesTableProcessedTableManager get tagAliasesRefs {
    final manager = $$TagAliasesTableTableManager(
      $_db,
      $_db.tagAliases,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tagAliasesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagItemsTableFilterComposer
    extends Composer<_$AppDatabase, $TagItemsTable> {
  $$TagItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  $$TagCategoriesTableFilterComposer get categoryId {
    final $$TagCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.tagCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.tagCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> soundTagsRefs(
    Expression<bool> Function($$SoundTagsTableFilterComposer f) f,
  ) {
    final $$SoundTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundTagsTableFilterComposer(
            $db: $db,
            $table: $db.soundTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> soundAutoTagsRefs(
    Expression<bool> Function($$SoundAutoTagsTableFilterComposer f) f,
  ) {
    final $$SoundAutoTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundAutoTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundAutoTagsTableFilterComposer(
            $db: $db,
            $table: $db.soundAutoTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tagAliasesRefs(
    Expression<bool> Function($$TagAliasesTableFilterComposer f) f,
  ) {
    final $$TagAliasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tagAliases,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagAliasesTableFilterComposer(
            $db: $db,
            $table: $db.tagAliases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $TagItemsTable> {
  $$TagItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  $$TagCategoriesTableOrderingComposer get categoryId {
    final $$TagCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.tagCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.tagCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagItemsTable> {
  $$TagItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  $$TagCategoriesTableAnnotationComposer get categoryId {
    final $$TagCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.tagCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.tagCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> soundTagsRefs<T extends Object>(
    Expression<T> Function($$SoundTagsTableAnnotationComposer a) f,
  ) {
    final $$SoundTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.soundTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> soundAutoTagsRefs<T extends Object>(
    Expression<T> Function($$SoundAutoTagsTableAnnotationComposer a) f,
  ) {
    final $$SoundAutoTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundAutoTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundAutoTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.soundAutoTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tagAliasesRefs<T extends Object>(
    Expression<T> Function($$TagAliasesTableAnnotationComposer a) f,
  ) {
    final $$TagAliasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tagAliases,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagAliasesTableAnnotationComposer(
            $db: $db,
            $table: $db.tagAliases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagItemsTable,
          TagItem,
          $$TagItemsTableFilterComposer,
          $$TagItemsTableOrderingComposer,
          $$TagItemsTableAnnotationComposer,
          $$TagItemsTableCreateCompanionBuilder,
          $$TagItemsTableUpdateCompanionBuilder,
          (TagItem, $$TagItemsTableReferences),
          TagItem,
          PrefetchHooks Function({
            bool categoryId,
            bool soundTagsRefs,
            bool soundAutoTagsRefs,
            bool tagAliasesRefs,
          })
        > {
  $$TagItemsTableTableManager(_$AppDatabase db, $TagItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => TagItemsCompanion(
                id: id,
                categoryId: categoryId,
                name: name,
                normalizedName: normalizedName,
                description: description,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int categoryId,
                required String name,
                required String normalizedName,
                Value<String?> description = const Value.absent(),
              }) => TagItemsCompanion.insert(
                id: id,
                categoryId: categoryId,
                name: name,
                normalizedName: normalizedName,
                description: description,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TagItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                soundTagsRefs = false,
                soundAutoTagsRefs = false,
                tagAliasesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (soundTagsRefs) db.soundTags,
                    if (soundAutoTagsRefs) db.soundAutoTags,
                    if (tagAliasesRefs) db.tagAliases,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable: $$TagItemsTableReferences
                                        ._categoryIdTable(db),
                                    referencedColumn: $$TagItemsTableReferences
                                        ._categoryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (soundTagsRefs)
                        await $_getPrefetchedData<
                          TagItem,
                          $TagItemsTable,
                          SoundTag
                        >(
                          currentTable: table,
                          referencedTable: $$TagItemsTableReferences
                              ._soundTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TagItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).soundTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.tagId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (soundAutoTagsRefs)
                        await $_getPrefetchedData<
                          TagItem,
                          $TagItemsTable,
                          SoundAutoTag
                        >(
                          currentTable: table,
                          referencedTable: $$TagItemsTableReferences
                              ._soundAutoTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TagItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).soundAutoTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.tagId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (tagAliasesRefs)
                        await $_getPrefetchedData<
                          TagItem,
                          $TagItemsTable,
                          TagAliase
                        >(
                          currentTable: table,
                          referencedTable: $$TagItemsTableReferences
                              ._tagAliasesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TagItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).tagAliasesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.tagId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TagItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagItemsTable,
      TagItem,
      $$TagItemsTableFilterComposer,
      $$TagItemsTableOrderingComposer,
      $$TagItemsTableAnnotationComposer,
      $$TagItemsTableCreateCompanionBuilder,
      $$TagItemsTableUpdateCompanionBuilder,
      (TagItem, $$TagItemsTableReferences),
      TagItem,
      PrefetchHooks Function({
        bool categoryId,
        bool soundTagsRefs,
        bool soundAutoTagsRefs,
        bool tagAliasesRefs,
      })
    >;
typedef $$SoundTagsTableCreateCompanionBuilder =
    SoundTagsCompanion Function({
      required int soundId,
      required int tagId,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });
typedef $$SoundTagsTableUpdateCompanionBuilder =
    SoundTagsCompanion Function({
      Value<int> soundId,
      Value<int> tagId,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

final class $$SoundTagsTableReferences
    extends BaseReferences<_$AppDatabase, $SoundTagsTable, SoundTag> {
  $$SoundTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SoundsTable _soundIdTable(_$AppDatabase db) => db.sounds.createAlias(
    $_aliasNameGenerator(db.soundTags.soundId, db.sounds.id),
  );

  $$SoundsTableProcessedTableManager get soundId {
    final $_column = $_itemColumn<int>('sound_id')!;

    final manager = $$SoundsTableTableManager(
      $_db,
      $_db.sounds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_soundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagItemsTable _tagIdTable(_$AppDatabase db) => db.tagItems
      .createAlias($_aliasNameGenerator(db.soundTags.tagId, db.tagItems.id));

  $$TagItemsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $$TagItemsTableTableManager(
      $_db,
      $_db.tagItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SoundTagsTableFilterComposer
    extends Composer<_$AppDatabase, $SoundTagsTable> {
  $$SoundTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SoundsTableFilterComposer get soundId {
    final $$SoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableFilterComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagItemsTableFilterComposer get tagId {
    final $$TagItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableFilterComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $SoundTagsTable> {
  $$SoundTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SoundsTableOrderingComposer get soundId {
    final $$SoundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableOrderingComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagItemsTableOrderingComposer get tagId {
    final $$TagItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableOrderingComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SoundTagsTable> {
  $$SoundTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$SoundsTableAnnotationComposer get soundId {
    final $$SoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagItemsTableAnnotationComposer get tagId {
    final $$TagItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SoundTagsTable,
          SoundTag,
          $$SoundTagsTableFilterComposer,
          $$SoundTagsTableOrderingComposer,
          $$SoundTagsTableAnnotationComposer,
          $$SoundTagsTableCreateCompanionBuilder,
          $$SoundTagsTableUpdateCompanionBuilder,
          (SoundTag, $$SoundTagsTableReferences),
          SoundTag,
          PrefetchHooks Function({bool soundId, bool tagId})
        > {
  $$SoundTagsTableTableManager(_$AppDatabase db, $SoundTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoundTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoundTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoundTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> soundId = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SoundTagsCompanion(
                soundId: soundId,
                tagId: tagId,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int soundId,
                required int tagId,
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SoundTagsCompanion.insert(
                soundId: soundId,
                tagId: tagId,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SoundTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({soundId = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (soundId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.soundId,
                                referencedTable: $$SoundTagsTableReferences
                                    ._soundIdTable(db),
                                referencedColumn: $$SoundTagsTableReferences
                                    ._soundIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $$SoundTagsTableReferences
                                    ._tagIdTable(db),
                                referencedColumn: $$SoundTagsTableReferences
                                    ._tagIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SoundTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SoundTagsTable,
      SoundTag,
      $$SoundTagsTableFilterComposer,
      $$SoundTagsTableOrderingComposer,
      $$SoundTagsTableAnnotationComposer,
      $$SoundTagsTableCreateCompanionBuilder,
      $$SoundTagsTableUpdateCompanionBuilder,
      (SoundTag, $$SoundTagsTableReferences),
      SoundTag,
      PrefetchHooks Function({bool soundId, bool tagId})
    >;
typedef $$SoundAutoTagsTableCreateCompanionBuilder =
    SoundAutoTagsCompanion Function({
      required int soundId,
      required int tagId,
      required double score,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$SoundAutoTagsTableUpdateCompanionBuilder =
    SoundAutoTagsCompanion Function({
      Value<int> soundId,
      Value<int> tagId,
      Value<double> score,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$SoundAutoTagsTableReferences
    extends BaseReferences<_$AppDatabase, $SoundAutoTagsTable, SoundAutoTag> {
  $$SoundAutoTagsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SoundsTable _soundIdTable(_$AppDatabase db) => db.sounds.createAlias(
    $_aliasNameGenerator(db.soundAutoTags.soundId, db.sounds.id),
  );

  $$SoundsTableProcessedTableManager get soundId {
    final $_column = $_itemColumn<int>('sound_id')!;

    final manager = $$SoundsTableTableManager(
      $_db,
      $_db.sounds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_soundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagItemsTable _tagIdTable(_$AppDatabase db) =>
      db.tagItems.createAlias(
        $_aliasNameGenerator(db.soundAutoTags.tagId, db.tagItems.id),
      );

  $$TagItemsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $$TagItemsTableTableManager(
      $_db,
      $_db.tagItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SoundAutoTagsTableFilterComposer
    extends Composer<_$AppDatabase, $SoundAutoTagsTable> {
  $$SoundAutoTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SoundsTableFilterComposer get soundId {
    final $$SoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableFilterComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagItemsTableFilterComposer get tagId {
    final $$TagItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableFilterComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundAutoTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $SoundAutoTagsTable> {
  $$SoundAutoTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SoundsTableOrderingComposer get soundId {
    final $$SoundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableOrderingComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagItemsTableOrderingComposer get tagId {
    final $$TagItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableOrderingComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundAutoTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SoundAutoTagsTable> {
  $$SoundAutoTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SoundsTableAnnotationComposer get soundId {
    final $$SoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagItemsTableAnnotationComposer get tagId {
    final $$TagItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundAutoTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SoundAutoTagsTable,
          SoundAutoTag,
          $$SoundAutoTagsTableFilterComposer,
          $$SoundAutoTagsTableOrderingComposer,
          $$SoundAutoTagsTableAnnotationComposer,
          $$SoundAutoTagsTableCreateCompanionBuilder,
          $$SoundAutoTagsTableUpdateCompanionBuilder,
          (SoundAutoTag, $$SoundAutoTagsTableReferences),
          SoundAutoTag,
          PrefetchHooks Function({bool soundId, bool tagId})
        > {
  $$SoundAutoTagsTableTableManager(_$AppDatabase db, $SoundAutoTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoundAutoTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoundAutoTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoundAutoTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> soundId = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SoundAutoTagsCompanion(
                soundId: soundId,
                tagId: tagId,
                score: score,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int soundId,
                required int tagId,
                required double score,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SoundAutoTagsCompanion.insert(
                soundId: soundId,
                tagId: tagId,
                score: score,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SoundAutoTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({soundId = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (soundId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.soundId,
                                referencedTable: $$SoundAutoTagsTableReferences
                                    ._soundIdTable(db),
                                referencedColumn: $$SoundAutoTagsTableReferences
                                    ._soundIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $$SoundAutoTagsTableReferences
                                    ._tagIdTable(db),
                                referencedColumn: $$SoundAutoTagsTableReferences
                                    ._tagIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SoundAutoTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SoundAutoTagsTable,
      SoundAutoTag,
      $$SoundAutoTagsTableFilterComposer,
      $$SoundAutoTagsTableOrderingComposer,
      $$SoundAutoTagsTableAnnotationComposer,
      $$SoundAutoTagsTableCreateCompanionBuilder,
      $$SoundAutoTagsTableUpdateCompanionBuilder,
      (SoundAutoTag, $$SoundAutoTagsTableReferences),
      SoundAutoTag,
      PrefetchHooks Function({bool soundId, bool tagId})
    >;
typedef $$TagAliasesTableCreateCompanionBuilder =
    TagAliasesCompanion Function({
      Value<int> id,
      required int tagId,
      required String alias,
      required String normalizedAlias,
    });
typedef $$TagAliasesTableUpdateCompanionBuilder =
    TagAliasesCompanion Function({
      Value<int> id,
      Value<int> tagId,
      Value<String> alias,
      Value<String> normalizedAlias,
    });

final class $$TagAliasesTableReferences
    extends BaseReferences<_$AppDatabase, $TagAliasesTable, TagAliase> {
  $$TagAliasesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TagItemsTable _tagIdTable(_$AppDatabase db) => db.tagItems
      .createAlias($_aliasNameGenerator(db.tagAliases.tagId, db.tagItems.id));

  $$TagItemsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $$TagItemsTableTableManager(
      $_db,
      $_db.tagItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TagAliasesTableFilterComposer
    extends Composer<_$AppDatabase, $TagAliasesTable> {
  $$TagAliasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedAlias => $composableBuilder(
    column: $table.normalizedAlias,
    builder: (column) => ColumnFilters(column),
  );

  $$TagItemsTableFilterComposer get tagId {
    final $$TagItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableFilterComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagAliasesTableOrderingComposer
    extends Composer<_$AppDatabase, $TagAliasesTable> {
  $$TagAliasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedAlias => $composableBuilder(
    column: $table.normalizedAlias,
    builder: (column) => ColumnOrderings(column),
  );

  $$TagItemsTableOrderingComposer get tagId {
    final $$TagItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableOrderingComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagAliasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagAliasesTable> {
  $$TagAliasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  GeneratedColumn<String> get normalizedAlias => $composableBuilder(
    column: $table.normalizedAlias,
    builder: (column) => column,
  );

  $$TagItemsTableAnnotationComposer get tagId {
    final $$TagItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.tagItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagAliasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagAliasesTable,
          TagAliase,
          $$TagAliasesTableFilterComposer,
          $$TagAliasesTableOrderingComposer,
          $$TagAliasesTableAnnotationComposer,
          $$TagAliasesTableCreateCompanionBuilder,
          $$TagAliasesTableUpdateCompanionBuilder,
          (TagAliase, $$TagAliasesTableReferences),
          TagAliase,
          PrefetchHooks Function({bool tagId})
        > {
  $$TagAliasesTableTableManager(_$AppDatabase db, $TagAliasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagAliasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagAliasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagAliasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<String> alias = const Value.absent(),
                Value<String> normalizedAlias = const Value.absent(),
              }) => TagAliasesCompanion(
                id: id,
                tagId: tagId,
                alias: alias,
                normalizedAlias: normalizedAlias,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int tagId,
                required String alias,
                required String normalizedAlias,
              }) => TagAliasesCompanion.insert(
                id: id,
                tagId: tagId,
                alias: alias,
                normalizedAlias: normalizedAlias,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TagAliasesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $$TagAliasesTableReferences
                                    ._tagIdTable(db),
                                referencedColumn: $$TagAliasesTableReferences
                                    ._tagIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TagAliasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagAliasesTable,
      TagAliase,
      $$TagAliasesTableFilterComposer,
      $$TagAliasesTableOrderingComposer,
      $$TagAliasesTableAnnotationComposer,
      $$TagAliasesTableCreateCompanionBuilder,
      $$TagAliasesTableUpdateCompanionBuilder,
      (TagAliase, $$TagAliasesTableReferences),
      TagAliase,
      PrefetchHooks Function({bool tagId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LibrariesTableTableManager get libraries =>
      $$LibrariesTableTableManager(_db, _db.libraries);
  $$LibraryFoldersTableTableManager get libraryFolders =>
      $$LibraryFoldersTableTableManager(_db, _db.libraryFolders);
  $$FolderMembershipsTableTableManager get folderMemberships =>
      $$FolderMembershipsTableTableManager(_db, _db.folderMemberships);
  $$SoundsTableTableManager get sounds =>
      $$SoundsTableTableManager(_db, _db.sounds);
  $$SoundBoardsTableTableManager get soundBoards =>
      $$SoundBoardsTableTableManager(_db, _db.soundBoards);
  $$WatchedPathsTableTableManager get watchedPaths =>
      $$WatchedPathsTableTableManager(_db, _db.watchedPaths);
  $$PadsTableTableManager get pads => $$PadsTableTableManager(_db, _db.pads);
  $$PadSoundsTableTableManager get padSounds =>
      $$PadSoundsTableTableManager(_db, _db.padSounds);
  $$SavedMultipadsTableTableManager get savedMultipads =>
      $$SavedMultipadsTableTableManager(_db, _db.savedMultipads);
  $$SavedMultipadSoundsTableTableManager get savedMultipadSounds =>
      $$SavedMultipadSoundsTableTableManager(_db, _db.savedMultipadSounds);
  $$SavedMultipadTombstonesTableTableManager get savedMultipadTombstones =>
      $$SavedMultipadTombstonesTableTableManager(
        _db,
        _db.savedMultipadTombstones,
      );
  $$TagCategoriesTableTableManager get tagCategories =>
      $$TagCategoriesTableTableManager(_db, _db.tagCategories);
  $$TagItemsTableTableManager get tagItems =>
      $$TagItemsTableTableManager(_db, _db.tagItems);
  $$SoundTagsTableTableManager get soundTags =>
      $$SoundTagsTableTableManager(_db, _db.soundTags);
  $$SoundAutoTagsTableTableManager get soundAutoTags =>
      $$SoundAutoTagsTableTableManager(_db, _db.soundAutoTags);
  $$TagAliasesTableTableManager get tagAliases =>
      $$TagAliasesTableTableManager(_db, _db.tagAliases);
}
