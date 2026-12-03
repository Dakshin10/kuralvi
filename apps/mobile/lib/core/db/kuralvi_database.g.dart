// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kuralvi_database.dart';

// ignore_for_file: type=lint
class $GroupsTable extends Groups with TableInfo<$GroupsTable, GroupData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _villageMeta = const VerificationMeta(
    'village',
  );
  @override
  late final GeneratedColumn<String> village = GeneratedColumn<String>(
    'village',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _districtMeta = const VerificationMeta(
    'district',
  );
  @override
  late final GeneratedColumn<String> district = GeneratedColumn<String>(
    'district',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ta'),
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Asia/Kolkata'),
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _upiVpaMaskedMeta = const VerificationMeta(
    'upiVpaMasked',
  );
  @override
  late final GeneratedColumn<String> upiVpaMasked = GeneratedColumn<String>(
    'upi_vpa_masked',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    village,
    district,
    state,
    language,
    timezone,
    settingsJson,
    upiVpaMasked,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<GroupData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('village')) {
      context.handle(
        _villageMeta,
        village.isAcceptableOrUnknown(data['village']!, _villageMeta),
      );
    } else if (isInserting) {
      context.missing(_villageMeta);
    }
    if (data.containsKey('district')) {
      context.handle(
        _districtMeta,
        district.isAcceptableOrUnknown(data['district']!, _districtMeta),
      );
    } else if (isInserting) {
      context.missing(_districtMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingsJsonMeta);
    }
    if (data.containsKey('upi_vpa_masked')) {
      context.handle(
        _upiVpaMaskedMeta,
        upiVpaMasked.isAcceptableOrUnknown(
          data['upi_vpa_masked']!,
          _upiVpaMaskedMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GroupData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GroupData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      village: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}village'],
      )!,
      district: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}district'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      )!,
      upiVpaMasked: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upi_vpa_masked'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $GroupsTable createAlias(String alias) {
    return $GroupsTable(attachedDatabase, alias);
  }
}

class GroupData extends DataClass implements Insertable<GroupData> {
  final String id;
  final String name;
  final String village;
  final String district;
  final String state;
  final String language;
  final String timezone;
  final String settingsJson;
  final String? upiVpaMasked;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const GroupData({
    required this.id,
    required this.name,
    required this.village,
    required this.district,
    required this.state,
    required this.language,
    required this.timezone,
    required this.settingsJson,
    this.upiVpaMasked,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['village'] = Variable<String>(village);
    map['district'] = Variable<String>(district);
    map['state'] = Variable<String>(state);
    map['language'] = Variable<String>(language);
    map['timezone'] = Variable<String>(timezone);
    map['settings_json'] = Variable<String>(settingsJson);
    if (!nullToAbsent || upiVpaMasked != null) {
      map['upi_vpa_masked'] = Variable<String>(upiVpaMasked);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  GroupsCompanion toCompanion(bool nullToAbsent) {
    return GroupsCompanion(
      id: Value(id),
      name: Value(name),
      village: Value(village),
      district: Value(district),
      state: Value(state),
      language: Value(language),
      timezone: Value(timezone),
      settingsJson: Value(settingsJson),
      upiVpaMasked: upiVpaMasked == null && nullToAbsent
          ? const Value.absent()
          : Value(upiVpaMasked),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory GroupData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GroupData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      village: serializer.fromJson<String>(json['village']),
      district: serializer.fromJson<String>(json['district']),
      state: serializer.fromJson<String>(json['state']),
      language: serializer.fromJson<String>(json['language']),
      timezone: serializer.fromJson<String>(json['timezone']),
      settingsJson: serializer.fromJson<String>(json['settingsJson']),
      upiVpaMasked: serializer.fromJson<String?>(json['upiVpaMasked']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'village': serializer.toJson<String>(village),
      'district': serializer.toJson<String>(district),
      'state': serializer.toJson<String>(state),
      'language': serializer.toJson<String>(language),
      'timezone': serializer.toJson<String>(timezone),
      'settingsJson': serializer.toJson<String>(settingsJson),
      'upiVpaMasked': serializer.toJson<String?>(upiVpaMasked),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  GroupData copyWith({
    String? id,
    String? name,
    String? village,
    String? district,
    String? state,
    String? language,
    String? timezone,
    String? settingsJson,
    Value<String?> upiVpaMasked = const Value.absent(),
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => GroupData(
    id: id ?? this.id,
    name: name ?? this.name,
    village: village ?? this.village,
    district: district ?? this.district,
    state: state ?? this.state,
    language: language ?? this.language,
    timezone: timezone ?? this.timezone,
    settingsJson: settingsJson ?? this.settingsJson,
    upiVpaMasked: upiVpaMasked.present ? upiVpaMasked.value : this.upiVpaMasked,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  GroupData copyWithCompanion(GroupsCompanion data) {
    return GroupData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      village: data.village.present ? data.village.value : this.village,
      district: data.district.present ? data.district.value : this.district,
      state: data.state.present ? data.state.value : this.state,
      language: data.language.present ? data.language.value : this.language,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
      upiVpaMasked: data.upiVpaMasked.present
          ? data.upiVpaMasked.value
          : this.upiVpaMasked,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GroupData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('village: $village, ')
          ..write('district: $district, ')
          ..write('state: $state, ')
          ..write('language: $language, ')
          ..write('timezone: $timezone, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('upiVpaMasked: $upiVpaMasked, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    village,
    district,
    state,
    language,
    timezone,
    settingsJson,
    upiVpaMasked,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GroupData &&
          other.id == this.id &&
          other.name == this.name &&
          other.village == this.village &&
          other.district == this.district &&
          other.state == this.state &&
          other.language == this.language &&
          other.timezone == this.timezone &&
          other.settingsJson == this.settingsJson &&
          other.upiVpaMasked == this.upiVpaMasked &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class GroupsCompanion extends UpdateCompanion<GroupData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> village;
  final Value<String> district;
  final Value<String> state;
  final Value<String> language;
  final Value<String> timezone;
  final Value<String> settingsJson;
  final Value<String?> upiVpaMasked;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const GroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.village = const Value.absent(),
    this.district = const Value.absent(),
    this.state = const Value.absent(),
    this.language = const Value.absent(),
    this.timezone = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.upiVpaMasked = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GroupsCompanion.insert({
    required String id,
    required String name,
    required String village,
    required String district,
    required String state,
    this.language = const Value.absent(),
    this.timezone = const Value.absent(),
    required String settingsJson,
    this.upiVpaMasked = const Value.absent(),
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       village = Value(village),
       district = Value(district),
       state = Value(state),
       settingsJson = Value(settingsJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<GroupData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? village,
    Expression<String>? district,
    Expression<String>? state,
    Expression<String>? language,
    Expression<String>? timezone,
    Expression<String>? settingsJson,
    Expression<String>? upiVpaMasked,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (village != null) 'village': village,
      if (district != null) 'district': district,
      if (state != null) 'state': state,
      if (language != null) 'language': language,
      if (timezone != null) 'timezone': timezone,
      if (settingsJson != null) 'settings_json': settingsJson,
      if (upiVpaMasked != null) 'upi_vpa_masked': upiVpaMasked,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GroupsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? village,
    Value<String>? district,
    Value<String>? state,
    Value<String>? language,
    Value<String>? timezone,
    Value<String>? settingsJson,
    Value<String?>? upiVpaMasked,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return GroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      language: language ?? this.language,
      timezone: timezone ?? this.timezone,
      settingsJson: settingsJson ?? this.settingsJson,
      upiVpaMasked: upiVpaMasked ?? this.upiVpaMasked,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (village.present) {
      map['village'] = Variable<String>(village.value);
    }
    if (district.present) {
      map['district'] = Variable<String>(district.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    if (upiVpaMasked.present) {
      map['upi_vpa_masked'] = Variable<String>(upiVpaMasked.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('village: $village, ')
          ..write('district: $district, ')
          ..write('state: $state, ')
          ..write('language: $language, ')
          ..write('timezone: $timezone, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('upiVpaMasked: $upiVpaMasked, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MembersTable extends Members with TableInfo<$MembersTable, MemberData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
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
  static const VerificationMeta _displayNameTaMeta = const VerificationMeta(
    'displayNameTa',
  );
  @override
  late final GeneratedColumn<String> displayNameTa = GeneratedColumn<String>(
    'display_name_ta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneE164Meta = const VerificationMeta(
    'phoneE164',
  );
  @override
  late final GeneratedColumn<String> phoneE164 = GeneratedColumn<String>(
    'phone_e164',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skillsJsonMeta = const VerificationMeta(
    'skillsJson',
  );
  @override
  late final GeneratedColumn<String> skillsJson = GeneratedColumn<String>(
    'skills_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyRateUnitsMeta = const VerificationMeta(
    'dailyRateUnits',
  );
  @override
  late final GeneratedColumn<int> dailyRateUnits = GeneratedColumn<int>(
    'daily_rate_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _failedPinAttemptsMeta = const VerificationMeta(
    'failedPinAttempts',
  );
  @override
  late final GeneratedColumn<int> failedPinAttempts = GeneratedColumn<int>(
    'failed_pin_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lockedUntilMsMeta = const VerificationMeta(
    'lockedUntilMs',
  );
  @override
  late final GeneratedColumn<int> lockedUntilMs = GeneratedColumn<int>(
    'locked_until_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voiceNameAudioRefMeta = const VerificationMeta(
    'voiceNameAudioRef',
  );
  @override
  late final GeneratedColumn<String> voiceNameAudioRef =
      GeneratedColumn<String>(
        'voice_name_audio_ref',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    displayName,
    displayNameTa,
    phoneE164,
    role,
    skillsJson,
    dailyRateUnits,
    pinHash,
    failedPinAttempts,
    lockedUntilMs,
    voiceNameAudioRef,
    active,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemberData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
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
    if (data.containsKey('display_name_ta')) {
      context.handle(
        _displayNameTaMeta,
        displayNameTa.isAcceptableOrUnknown(
          data['display_name_ta']!,
          _displayNameTaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameTaMeta);
    }
    if (data.containsKey('phone_e164')) {
      context.handle(
        _phoneE164Meta,
        phoneE164.isAcceptableOrUnknown(data['phone_e164']!, _phoneE164Meta),
      );
    } else if (isInserting) {
      context.missing(_phoneE164Meta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('skills_json')) {
      context.handle(
        _skillsJsonMeta,
        skillsJson.isAcceptableOrUnknown(data['skills_json']!, _skillsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_skillsJsonMeta);
    }
    if (data.containsKey('daily_rate_units')) {
      context.handle(
        _dailyRateUnitsMeta,
        dailyRateUnits.isAcceptableOrUnknown(
          data['daily_rate_units']!,
          _dailyRateUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyRateUnitsMeta);
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    } else if (isInserting) {
      context.missing(_pinHashMeta);
    }
    if (data.containsKey('failed_pin_attempts')) {
      context.handle(
        _failedPinAttemptsMeta,
        failedPinAttempts.isAcceptableOrUnknown(
          data['failed_pin_attempts']!,
          _failedPinAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('locked_until_ms')) {
      context.handle(
        _lockedUntilMsMeta,
        lockedUntilMs.isAcceptableOrUnknown(
          data['locked_until_ms']!,
          _lockedUntilMsMeta,
        ),
      );
    }
    if (data.containsKey('voice_name_audio_ref')) {
      context.handle(
        _voiceNameAudioRefMeta,
        voiceNameAudioRef.isAcceptableOrUnknown(
          data['voice_name_audio_ref']!,
          _voiceNameAudioRefMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {groupId, phoneE164},
  ];
  @override
  MemberData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemberData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      displayNameTa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name_ta'],
      )!,
      phoneE164: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_e164'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      skillsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skills_json'],
      )!,
      dailyRateUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_rate_units'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      )!,
      failedPinAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failed_pin_attempts'],
      )!,
      lockedUntilMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}locked_until_ms'],
      ),
      voiceNameAudioRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_name_audio_ref'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $MembersTable createAlias(String alias) {
    return $MembersTable(attachedDatabase, alias);
  }
}

class MemberData extends DataClass implements Insertable<MemberData> {
  final String id;
  final String groupId;
  final String displayName;
  final String displayNameTa;
  final String phoneE164;
  final String role;
  final String skillsJson;
  final int dailyRateUnits;
  final String pinHash;
  final int failedPinAttempts;
  final int? lockedUntilMs;
  final String? voiceNameAudioRef;
  final bool active;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const MemberData({
    required this.id,
    required this.groupId,
    required this.displayName,
    required this.displayNameTa,
    required this.phoneE164,
    required this.role,
    required this.skillsJson,
    required this.dailyRateUnits,
    required this.pinHash,
    required this.failedPinAttempts,
    this.lockedUntilMs,
    this.voiceNameAudioRef,
    required this.active,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['display_name'] = Variable<String>(displayName);
    map['display_name_ta'] = Variable<String>(displayNameTa);
    map['phone_e164'] = Variable<String>(phoneE164);
    map['role'] = Variable<String>(role);
    map['skills_json'] = Variable<String>(skillsJson);
    map['daily_rate_units'] = Variable<int>(dailyRateUnits);
    map['pin_hash'] = Variable<String>(pinHash);
    map['failed_pin_attempts'] = Variable<int>(failedPinAttempts);
    if (!nullToAbsent || lockedUntilMs != null) {
      map['locked_until_ms'] = Variable<int>(lockedUntilMs);
    }
    if (!nullToAbsent || voiceNameAudioRef != null) {
      map['voice_name_audio_ref'] = Variable<String>(voiceNameAudioRef);
    }
    map['active'] = Variable<bool>(active);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      id: Value(id),
      groupId: Value(groupId),
      displayName: Value(displayName),
      displayNameTa: Value(displayNameTa),
      phoneE164: Value(phoneE164),
      role: Value(role),
      skillsJson: Value(skillsJson),
      dailyRateUnits: Value(dailyRateUnits),
      pinHash: Value(pinHash),
      failedPinAttempts: Value(failedPinAttempts),
      lockedUntilMs: lockedUntilMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lockedUntilMs),
      voiceNameAudioRef: voiceNameAudioRef == null && nullToAbsent
          ? const Value.absent()
          : Value(voiceNameAudioRef),
      active: Value(active),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory MemberData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemberData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      displayNameTa: serializer.fromJson<String>(json['displayNameTa']),
      phoneE164: serializer.fromJson<String>(json['phoneE164']),
      role: serializer.fromJson<String>(json['role']),
      skillsJson: serializer.fromJson<String>(json['skillsJson']),
      dailyRateUnits: serializer.fromJson<int>(json['dailyRateUnits']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      failedPinAttempts: serializer.fromJson<int>(json['failedPinAttempts']),
      lockedUntilMs: serializer.fromJson<int?>(json['lockedUntilMs']),
      voiceNameAudioRef: serializer.fromJson<String?>(
        json['voiceNameAudioRef'],
      ),
      active: serializer.fromJson<bool>(json['active']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'displayName': serializer.toJson<String>(displayName),
      'displayNameTa': serializer.toJson<String>(displayNameTa),
      'phoneE164': serializer.toJson<String>(phoneE164),
      'role': serializer.toJson<String>(role),
      'skillsJson': serializer.toJson<String>(skillsJson),
      'dailyRateUnits': serializer.toJson<int>(dailyRateUnits),
      'pinHash': serializer.toJson<String>(pinHash),
      'failedPinAttempts': serializer.toJson<int>(failedPinAttempts),
      'lockedUntilMs': serializer.toJson<int?>(lockedUntilMs),
      'voiceNameAudioRef': serializer.toJson<String?>(voiceNameAudioRef),
      'active': serializer.toJson<bool>(active),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  MemberData copyWith({
    String? id,
    String? groupId,
    String? displayName,
    String? displayNameTa,
    String? phoneE164,
    String? role,
    String? skillsJson,
    int? dailyRateUnits,
    String? pinHash,
    int? failedPinAttempts,
    Value<int?> lockedUntilMs = const Value.absent(),
    Value<String?> voiceNameAudioRef = const Value.absent(),
    bool? active,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => MemberData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    displayName: displayName ?? this.displayName,
    displayNameTa: displayNameTa ?? this.displayNameTa,
    phoneE164: phoneE164 ?? this.phoneE164,
    role: role ?? this.role,
    skillsJson: skillsJson ?? this.skillsJson,
    dailyRateUnits: dailyRateUnits ?? this.dailyRateUnits,
    pinHash: pinHash ?? this.pinHash,
    failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
    lockedUntilMs: lockedUntilMs.present
        ? lockedUntilMs.value
        : this.lockedUntilMs,
    voiceNameAudioRef: voiceNameAudioRef.present
        ? voiceNameAudioRef.value
        : this.voiceNameAudioRef,
    active: active ?? this.active,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  MemberData copyWithCompanion(MembersCompanion data) {
    return MemberData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      displayNameTa: data.displayNameTa.present
          ? data.displayNameTa.value
          : this.displayNameTa,
      phoneE164: data.phoneE164.present ? data.phoneE164.value : this.phoneE164,
      role: data.role.present ? data.role.value : this.role,
      skillsJson: data.skillsJson.present
          ? data.skillsJson.value
          : this.skillsJson,
      dailyRateUnits: data.dailyRateUnits.present
          ? data.dailyRateUnits.value
          : this.dailyRateUnits,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      failedPinAttempts: data.failedPinAttempts.present
          ? data.failedPinAttempts.value
          : this.failedPinAttempts,
      lockedUntilMs: data.lockedUntilMs.present
          ? data.lockedUntilMs.value
          : this.lockedUntilMs,
      voiceNameAudioRef: data.voiceNameAudioRef.present
          ? data.voiceNameAudioRef.value
          : this.voiceNameAudioRef,
      active: data.active.present ? data.active.value : this.active,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemberData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('displayName: $displayName, ')
          ..write('displayNameTa: $displayNameTa, ')
          ..write('phoneE164: $phoneE164, ')
          ..write('role: $role, ')
          ..write('skillsJson: $skillsJson, ')
          ..write('dailyRateUnits: $dailyRateUnits, ')
          ..write('pinHash: $pinHash, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('lockedUntilMs: $lockedUntilMs, ')
          ..write('voiceNameAudioRef: $voiceNameAudioRef, ')
          ..write('active: $active, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    displayName,
    displayNameTa,
    phoneE164,
    role,
    skillsJson,
    dailyRateUnits,
    pinHash,
    failedPinAttempts,
    lockedUntilMs,
    voiceNameAudioRef,
    active,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemberData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.displayName == this.displayName &&
          other.displayNameTa == this.displayNameTa &&
          other.phoneE164 == this.phoneE164 &&
          other.role == this.role &&
          other.skillsJson == this.skillsJson &&
          other.dailyRateUnits == this.dailyRateUnits &&
          other.pinHash == this.pinHash &&
          other.failedPinAttempts == this.failedPinAttempts &&
          other.lockedUntilMs == this.lockedUntilMs &&
          other.voiceNameAudioRef == this.voiceNameAudioRef &&
          other.active == this.active &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class MembersCompanion extends UpdateCompanion<MemberData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> displayName;
  final Value<String> displayNameTa;
  final Value<String> phoneE164;
  final Value<String> role;
  final Value<String> skillsJson;
  final Value<int> dailyRateUnits;
  final Value<String> pinHash;
  final Value<int> failedPinAttempts;
  final Value<int?> lockedUntilMs;
  final Value<String?> voiceNameAudioRef;
  final Value<bool> active;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const MembersCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.displayNameTa = const Value.absent(),
    this.phoneE164 = const Value.absent(),
    this.role = const Value.absent(),
    this.skillsJson = const Value.absent(),
    this.dailyRateUnits = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.lockedUntilMs = const Value.absent(),
    this.voiceNameAudioRef = const Value.absent(),
    this.active = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MembersCompanion.insert({
    required String id,
    required String groupId,
    required String displayName,
    required String displayNameTa,
    required String phoneE164,
    required String role,
    required String skillsJson,
    required int dailyRateUnits,
    required String pinHash,
    this.failedPinAttempts = const Value.absent(),
    this.lockedUntilMs = const Value.absent(),
    this.voiceNameAudioRef = const Value.absent(),
    this.active = const Value.absent(),
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       displayName = Value(displayName),
       displayNameTa = Value(displayNameTa),
       phoneE164 = Value(phoneE164),
       role = Value(role),
       skillsJson = Value(skillsJson),
       dailyRateUnits = Value(dailyRateUnits),
       pinHash = Value(pinHash),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<MemberData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? displayName,
    Expression<String>? displayNameTa,
    Expression<String>? phoneE164,
    Expression<String>? role,
    Expression<String>? skillsJson,
    Expression<int>? dailyRateUnits,
    Expression<String>? pinHash,
    Expression<int>? failedPinAttempts,
    Expression<int>? lockedUntilMs,
    Expression<String>? voiceNameAudioRef,
    Expression<bool>? active,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (displayName != null) 'display_name': displayName,
      if (displayNameTa != null) 'display_name_ta': displayNameTa,
      if (phoneE164 != null) 'phone_e164': phoneE164,
      if (role != null) 'role': role,
      if (skillsJson != null) 'skills_json': skillsJson,
      if (dailyRateUnits != null) 'daily_rate_units': dailyRateUnits,
      if (pinHash != null) 'pin_hash': pinHash,
      if (failedPinAttempts != null) 'failed_pin_attempts': failedPinAttempts,
      if (lockedUntilMs != null) 'locked_until_ms': lockedUntilMs,
      if (voiceNameAudioRef != null) 'voice_name_audio_ref': voiceNameAudioRef,
      if (active != null) 'active': active,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MembersCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? displayName,
    Value<String>? displayNameTa,
    Value<String>? phoneE164,
    Value<String>? role,
    Value<String>? skillsJson,
    Value<int>? dailyRateUnits,
    Value<String>? pinHash,
    Value<int>? failedPinAttempts,
    Value<int?>? lockedUntilMs,
    Value<String?>? voiceNameAudioRef,
    Value<bool>? active,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return MembersCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      displayName: displayName ?? this.displayName,
      displayNameTa: displayNameTa ?? this.displayNameTa,
      phoneE164: phoneE164 ?? this.phoneE164,
      role: role ?? this.role,
      skillsJson: skillsJson ?? this.skillsJson,
      dailyRateUnits: dailyRateUnits ?? this.dailyRateUnits,
      pinHash: pinHash ?? this.pinHash,
      failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
      lockedUntilMs: lockedUntilMs ?? this.lockedUntilMs,
      voiceNameAudioRef: voiceNameAudioRef ?? this.voiceNameAudioRef,
      active: active ?? this.active,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (displayNameTa.present) {
      map['display_name_ta'] = Variable<String>(displayNameTa.value);
    }
    if (phoneE164.present) {
      map['phone_e164'] = Variable<String>(phoneE164.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (skillsJson.present) {
      map['skills_json'] = Variable<String>(skillsJson.value);
    }
    if (dailyRateUnits.present) {
      map['daily_rate_units'] = Variable<int>(dailyRateUnits.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (failedPinAttempts.present) {
      map['failed_pin_attempts'] = Variable<int>(failedPinAttempts.value);
    }
    if (lockedUntilMs.present) {
      map['locked_until_ms'] = Variable<int>(lockedUntilMs.value);
    }
    if (voiceNameAudioRef.present) {
      map['voice_name_audio_ref'] = Variable<String>(voiceNameAudioRef.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('displayName: $displayName, ')
          ..write('displayNameTa: $displayNameTa, ')
          ..write('phoneE164: $phoneE164, ')
          ..write('role: $role, ')
          ..write('skillsJson: $skillsJson, ')
          ..write('dailyRateUnits: $dailyRateUnits, ')
          ..write('pinHash: $pinHash, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('lockedUntilMs: $lockedUntilMs, ')
          ..write('voiceNameAudioRef: $voiceNameAudioRef, ')
          ..write('active: $active, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AvailabilitiesTable extends Availabilities
    with TableInfo<$AvailabilitiesTable, AvailabilityData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AvailabilitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateFromMeta = const VerificationMeta(
    'dateFrom',
  );
  @override
  late final GeneratedColumn<String> dateFrom = GeneratedColumn<String>(
    'date_from',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateToMeta = const VerificationMeta('dateTo');
  @override
  late final GeneratedColumn<String> dateTo = GeneratedColumn<String>(
    'date_to',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonCodeMeta = const VerificationMeta(
    'reasonCode',
  );
  @override
  late final GeneratedColumn<String> reasonCode = GeneratedColumn<String>(
    'reason_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    memberId,
    dateFrom,
    dateTo,
    reasonCode,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'availabilities';
  @override
  VerificationContext validateIntegrity(
    Insertable<AvailabilityData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('date_from')) {
      context.handle(
        _dateFromMeta,
        dateFrom.isAcceptableOrUnknown(data['date_from']!, _dateFromMeta),
      );
    } else if (isInserting) {
      context.missing(_dateFromMeta);
    }
    if (data.containsKey('date_to')) {
      context.handle(
        _dateToMeta,
        dateTo.isAcceptableOrUnknown(data['date_to']!, _dateToMeta),
      );
    } else if (isInserting) {
      context.missing(_dateToMeta);
    }
    if (data.containsKey('reason_code')) {
      context.handle(
        _reasonCodeMeta,
        reasonCode.isAcceptableOrUnknown(data['reason_code']!, _reasonCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonCodeMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AvailabilityData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AvailabilityData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      dateFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_from'],
      )!,
      dateTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_to'],
      )!,
      reasonCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_code'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $AvailabilitiesTable createAlias(String alias) {
    return $AvailabilitiesTable(attachedDatabase, alias);
  }
}

class AvailabilityData extends DataClass
    implements Insertable<AvailabilityData> {
  final String id;
  final String groupId;
  final String memberId;
  final String dateFrom;
  final String dateTo;
  final String reasonCode;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const AvailabilityData({
    required this.id,
    required this.groupId,
    required this.memberId,
    required this.dateFrom,
    required this.dateTo,
    required this.reasonCode,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['member_id'] = Variable<String>(memberId);
    map['date_from'] = Variable<String>(dateFrom);
    map['date_to'] = Variable<String>(dateTo);
    map['reason_code'] = Variable<String>(reasonCode);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  AvailabilitiesCompanion toCompanion(bool nullToAbsent) {
    return AvailabilitiesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      memberId: Value(memberId),
      dateFrom: Value(dateFrom),
      dateTo: Value(dateTo),
      reasonCode: Value(reasonCode),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory AvailabilityData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AvailabilityData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      dateFrom: serializer.fromJson<String>(json['dateFrom']),
      dateTo: serializer.fromJson<String>(json['dateTo']),
      reasonCode: serializer.fromJson<String>(json['reasonCode']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'memberId': serializer.toJson<String>(memberId),
      'dateFrom': serializer.toJson<String>(dateFrom),
      'dateTo': serializer.toJson<String>(dateTo),
      'reasonCode': serializer.toJson<String>(reasonCode),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  AvailabilityData copyWith({
    String? id,
    String? groupId,
    String? memberId,
    String? dateFrom,
    String? dateTo,
    String? reasonCode,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => AvailabilityData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    memberId: memberId ?? this.memberId,
    dateFrom: dateFrom ?? this.dateFrom,
    dateTo: dateTo ?? this.dateTo,
    reasonCode: reasonCode ?? this.reasonCode,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  AvailabilityData copyWithCompanion(AvailabilitiesCompanion data) {
    return AvailabilityData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      dateFrom: data.dateFrom.present ? data.dateFrom.value : this.dateFrom,
      dateTo: data.dateTo.present ? data.dateTo.value : this.dateTo,
      reasonCode: data.reasonCode.present
          ? data.reasonCode.value
          : this.reasonCode,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AvailabilityData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('memberId: $memberId, ')
          ..write('dateFrom: $dateFrom, ')
          ..write('dateTo: $dateTo, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    memberId,
    dateFrom,
    dateTo,
    reasonCode,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AvailabilityData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.memberId == this.memberId &&
          other.dateFrom == this.dateFrom &&
          other.dateTo == this.dateTo &&
          other.reasonCode == this.reasonCode &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class AvailabilitiesCompanion extends UpdateCompanion<AvailabilityData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> memberId;
  final Value<String> dateFrom;
  final Value<String> dateTo;
  final Value<String> reasonCode;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const AvailabilitiesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.dateFrom = const Value.absent(),
    this.dateTo = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AvailabilitiesCompanion.insert({
    required String id,
    required String groupId,
    required String memberId,
    required String dateFrom,
    required String dateTo,
    required String reasonCode,
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       memberId = Value(memberId),
       dateFrom = Value(dateFrom),
       dateTo = Value(dateTo),
       reasonCode = Value(reasonCode),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<AvailabilityData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? memberId,
    Expression<String>? dateFrom,
    Expression<String>? dateTo,
    Expression<String>? reasonCode,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (memberId != null) 'member_id': memberId,
      if (dateFrom != null) 'date_from': dateFrom,
      if (dateTo != null) 'date_to': dateTo,
      if (reasonCode != null) 'reason_code': reasonCode,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AvailabilitiesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? memberId,
    Value<String>? dateFrom,
    Value<String>? dateTo,
    Value<String>? reasonCode,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return AvailabilitiesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      memberId: memberId ?? this.memberId,
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      reasonCode: reasonCode ?? this.reasonCode,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (dateFrom.present) {
      map['date_from'] = Variable<String>(dateFrom.value);
    }
    if (dateTo.present) {
      map['date_to'] = Variable<String>(dateTo.value);
    }
    if (reasonCode.present) {
      map['reason_code'] = Variable<String>(reasonCode.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AvailabilitiesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('memberId: $memberId, ')
          ..write('dateFrom: $dateFrom, ')
          ..write('dateTo: $dateTo, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsentsTable extends Consents
    with TableInfo<$ConsentsTable, ConsentData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purposeMeta = const VerificationMeta(
    'purpose',
  );
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grantedMeta = const VerificationMeta(
    'granted',
  );
  @override
  late final GeneratedColumn<bool> granted = GeneratedColumn<bool>(
    'granted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("granted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _witnessProfileIdMeta = const VerificationMeta(
    'witnessProfileId',
  );
  @override
  late final GeneratedColumn<String> witnessProfileId = GeneratedColumn<String>(
    'witness_profile_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transcriptHashMeta = const VerificationMeta(
    'transcriptHash',
  );
  @override
  late final GeneratedColumn<String> transcriptHash = GeneratedColumn<String>(
    'transcript_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grantedAtMeta = const VerificationMeta(
    'grantedAt',
  );
  @override
  late final GeneratedColumn<int> grantedAt = GeneratedColumn<int>(
    'granted_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revokedAtMeta = const VerificationMeta(
    'revokedAt',
  );
  @override
  late final GeneratedColumn<int> revokedAt = GeneratedColumn<int>(
    'revoked_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    memberId,
    purpose,
    granted,
    method,
    witnessProfileId,
    transcriptHash,
    grantedAt,
    revokedAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consents';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsentData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    } else if (isInserting) {
      context.missing(_purposeMeta);
    }
    if (data.containsKey('granted')) {
      context.handle(
        _grantedMeta,
        granted.isAcceptableOrUnknown(data['granted']!, _grantedMeta),
      );
    } else if (isInserting) {
      context.missing(_grantedMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('witness_profile_id')) {
      context.handle(
        _witnessProfileIdMeta,
        witnessProfileId.isAcceptableOrUnknown(
          data['witness_profile_id']!,
          _witnessProfileIdMeta,
        ),
      );
    }
    if (data.containsKey('transcript_hash')) {
      context.handle(
        _transcriptHashMeta,
        transcriptHash.isAcceptableOrUnknown(
          data['transcript_hash']!,
          _transcriptHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transcriptHashMeta);
    }
    if (data.containsKey('granted_at')) {
      context.handle(
        _grantedAtMeta,
        grantedAt.isAcceptableOrUnknown(data['granted_at']!, _grantedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_grantedAtMeta);
    }
    if (data.containsKey('revoked_at')) {
      context.handle(
        _revokedAtMeta,
        revokedAt.isAcceptableOrUnknown(data['revoked_at']!, _revokedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConsentData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      purpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose'],
      )!,
      granted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}granted'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      witnessProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}witness_profile_id'],
      ),
      transcriptHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript_hash'],
      )!,
      grantedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}granted_at'],
      )!,
      revokedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revoked_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $ConsentsTable createAlias(String alias) {
    return $ConsentsTable(attachedDatabase, alias);
  }
}

class ConsentData extends DataClass implements Insertable<ConsentData> {
  final String id;
  final String groupId;
  final String memberId;
  final String purpose;
  final bool granted;
  final String method;
  final String? witnessProfileId;
  final String transcriptHash;
  final int grantedAt;
  final int? revokedAt;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const ConsentData({
    required this.id,
    required this.groupId,
    required this.memberId,
    required this.purpose,
    required this.granted,
    required this.method,
    this.witnessProfileId,
    required this.transcriptHash,
    required this.grantedAt,
    this.revokedAt,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['member_id'] = Variable<String>(memberId);
    map['purpose'] = Variable<String>(purpose);
    map['granted'] = Variable<bool>(granted);
    map['method'] = Variable<String>(method);
    if (!nullToAbsent || witnessProfileId != null) {
      map['witness_profile_id'] = Variable<String>(witnessProfileId);
    }
    map['transcript_hash'] = Variable<String>(transcriptHash);
    map['granted_at'] = Variable<int>(grantedAt);
    if (!nullToAbsent || revokedAt != null) {
      map['revoked_at'] = Variable<int>(revokedAt);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  ConsentsCompanion toCompanion(bool nullToAbsent) {
    return ConsentsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      memberId: Value(memberId),
      purpose: Value(purpose),
      granted: Value(granted),
      method: Value(method),
      witnessProfileId: witnessProfileId == null && nullToAbsent
          ? const Value.absent()
          : Value(witnessProfileId),
      transcriptHash: Value(transcriptHash),
      grantedAt: Value(grantedAt),
      revokedAt: revokedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(revokedAt),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory ConsentData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      purpose: serializer.fromJson<String>(json['purpose']),
      granted: serializer.fromJson<bool>(json['granted']),
      method: serializer.fromJson<String>(json['method']),
      witnessProfileId: serializer.fromJson<String?>(json['witnessProfileId']),
      transcriptHash: serializer.fromJson<String>(json['transcriptHash']),
      grantedAt: serializer.fromJson<int>(json['grantedAt']),
      revokedAt: serializer.fromJson<int?>(json['revokedAt']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'memberId': serializer.toJson<String>(memberId),
      'purpose': serializer.toJson<String>(purpose),
      'granted': serializer.toJson<bool>(granted),
      'method': serializer.toJson<String>(method),
      'witnessProfileId': serializer.toJson<String?>(witnessProfileId),
      'transcriptHash': serializer.toJson<String>(transcriptHash),
      'grantedAt': serializer.toJson<int>(grantedAt),
      'revokedAt': serializer.toJson<int?>(revokedAt),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  ConsentData copyWith({
    String? id,
    String? groupId,
    String? memberId,
    String? purpose,
    bool? granted,
    String? method,
    Value<String?> witnessProfileId = const Value.absent(),
    String? transcriptHash,
    int? grantedAt,
    Value<int?> revokedAt = const Value.absent(),
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => ConsentData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    memberId: memberId ?? this.memberId,
    purpose: purpose ?? this.purpose,
    granted: granted ?? this.granted,
    method: method ?? this.method,
    witnessProfileId: witnessProfileId.present
        ? witnessProfileId.value
        : this.witnessProfileId,
    transcriptHash: transcriptHash ?? this.transcriptHash,
    grantedAt: grantedAt ?? this.grantedAt,
    revokedAt: revokedAt.present ? revokedAt.value : this.revokedAt,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  ConsentData copyWithCompanion(ConsentsCompanion data) {
    return ConsentData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      granted: data.granted.present ? data.granted.value : this.granted,
      method: data.method.present ? data.method.value : this.method,
      witnessProfileId: data.witnessProfileId.present
          ? data.witnessProfileId.value
          : this.witnessProfileId,
      transcriptHash: data.transcriptHash.present
          ? data.transcriptHash.value
          : this.transcriptHash,
      grantedAt: data.grantedAt.present ? data.grantedAt.value : this.grantedAt,
      revokedAt: data.revokedAt.present ? data.revokedAt.value : this.revokedAt,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('memberId: $memberId, ')
          ..write('purpose: $purpose, ')
          ..write('granted: $granted, ')
          ..write('method: $method, ')
          ..write('witnessProfileId: $witnessProfileId, ')
          ..write('transcriptHash: $transcriptHash, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    memberId,
    purpose,
    granted,
    method,
    witnessProfileId,
    transcriptHash,
    grantedAt,
    revokedAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.memberId == this.memberId &&
          other.purpose == this.purpose &&
          other.granted == this.granted &&
          other.method == this.method &&
          other.witnessProfileId == this.witnessProfileId &&
          other.transcriptHash == this.transcriptHash &&
          other.grantedAt == this.grantedAt &&
          other.revokedAt == this.revokedAt &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class ConsentsCompanion extends UpdateCompanion<ConsentData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> memberId;
  final Value<String> purpose;
  final Value<bool> granted;
  final Value<String> method;
  final Value<String?> witnessProfileId;
  final Value<String> transcriptHash;
  final Value<int> grantedAt;
  final Value<int?> revokedAt;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const ConsentsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.purpose = const Value.absent(),
    this.granted = const Value.absent(),
    this.method = const Value.absent(),
    this.witnessProfileId = const Value.absent(),
    this.transcriptHash = const Value.absent(),
    this.grantedAt = const Value.absent(),
    this.revokedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentsCompanion.insert({
    required String id,
    required String groupId,
    required String memberId,
    required String purpose,
    required bool granted,
    required String method,
    this.witnessProfileId = const Value.absent(),
    required String transcriptHash,
    required int grantedAt,
    this.revokedAt = const Value.absent(),
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       memberId = Value(memberId),
       purpose = Value(purpose),
       granted = Value(granted),
       method = Value(method),
       transcriptHash = Value(transcriptHash),
       grantedAt = Value(grantedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<ConsentData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? memberId,
    Expression<String>? purpose,
    Expression<bool>? granted,
    Expression<String>? method,
    Expression<String>? witnessProfileId,
    Expression<String>? transcriptHash,
    Expression<int>? grantedAt,
    Expression<int>? revokedAt,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (memberId != null) 'member_id': memberId,
      if (purpose != null) 'purpose': purpose,
      if (granted != null) 'granted': granted,
      if (method != null) 'method': method,
      if (witnessProfileId != null) 'witness_profile_id': witnessProfileId,
      if (transcriptHash != null) 'transcript_hash': transcriptHash,
      if (grantedAt != null) 'granted_at': grantedAt,
      if (revokedAt != null) 'revoked_at': revokedAt,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? memberId,
    Value<String>? purpose,
    Value<bool>? granted,
    Value<String>? method,
    Value<String?>? witnessProfileId,
    Value<String>? transcriptHash,
    Value<int>? grantedAt,
    Value<int?>? revokedAt,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return ConsentsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      memberId: memberId ?? this.memberId,
      purpose: purpose ?? this.purpose,
      granted: granted ?? this.granted,
      method: method ?? this.method,
      witnessProfileId: witnessProfileId ?? this.witnessProfileId,
      transcriptHash: transcriptHash ?? this.transcriptHash,
      grantedAt: grantedAt ?? this.grantedAt,
      revokedAt: revokedAt ?? this.revokedAt,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (granted.present) {
      map['granted'] = Variable<bool>(granted.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (witnessProfileId.present) {
      map['witness_profile_id'] = Variable<String>(witnessProfileId.value);
    }
    if (transcriptHash.present) {
      map['transcript_hash'] = Variable<String>(transcriptHash.value);
    }
    if (grantedAt.present) {
      map['granted_at'] = Variable<int>(grantedAt.value);
    }
    if (revokedAt.present) {
      map['revoked_at'] = Variable<int>(revokedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('memberId: $memberId, ')
          ..write('purpose: $purpose, ')
          ..write('granted: $granted, ')
          ..write('method: $method, ')
          ..write('witnessProfileId: $witnessProfileId, ')
          ..write('transcriptHash: $transcriptHash, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrdersTable extends Orders with TableInfo<$OrdersTable, OrderData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productNameTaMeta = const VerificationMeta(
    'productNameTa',
  );
  @override
  late final GeneratedColumn<String> productNameTa = GeneratedColumn<String>(
    'product_name_ta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderValuePaiseMeta = const VerificationMeta(
    'orderValuePaise',
  );
  @override
  late final GeneratedColumn<int> orderValuePaise = GeneratedColumn<int>(
    'order_value_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratePaisePerUnitMeta = const VerificationMeta(
    'ratePaisePerUnit',
  );
  @override
  late final GeneratedColumn<int> ratePaisePerUnit = GeneratedColumn<int>(
    'rate_paise_per_unit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _buyerNameMeta = const VerificationMeta(
    'buyerName',
  );
  @override
  late final GeneratedColumn<String> buyerName = GeneratedColumn<String>(
    'buyer_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _buyerPhoneMeta = const VerificationMeta(
    'buyerPhone',
  );
  @override
  late final GeneratedColumn<String> buyerPhone = GeneratedColumn<String>(
    'buyer_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deadlineMeta = const VerificationMeta(
    'deadline',
  );
  @override
  late final GeneratedColumn<String> deadline = GeneratedColumn<String>(
    'deadline',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intakeChannelMeta = const VerificationMeta(
    'intakeChannel',
  );
  @override
  late final GeneratedColumn<String> intakeChannel = GeneratedColumn<String>(
    'intake_channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intakeTranscriptMeta = const VerificationMeta(
    'intakeTranscript',
  );
  @override
  late final GeneratedColumn<String> intakeTranscript = GeneratedColumn<String>(
    'intake_transcript',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intakeConfidenceBpsMeta =
      const VerificationMeta('intakeConfidenceBps');
  @override
  late final GeneratedColumn<int> intakeConfidenceBps = GeneratedColumn<int>(
    'intake_confidence_bps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costingSnapshotJsonMeta =
      const VerificationMeta('costingSnapshotJson');
  @override
  late final GeneratedColumn<String> costingSnapshotJson =
      GeneratedColumn<String>(
        'costing_snapshot_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    productName,
    productNameTa,
    quantity,
    orderValuePaise,
    ratePaisePerUnit,
    buyerName,
    buyerPhone,
    deadline,
    status,
    intakeChannel,
    intakeTranscript,
    intakeConfidenceBps,
    costingSnapshotJson,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('product_name_ta')) {
      context.handle(
        _productNameTaMeta,
        productNameTa.isAcceptableOrUnknown(
          data['product_name_ta']!,
          _productNameTaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameTaMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('order_value_paise')) {
      context.handle(
        _orderValuePaiseMeta,
        orderValuePaise.isAcceptableOrUnknown(
          data['order_value_paise']!,
          _orderValuePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_orderValuePaiseMeta);
    }
    if (data.containsKey('rate_paise_per_unit')) {
      context.handle(
        _ratePaisePerUnitMeta,
        ratePaisePerUnit.isAcceptableOrUnknown(
          data['rate_paise_per_unit']!,
          _ratePaisePerUnitMeta,
        ),
      );
    }
    if (data.containsKey('buyer_name')) {
      context.handle(
        _buyerNameMeta,
        buyerName.isAcceptableOrUnknown(data['buyer_name']!, _buyerNameMeta),
      );
    }
    if (data.containsKey('buyer_phone')) {
      context.handle(
        _buyerPhoneMeta,
        buyerPhone.isAcceptableOrUnknown(data['buyer_phone']!, _buyerPhoneMeta),
      );
    }
    if (data.containsKey('deadline')) {
      context.handle(
        _deadlineMeta,
        deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta),
      );
    } else if (isInserting) {
      context.missing(_deadlineMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('intake_channel')) {
      context.handle(
        _intakeChannelMeta,
        intakeChannel.isAcceptableOrUnknown(
          data['intake_channel']!,
          _intakeChannelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intakeChannelMeta);
    }
    if (data.containsKey('intake_transcript')) {
      context.handle(
        _intakeTranscriptMeta,
        intakeTranscript.isAcceptableOrUnknown(
          data['intake_transcript']!,
          _intakeTranscriptMeta,
        ),
      );
    }
    if (data.containsKey('intake_confidence_bps')) {
      context.handle(
        _intakeConfidenceBpsMeta,
        intakeConfidenceBps.isAcceptableOrUnknown(
          data['intake_confidence_bps']!,
          _intakeConfidenceBpsMeta,
        ),
      );
    }
    if (data.containsKey('costing_snapshot_json')) {
      context.handle(
        _costingSnapshotJsonMeta,
        costingSnapshotJson.isAcceptableOrUnknown(
          data['costing_snapshot_json']!,
          _costingSnapshotJsonMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      productNameTa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name_ta'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      orderValuePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_value_paise'],
      )!,
      ratePaisePerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_paise_per_unit'],
      ),
      buyerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}buyer_name'],
      ),
      buyerPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}buyer_phone'],
      ),
      deadline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deadline'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      intakeChannel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intake_channel'],
      )!,
      intakeTranscript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intake_transcript'],
      ),
      intakeConfidenceBps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intake_confidence_bps'],
      ),
      costingSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}costing_snapshot_json'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $OrdersTable createAlias(String alias) {
    return $OrdersTable(attachedDatabase, alias);
  }
}

class OrderData extends DataClass implements Insertable<OrderData> {
  final String id;
  final String groupId;
  final String productName;
  final String productNameTa;
  final int quantity;
  final int orderValuePaise;
  final int? ratePaisePerUnit;
  final String? buyerName;
  final String? buyerPhone;
  final String deadline;
  final String status;
  final String intakeChannel;
  final String? intakeTranscript;
  final int? intakeConfidenceBps;
  final String? costingSnapshotJson;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const OrderData({
    required this.id,
    required this.groupId,
    required this.productName,
    required this.productNameTa,
    required this.quantity,
    required this.orderValuePaise,
    this.ratePaisePerUnit,
    this.buyerName,
    this.buyerPhone,
    required this.deadline,
    required this.status,
    required this.intakeChannel,
    this.intakeTranscript,
    this.intakeConfidenceBps,
    this.costingSnapshotJson,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['product_name'] = Variable<String>(productName);
    map['product_name_ta'] = Variable<String>(productNameTa);
    map['quantity'] = Variable<int>(quantity);
    map['order_value_paise'] = Variable<int>(orderValuePaise);
    if (!nullToAbsent || ratePaisePerUnit != null) {
      map['rate_paise_per_unit'] = Variable<int>(ratePaisePerUnit);
    }
    if (!nullToAbsent || buyerName != null) {
      map['buyer_name'] = Variable<String>(buyerName);
    }
    if (!nullToAbsent || buyerPhone != null) {
      map['buyer_phone'] = Variable<String>(buyerPhone);
    }
    map['deadline'] = Variable<String>(deadline);
    map['status'] = Variable<String>(status);
    map['intake_channel'] = Variable<String>(intakeChannel);
    if (!nullToAbsent || intakeTranscript != null) {
      map['intake_transcript'] = Variable<String>(intakeTranscript);
    }
    if (!nullToAbsent || intakeConfidenceBps != null) {
      map['intake_confidence_bps'] = Variable<int>(intakeConfidenceBps);
    }
    if (!nullToAbsent || costingSnapshotJson != null) {
      map['costing_snapshot_json'] = Variable<String>(costingSnapshotJson);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  OrdersCompanion toCompanion(bool nullToAbsent) {
    return OrdersCompanion(
      id: Value(id),
      groupId: Value(groupId),
      productName: Value(productName),
      productNameTa: Value(productNameTa),
      quantity: Value(quantity),
      orderValuePaise: Value(orderValuePaise),
      ratePaisePerUnit: ratePaisePerUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(ratePaisePerUnit),
      buyerName: buyerName == null && nullToAbsent
          ? const Value.absent()
          : Value(buyerName),
      buyerPhone: buyerPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(buyerPhone),
      deadline: Value(deadline),
      status: Value(status),
      intakeChannel: Value(intakeChannel),
      intakeTranscript: intakeTranscript == null && nullToAbsent
          ? const Value.absent()
          : Value(intakeTranscript),
      intakeConfidenceBps: intakeConfidenceBps == null && nullToAbsent
          ? const Value.absent()
          : Value(intakeConfidenceBps),
      costingSnapshotJson: costingSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(costingSnapshotJson),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory OrderData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      productName: serializer.fromJson<String>(json['productName']),
      productNameTa: serializer.fromJson<String>(json['productNameTa']),
      quantity: serializer.fromJson<int>(json['quantity']),
      orderValuePaise: serializer.fromJson<int>(json['orderValuePaise']),
      ratePaisePerUnit: serializer.fromJson<int?>(json['ratePaisePerUnit']),
      buyerName: serializer.fromJson<String?>(json['buyerName']),
      buyerPhone: serializer.fromJson<String?>(json['buyerPhone']),
      deadline: serializer.fromJson<String>(json['deadline']),
      status: serializer.fromJson<String>(json['status']),
      intakeChannel: serializer.fromJson<String>(json['intakeChannel']),
      intakeTranscript: serializer.fromJson<String?>(json['intakeTranscript']),
      intakeConfidenceBps: serializer.fromJson<int?>(
        json['intakeConfidenceBps'],
      ),
      costingSnapshotJson: serializer.fromJson<String?>(
        json['costingSnapshotJson'],
      ),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'productName': serializer.toJson<String>(productName),
      'productNameTa': serializer.toJson<String>(productNameTa),
      'quantity': serializer.toJson<int>(quantity),
      'orderValuePaise': serializer.toJson<int>(orderValuePaise),
      'ratePaisePerUnit': serializer.toJson<int?>(ratePaisePerUnit),
      'buyerName': serializer.toJson<String?>(buyerName),
      'buyerPhone': serializer.toJson<String?>(buyerPhone),
      'deadline': serializer.toJson<String>(deadline),
      'status': serializer.toJson<String>(status),
      'intakeChannel': serializer.toJson<String>(intakeChannel),
      'intakeTranscript': serializer.toJson<String?>(intakeTranscript),
      'intakeConfidenceBps': serializer.toJson<int?>(intakeConfidenceBps),
      'costingSnapshotJson': serializer.toJson<String?>(costingSnapshotJson),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  OrderData copyWith({
    String? id,
    String? groupId,
    String? productName,
    String? productNameTa,
    int? quantity,
    int? orderValuePaise,
    Value<int?> ratePaisePerUnit = const Value.absent(),
    Value<String?> buyerName = const Value.absent(),
    Value<String?> buyerPhone = const Value.absent(),
    String? deadline,
    String? status,
    String? intakeChannel,
    Value<String?> intakeTranscript = const Value.absent(),
    Value<int?> intakeConfidenceBps = const Value.absent(),
    Value<String?> costingSnapshotJson = const Value.absent(),
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => OrderData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    productName: productName ?? this.productName,
    productNameTa: productNameTa ?? this.productNameTa,
    quantity: quantity ?? this.quantity,
    orderValuePaise: orderValuePaise ?? this.orderValuePaise,
    ratePaisePerUnit: ratePaisePerUnit.present
        ? ratePaisePerUnit.value
        : this.ratePaisePerUnit,
    buyerName: buyerName.present ? buyerName.value : this.buyerName,
    buyerPhone: buyerPhone.present ? buyerPhone.value : this.buyerPhone,
    deadline: deadline ?? this.deadline,
    status: status ?? this.status,
    intakeChannel: intakeChannel ?? this.intakeChannel,
    intakeTranscript: intakeTranscript.present
        ? intakeTranscript.value
        : this.intakeTranscript,
    intakeConfidenceBps: intakeConfidenceBps.present
        ? intakeConfidenceBps.value
        : this.intakeConfidenceBps,
    costingSnapshotJson: costingSnapshotJson.present
        ? costingSnapshotJson.value
        : this.costingSnapshotJson,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  OrderData copyWithCompanion(OrdersCompanion data) {
    return OrderData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      productNameTa: data.productNameTa.present
          ? data.productNameTa.value
          : this.productNameTa,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      orderValuePaise: data.orderValuePaise.present
          ? data.orderValuePaise.value
          : this.orderValuePaise,
      ratePaisePerUnit: data.ratePaisePerUnit.present
          ? data.ratePaisePerUnit.value
          : this.ratePaisePerUnit,
      buyerName: data.buyerName.present ? data.buyerName.value : this.buyerName,
      buyerPhone: data.buyerPhone.present
          ? data.buyerPhone.value
          : this.buyerPhone,
      deadline: data.deadline.present ? data.deadline.value : this.deadline,
      status: data.status.present ? data.status.value : this.status,
      intakeChannel: data.intakeChannel.present
          ? data.intakeChannel.value
          : this.intakeChannel,
      intakeTranscript: data.intakeTranscript.present
          ? data.intakeTranscript.value
          : this.intakeTranscript,
      intakeConfidenceBps: data.intakeConfidenceBps.present
          ? data.intakeConfidenceBps.value
          : this.intakeConfidenceBps,
      costingSnapshotJson: data.costingSnapshotJson.present
          ? data.costingSnapshotJson.value
          : this.costingSnapshotJson,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('productName: $productName, ')
          ..write('productNameTa: $productNameTa, ')
          ..write('quantity: $quantity, ')
          ..write('orderValuePaise: $orderValuePaise, ')
          ..write('ratePaisePerUnit: $ratePaisePerUnit, ')
          ..write('buyerName: $buyerName, ')
          ..write('buyerPhone: $buyerPhone, ')
          ..write('deadline: $deadline, ')
          ..write('status: $status, ')
          ..write('intakeChannel: $intakeChannel, ')
          ..write('intakeTranscript: $intakeTranscript, ')
          ..write('intakeConfidenceBps: $intakeConfidenceBps, ')
          ..write('costingSnapshotJson: $costingSnapshotJson, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    productName,
    productNameTa,
    quantity,
    orderValuePaise,
    ratePaisePerUnit,
    buyerName,
    buyerPhone,
    deadline,
    status,
    intakeChannel,
    intakeTranscript,
    intakeConfidenceBps,
    costingSnapshotJson,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.productName == this.productName &&
          other.productNameTa == this.productNameTa &&
          other.quantity == this.quantity &&
          other.orderValuePaise == this.orderValuePaise &&
          other.ratePaisePerUnit == this.ratePaisePerUnit &&
          other.buyerName == this.buyerName &&
          other.buyerPhone == this.buyerPhone &&
          other.deadline == this.deadline &&
          other.status == this.status &&
          other.intakeChannel == this.intakeChannel &&
          other.intakeTranscript == this.intakeTranscript &&
          other.intakeConfidenceBps == this.intakeConfidenceBps &&
          other.costingSnapshotJson == this.costingSnapshotJson &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class OrdersCompanion extends UpdateCompanion<OrderData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> productName;
  final Value<String> productNameTa;
  final Value<int> quantity;
  final Value<int> orderValuePaise;
  final Value<int?> ratePaisePerUnit;
  final Value<String?> buyerName;
  final Value<String?> buyerPhone;
  final Value<String> deadline;
  final Value<String> status;
  final Value<String> intakeChannel;
  final Value<String?> intakeTranscript;
  final Value<int?> intakeConfidenceBps;
  final Value<String?> costingSnapshotJson;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const OrdersCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.productName = const Value.absent(),
    this.productNameTa = const Value.absent(),
    this.quantity = const Value.absent(),
    this.orderValuePaise = const Value.absent(),
    this.ratePaisePerUnit = const Value.absent(),
    this.buyerName = const Value.absent(),
    this.buyerPhone = const Value.absent(),
    this.deadline = const Value.absent(),
    this.status = const Value.absent(),
    this.intakeChannel = const Value.absent(),
    this.intakeTranscript = const Value.absent(),
    this.intakeConfidenceBps = const Value.absent(),
    this.costingSnapshotJson = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrdersCompanion.insert({
    required String id,
    required String groupId,
    required String productName,
    required String productNameTa,
    required int quantity,
    required int orderValuePaise,
    this.ratePaisePerUnit = const Value.absent(),
    this.buyerName = const Value.absent(),
    this.buyerPhone = const Value.absent(),
    required String deadline,
    required String status,
    required String intakeChannel,
    this.intakeTranscript = const Value.absent(),
    this.intakeConfidenceBps = const Value.absent(),
    this.costingSnapshotJson = const Value.absent(),
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       productName = Value(productName),
       productNameTa = Value(productNameTa),
       quantity = Value(quantity),
       orderValuePaise = Value(orderValuePaise),
       deadline = Value(deadline),
       status = Value(status),
       intakeChannel = Value(intakeChannel),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<OrderData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? productName,
    Expression<String>? productNameTa,
    Expression<int>? quantity,
    Expression<int>? orderValuePaise,
    Expression<int>? ratePaisePerUnit,
    Expression<String>? buyerName,
    Expression<String>? buyerPhone,
    Expression<String>? deadline,
    Expression<String>? status,
    Expression<String>? intakeChannel,
    Expression<String>? intakeTranscript,
    Expression<int>? intakeConfidenceBps,
    Expression<String>? costingSnapshotJson,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (productName != null) 'product_name': productName,
      if (productNameTa != null) 'product_name_ta': productNameTa,
      if (quantity != null) 'quantity': quantity,
      if (orderValuePaise != null) 'order_value_paise': orderValuePaise,
      if (ratePaisePerUnit != null) 'rate_paise_per_unit': ratePaisePerUnit,
      if (buyerName != null) 'buyer_name': buyerName,
      if (buyerPhone != null) 'buyer_phone': buyerPhone,
      if (deadline != null) 'deadline': deadline,
      if (status != null) 'status': status,
      if (intakeChannel != null) 'intake_channel': intakeChannel,
      if (intakeTranscript != null) 'intake_transcript': intakeTranscript,
      if (intakeConfidenceBps != null)
        'intake_confidence_bps': intakeConfidenceBps,
      if (costingSnapshotJson != null)
        'costing_snapshot_json': costingSnapshotJson,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrdersCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? productName,
    Value<String>? productNameTa,
    Value<int>? quantity,
    Value<int>? orderValuePaise,
    Value<int?>? ratePaisePerUnit,
    Value<String?>? buyerName,
    Value<String?>? buyerPhone,
    Value<String>? deadline,
    Value<String>? status,
    Value<String>? intakeChannel,
    Value<String?>? intakeTranscript,
    Value<int?>? intakeConfidenceBps,
    Value<String?>? costingSnapshotJson,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return OrdersCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      productName: productName ?? this.productName,
      productNameTa: productNameTa ?? this.productNameTa,
      quantity: quantity ?? this.quantity,
      orderValuePaise: orderValuePaise ?? this.orderValuePaise,
      ratePaisePerUnit: ratePaisePerUnit ?? this.ratePaisePerUnit,
      buyerName: buyerName ?? this.buyerName,
      buyerPhone: buyerPhone ?? this.buyerPhone,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      intakeChannel: intakeChannel ?? this.intakeChannel,
      intakeTranscript: intakeTranscript ?? this.intakeTranscript,
      intakeConfidenceBps: intakeConfidenceBps ?? this.intakeConfidenceBps,
      costingSnapshotJson: costingSnapshotJson ?? this.costingSnapshotJson,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (productNameTa.present) {
      map['product_name_ta'] = Variable<String>(productNameTa.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (orderValuePaise.present) {
      map['order_value_paise'] = Variable<int>(orderValuePaise.value);
    }
    if (ratePaisePerUnit.present) {
      map['rate_paise_per_unit'] = Variable<int>(ratePaisePerUnit.value);
    }
    if (buyerName.present) {
      map['buyer_name'] = Variable<String>(buyerName.value);
    }
    if (buyerPhone.present) {
      map['buyer_phone'] = Variable<String>(buyerPhone.value);
    }
    if (deadline.present) {
      map['deadline'] = Variable<String>(deadline.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (intakeChannel.present) {
      map['intake_channel'] = Variable<String>(intakeChannel.value);
    }
    if (intakeTranscript.present) {
      map['intake_transcript'] = Variable<String>(intakeTranscript.value);
    }
    if (intakeConfidenceBps.present) {
      map['intake_confidence_bps'] = Variable<int>(intakeConfidenceBps.value);
    }
    if (costingSnapshotJson.present) {
      map['costing_snapshot_json'] = Variable<String>(
        costingSnapshotJson.value,
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrdersCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('productName: $productName, ')
          ..write('productNameTa: $productNameTa, ')
          ..write('quantity: $quantity, ')
          ..write('orderValuePaise: $orderValuePaise, ')
          ..write('ratePaisePerUnit: $ratePaisePerUnit, ')
          ..write('buyerName: $buyerName, ')
          ..write('buyerPhone: $buyerPhone, ')
          ..write('deadline: $deadline, ')
          ..write('status: $status, ')
          ..write('intakeChannel: $intakeChannel, ')
          ..write('intakeTranscript: $intakeTranscript, ')
          ..write('intakeConfidenceBps: $intakeConfidenceBps, ')
          ..write('costingSnapshotJson: $costingSnapshotJson, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BomLinesTable extends BomLines
    with TableInfo<$BomLinesTable, BomLineData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BomLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyPerUnitMilliMeta = const VerificationMeta(
    'qtyPerUnitMilli',
  );
  @override
  late final GeneratedColumn<int> qtyPerUnitMilli = GeneratedColumn<int>(
    'qty_per_unit_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPricePaiseMeta = const VerificationMeta(
    'unitPricePaise',
  );
  @override
  late final GeneratedColumn<int> unitPricePaise = GeneratedColumn<int>(
    'unit_price_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    orderId,
    item,
    qtyPerUnitMilli,
    unitPricePaise,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bom_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<BomLineData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('qty_per_unit_milli')) {
      context.handle(
        _qtyPerUnitMilliMeta,
        qtyPerUnitMilli.isAcceptableOrUnknown(
          data['qty_per_unit_milli']!,
          _qtyPerUnitMilliMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_qtyPerUnitMilliMeta);
    }
    if (data.containsKey('unit_price_paise')) {
      context.handle(
        _unitPricePaiseMeta,
        unitPricePaise.isAcceptableOrUnknown(
          data['unit_price_paise']!,
          _unitPricePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitPricePaiseMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BomLineData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BomLineData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      qtyPerUnitMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qty_per_unit_milli'],
      )!,
      unitPricePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_paise'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $BomLinesTable createAlias(String alias) {
    return $BomLinesTable(attachedDatabase, alias);
  }
}

class BomLineData extends DataClass implements Insertable<BomLineData> {
  final String id;
  final String groupId;
  final String orderId;
  final String item;
  final int qtyPerUnitMilli;
  final int unitPricePaise;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const BomLineData({
    required this.id,
    required this.groupId,
    required this.orderId,
    required this.item,
    required this.qtyPerUnitMilli,
    required this.unitPricePaise,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['order_id'] = Variable<String>(orderId);
    map['item'] = Variable<String>(item);
    map['qty_per_unit_milli'] = Variable<int>(qtyPerUnitMilli);
    map['unit_price_paise'] = Variable<int>(unitPricePaise);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  BomLinesCompanion toCompanion(bool nullToAbsent) {
    return BomLinesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      orderId: Value(orderId),
      item: Value(item),
      qtyPerUnitMilli: Value(qtyPerUnitMilli),
      unitPricePaise: Value(unitPricePaise),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory BomLineData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BomLineData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      item: serializer.fromJson<String>(json['item']),
      qtyPerUnitMilli: serializer.fromJson<int>(json['qtyPerUnitMilli']),
      unitPricePaise: serializer.fromJson<int>(json['unitPricePaise']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'orderId': serializer.toJson<String>(orderId),
      'item': serializer.toJson<String>(item),
      'qtyPerUnitMilli': serializer.toJson<int>(qtyPerUnitMilli),
      'unitPricePaise': serializer.toJson<int>(unitPricePaise),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  BomLineData copyWith({
    String? id,
    String? groupId,
    String? orderId,
    String? item,
    int? qtyPerUnitMilli,
    int? unitPricePaise,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => BomLineData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    orderId: orderId ?? this.orderId,
    item: item ?? this.item,
    qtyPerUnitMilli: qtyPerUnitMilli ?? this.qtyPerUnitMilli,
    unitPricePaise: unitPricePaise ?? this.unitPricePaise,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  BomLineData copyWithCompanion(BomLinesCompanion data) {
    return BomLineData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      item: data.item.present ? data.item.value : this.item,
      qtyPerUnitMilli: data.qtyPerUnitMilli.present
          ? data.qtyPerUnitMilli.value
          : this.qtyPerUnitMilli,
      unitPricePaise: data.unitPricePaise.present
          ? data.unitPricePaise.value
          : this.unitPricePaise,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BomLineData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('item: $item, ')
          ..write('qtyPerUnitMilli: $qtyPerUnitMilli, ')
          ..write('unitPricePaise: $unitPricePaise, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    orderId,
    item,
    qtyPerUnitMilli,
    unitPricePaise,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BomLineData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.orderId == this.orderId &&
          other.item == this.item &&
          other.qtyPerUnitMilli == this.qtyPerUnitMilli &&
          other.unitPricePaise == this.unitPricePaise &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class BomLinesCompanion extends UpdateCompanion<BomLineData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> orderId;
  final Value<String> item;
  final Value<int> qtyPerUnitMilli;
  final Value<int> unitPricePaise;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const BomLinesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.item = const Value.absent(),
    this.qtyPerUnitMilli = const Value.absent(),
    this.unitPricePaise = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BomLinesCompanion.insert({
    required String id,
    required String groupId,
    required String orderId,
    required String item,
    required int qtyPerUnitMilli,
    required int unitPricePaise,
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       orderId = Value(orderId),
       item = Value(item),
       qtyPerUnitMilli = Value(qtyPerUnitMilli),
       unitPricePaise = Value(unitPricePaise),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<BomLineData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? orderId,
    Expression<String>? item,
    Expression<int>? qtyPerUnitMilli,
    Expression<int>? unitPricePaise,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (orderId != null) 'order_id': orderId,
      if (item != null) 'item': item,
      if (qtyPerUnitMilli != null) 'qty_per_unit_milli': qtyPerUnitMilli,
      if (unitPricePaise != null) 'unit_price_paise': unitPricePaise,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BomLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? orderId,
    Value<String>? item,
    Value<int>? qtyPerUnitMilli,
    Value<int>? unitPricePaise,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return BomLinesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      orderId: orderId ?? this.orderId,
      item: item ?? this.item,
      qtyPerUnitMilli: qtyPerUnitMilli ?? this.qtyPerUnitMilli,
      unitPricePaise: unitPricePaise ?? this.unitPricePaise,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (qtyPerUnitMilli.present) {
      map['qty_per_unit_milli'] = Variable<int>(qtyPerUnitMilli.value);
    }
    if (unitPricePaise.present) {
      map['unit_price_paise'] = Variable<int>(unitPricePaise.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BomLinesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('item: $item, ')
          ..write('qtyPerUnitMilli: $qtyPerUnitMilli, ')
          ..write('unitPricePaise: $unitPricePaise, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PayoutRulesTable extends PayoutRules
    with TableInfo<$PayoutRulesTable, PayoutRuleData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayoutRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ruleJsonMeta = const VerificationMeta(
    'ruleJson',
  );
  @override
  late final GeneratedColumn<String> ruleJson = GeneratedColumn<String>(
    'rule_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ruleVersionMeta = const VerificationMeta(
    'ruleVersion',
  );
  @override
  late final GeneratedColumn<int> ruleVersion = GeneratedColumn<int>(
    'rule_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _agreedAtMeta = const VerificationMeta(
    'agreedAt',
  );
  @override
  late final GeneratedColumn<int> agreedAt = GeneratedColumn<int>(
    'agreed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _agreedByProfileIdMeta = const VerificationMeta(
    'agreedByProfileId',
  );
  @override
  late final GeneratedColumn<String> agreedByProfileId =
      GeneratedColumn<String>(
        'agreed_by_profile_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    orderId,
    ruleJson,
    ruleVersion,
    agreedAt,
    agreedByProfileId,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payout_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<PayoutRuleData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('rule_json')) {
      context.handle(
        _ruleJsonMeta,
        ruleJson.isAcceptableOrUnknown(data['rule_json']!, _ruleJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleJsonMeta);
    }
    if (data.containsKey('rule_version')) {
      context.handle(
        _ruleVersionMeta,
        ruleVersion.isAcceptableOrUnknown(
          data['rule_version']!,
          _ruleVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ruleVersionMeta);
    }
    if (data.containsKey('agreed_at')) {
      context.handle(
        _agreedAtMeta,
        agreedAt.isAcceptableOrUnknown(data['agreed_at']!, _agreedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_agreedAtMeta);
    }
    if (data.containsKey('agreed_by_profile_id')) {
      context.handle(
        _agreedByProfileIdMeta,
        agreedByProfileId.isAcceptableOrUnknown(
          data['agreed_by_profile_id']!,
          _agreedByProfileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_agreedByProfileIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PayoutRuleData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PayoutRuleData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      ruleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_json'],
      )!,
      ruleVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rule_version'],
      )!,
      agreedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}agreed_at'],
      )!,
      agreedByProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}agreed_by_profile_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $PayoutRulesTable createAlias(String alias) {
    return $PayoutRulesTable(attachedDatabase, alias);
  }
}

class PayoutRuleData extends DataClass implements Insertable<PayoutRuleData> {
  final String id;
  final String groupId;
  final String orderId;
  final String ruleJson;
  final int ruleVersion;
  final int agreedAt;
  final String agreedByProfileId;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const PayoutRuleData({
    required this.id,
    required this.groupId,
    required this.orderId,
    required this.ruleJson,
    required this.ruleVersion,
    required this.agreedAt,
    required this.agreedByProfileId,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['order_id'] = Variable<String>(orderId);
    map['rule_json'] = Variable<String>(ruleJson);
    map['rule_version'] = Variable<int>(ruleVersion);
    map['agreed_at'] = Variable<int>(agreedAt);
    map['agreed_by_profile_id'] = Variable<String>(agreedByProfileId);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  PayoutRulesCompanion toCompanion(bool nullToAbsent) {
    return PayoutRulesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      orderId: Value(orderId),
      ruleJson: Value(ruleJson),
      ruleVersion: Value(ruleVersion),
      agreedAt: Value(agreedAt),
      agreedByProfileId: Value(agreedByProfileId),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory PayoutRuleData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PayoutRuleData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      ruleJson: serializer.fromJson<String>(json['ruleJson']),
      ruleVersion: serializer.fromJson<int>(json['ruleVersion']),
      agreedAt: serializer.fromJson<int>(json['agreedAt']),
      agreedByProfileId: serializer.fromJson<String>(json['agreedByProfileId']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'orderId': serializer.toJson<String>(orderId),
      'ruleJson': serializer.toJson<String>(ruleJson),
      'ruleVersion': serializer.toJson<int>(ruleVersion),
      'agreedAt': serializer.toJson<int>(agreedAt),
      'agreedByProfileId': serializer.toJson<String>(agreedByProfileId),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  PayoutRuleData copyWith({
    String? id,
    String? groupId,
    String? orderId,
    String? ruleJson,
    int? ruleVersion,
    int? agreedAt,
    String? agreedByProfileId,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => PayoutRuleData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    orderId: orderId ?? this.orderId,
    ruleJson: ruleJson ?? this.ruleJson,
    ruleVersion: ruleVersion ?? this.ruleVersion,
    agreedAt: agreedAt ?? this.agreedAt,
    agreedByProfileId: agreedByProfileId ?? this.agreedByProfileId,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  PayoutRuleData copyWithCompanion(PayoutRulesCompanion data) {
    return PayoutRuleData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      ruleJson: data.ruleJson.present ? data.ruleJson.value : this.ruleJson,
      ruleVersion: data.ruleVersion.present
          ? data.ruleVersion.value
          : this.ruleVersion,
      agreedAt: data.agreedAt.present ? data.agreedAt.value : this.agreedAt,
      agreedByProfileId: data.agreedByProfileId.present
          ? data.agreedByProfileId.value
          : this.agreedByProfileId,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PayoutRuleData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('ruleJson: $ruleJson, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('agreedAt: $agreedAt, ')
          ..write('agreedByProfileId: $agreedByProfileId, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    orderId,
    ruleJson,
    ruleVersion,
    agreedAt,
    agreedByProfileId,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PayoutRuleData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.orderId == this.orderId &&
          other.ruleJson == this.ruleJson &&
          other.ruleVersion == this.ruleVersion &&
          other.agreedAt == this.agreedAt &&
          other.agreedByProfileId == this.agreedByProfileId &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class PayoutRulesCompanion extends UpdateCompanion<PayoutRuleData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> orderId;
  final Value<String> ruleJson;
  final Value<int> ruleVersion;
  final Value<int> agreedAt;
  final Value<String> agreedByProfileId;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const PayoutRulesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.ruleJson = const Value.absent(),
    this.ruleVersion = const Value.absent(),
    this.agreedAt = const Value.absent(),
    this.agreedByProfileId = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PayoutRulesCompanion.insert({
    required String id,
    required String groupId,
    required String orderId,
    required String ruleJson,
    required int ruleVersion,
    required int agreedAt,
    required String agreedByProfileId,
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       orderId = Value(orderId),
       ruleJson = Value(ruleJson),
       ruleVersion = Value(ruleVersion),
       agreedAt = Value(agreedAt),
       agreedByProfileId = Value(agreedByProfileId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<PayoutRuleData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? orderId,
    Expression<String>? ruleJson,
    Expression<int>? ruleVersion,
    Expression<int>? agreedAt,
    Expression<String>? agreedByProfileId,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (orderId != null) 'order_id': orderId,
      if (ruleJson != null) 'rule_json': ruleJson,
      if (ruleVersion != null) 'rule_version': ruleVersion,
      if (agreedAt != null) 'agreed_at': agreedAt,
      if (agreedByProfileId != null) 'agreed_by_profile_id': agreedByProfileId,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PayoutRulesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? orderId,
    Value<String>? ruleJson,
    Value<int>? ruleVersion,
    Value<int>? agreedAt,
    Value<String>? agreedByProfileId,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return PayoutRulesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      orderId: orderId ?? this.orderId,
      ruleJson: ruleJson ?? this.ruleJson,
      ruleVersion: ruleVersion ?? this.ruleVersion,
      agreedAt: agreedAt ?? this.agreedAt,
      agreedByProfileId: agreedByProfileId ?? this.agreedByProfileId,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (ruleJson.present) {
      map['rule_json'] = Variable<String>(ruleJson.value);
    }
    if (ruleVersion.present) {
      map['rule_version'] = Variable<int>(ruleVersion.value);
    }
    if (agreedAt.present) {
      map['agreed_at'] = Variable<int>(agreedAt.value);
    }
    if (agreedByProfileId.present) {
      map['agreed_by_profile_id'] = Variable<String>(agreedByProfileId.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayoutRulesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('ruleJson: $ruleJson, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('agreedAt: $agreedAt, ')
          ..write('agreedByProfileId: $agreedByProfileId, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AllocationLinesTable extends AllocationLines
    with TableInfo<$AllocationLinesTable, AllocationLineData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AllocationLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<int> units = GeneratedColumn<int>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonTaMeta = const VerificationMeta(
    'reasonTa',
  );
  @override
  late final GeneratedColumn<String> reasonTa = GeneratedColumn<String>(
    'reason_ta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonEnMeta = const VerificationMeta(
    'reasonEn',
  );
  @override
  late final GeneratedColumn<String> reasonEn = GeneratedColumn<String>(
    'reason_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allocationVersionMeta = const VerificationMeta(
    'allocationVersion',
  );
  @override
  late final GeneratedColumn<int> allocationVersion = GeneratedColumn<int>(
    'allocation_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    orderId,
    memberId,
    units,
    reasonTa,
    reasonEn,
    allocationVersion,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocation_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<AllocationLineData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    if (data.containsKey('reason_ta')) {
      context.handle(
        _reasonTaMeta,
        reasonTa.isAcceptableOrUnknown(data['reason_ta']!, _reasonTaMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonTaMeta);
    }
    if (data.containsKey('reason_en')) {
      context.handle(
        _reasonEnMeta,
        reasonEn.isAcceptableOrUnknown(data['reason_en']!, _reasonEnMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonEnMeta);
    }
    if (data.containsKey('allocation_version')) {
      context.handle(
        _allocationVersionMeta,
        allocationVersion.isAcceptableOrUnknown(
          data['allocation_version']!,
          _allocationVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allocationVersionMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {orderId, memberId, allocationVersion},
  ];
  @override
  AllocationLineData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllocationLineData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}units'],
      )!,
      reasonTa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_ta'],
      )!,
      reasonEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_en'],
      )!,
      allocationVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}allocation_version'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $AllocationLinesTable createAlias(String alias) {
    return $AllocationLinesTable(attachedDatabase, alias);
  }
}

class AllocationLineData extends DataClass
    implements Insertable<AllocationLineData> {
  final String id;
  final String groupId;
  final String orderId;
  final String memberId;
  final int units;
  final String reasonTa;
  final String reasonEn;
  final int allocationVersion;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const AllocationLineData({
    required this.id,
    required this.groupId,
    required this.orderId,
    required this.memberId,
    required this.units,
    required this.reasonTa,
    required this.reasonEn,
    required this.allocationVersion,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['order_id'] = Variable<String>(orderId);
    map['member_id'] = Variable<String>(memberId);
    map['units'] = Variable<int>(units);
    map['reason_ta'] = Variable<String>(reasonTa);
    map['reason_en'] = Variable<String>(reasonEn);
    map['allocation_version'] = Variable<int>(allocationVersion);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  AllocationLinesCompanion toCompanion(bool nullToAbsent) {
    return AllocationLinesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      orderId: Value(orderId),
      memberId: Value(memberId),
      units: Value(units),
      reasonTa: Value(reasonTa),
      reasonEn: Value(reasonEn),
      allocationVersion: Value(allocationVersion),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory AllocationLineData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllocationLineData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      units: serializer.fromJson<int>(json['units']),
      reasonTa: serializer.fromJson<String>(json['reasonTa']),
      reasonEn: serializer.fromJson<String>(json['reasonEn']),
      allocationVersion: serializer.fromJson<int>(json['allocationVersion']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'orderId': serializer.toJson<String>(orderId),
      'memberId': serializer.toJson<String>(memberId),
      'units': serializer.toJson<int>(units),
      'reasonTa': serializer.toJson<String>(reasonTa),
      'reasonEn': serializer.toJson<String>(reasonEn),
      'allocationVersion': serializer.toJson<int>(allocationVersion),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  AllocationLineData copyWith({
    String? id,
    String? groupId,
    String? orderId,
    String? memberId,
    int? units,
    String? reasonTa,
    String? reasonEn,
    int? allocationVersion,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => AllocationLineData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    orderId: orderId ?? this.orderId,
    memberId: memberId ?? this.memberId,
    units: units ?? this.units,
    reasonTa: reasonTa ?? this.reasonTa,
    reasonEn: reasonEn ?? this.reasonEn,
    allocationVersion: allocationVersion ?? this.allocationVersion,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  AllocationLineData copyWithCompanion(AllocationLinesCompanion data) {
    return AllocationLineData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      units: data.units.present ? data.units.value : this.units,
      reasonTa: data.reasonTa.present ? data.reasonTa.value : this.reasonTa,
      reasonEn: data.reasonEn.present ? data.reasonEn.value : this.reasonEn,
      allocationVersion: data.allocationVersion.present
          ? data.allocationVersion.value
          : this.allocationVersion,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllocationLineData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('memberId: $memberId, ')
          ..write('units: $units, ')
          ..write('reasonTa: $reasonTa, ')
          ..write('reasonEn: $reasonEn, ')
          ..write('allocationVersion: $allocationVersion, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    orderId,
    memberId,
    units,
    reasonTa,
    reasonEn,
    allocationVersion,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllocationLineData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.orderId == this.orderId &&
          other.memberId == this.memberId &&
          other.units == this.units &&
          other.reasonTa == this.reasonTa &&
          other.reasonEn == this.reasonEn &&
          other.allocationVersion == this.allocationVersion &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class AllocationLinesCompanion extends UpdateCompanion<AllocationLineData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> orderId;
  final Value<String> memberId;
  final Value<int> units;
  final Value<String> reasonTa;
  final Value<String> reasonEn;
  final Value<int> allocationVersion;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const AllocationLinesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.units = const Value.absent(),
    this.reasonTa = const Value.absent(),
    this.reasonEn = const Value.absent(),
    this.allocationVersion = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllocationLinesCompanion.insert({
    required String id,
    required String groupId,
    required String orderId,
    required String memberId,
    required int units,
    required String reasonTa,
    required String reasonEn,
    required int allocationVersion,
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       orderId = Value(orderId),
       memberId = Value(memberId),
       units = Value(units),
       reasonTa = Value(reasonTa),
       reasonEn = Value(reasonEn),
       allocationVersion = Value(allocationVersion),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<AllocationLineData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? orderId,
    Expression<String>? memberId,
    Expression<int>? units,
    Expression<String>? reasonTa,
    Expression<String>? reasonEn,
    Expression<int>? allocationVersion,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (orderId != null) 'order_id': orderId,
      if (memberId != null) 'member_id': memberId,
      if (units != null) 'units': units,
      if (reasonTa != null) 'reason_ta': reasonTa,
      if (reasonEn != null) 'reason_en': reasonEn,
      if (allocationVersion != null) 'allocation_version': allocationVersion,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllocationLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? orderId,
    Value<String>? memberId,
    Value<int>? units,
    Value<String>? reasonTa,
    Value<String>? reasonEn,
    Value<int>? allocationVersion,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return AllocationLinesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      orderId: orderId ?? this.orderId,
      memberId: memberId ?? this.memberId,
      units: units ?? this.units,
      reasonTa: reasonTa ?? this.reasonTa,
      reasonEn: reasonEn ?? this.reasonEn,
      allocationVersion: allocationVersion ?? this.allocationVersion,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (units.present) {
      map['units'] = Variable<int>(units.value);
    }
    if (reasonTa.present) {
      map['reason_ta'] = Variable<String>(reasonTa.value);
    }
    if (reasonEn.present) {
      map['reason_en'] = Variable<String>(reasonEn.value);
    }
    if (allocationVersion.present) {
      map['allocation_version'] = Variable<int>(allocationVersion.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationLinesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('memberId: $memberId, ')
          ..write('units: $units, ')
          ..write('reasonTa: $reasonTa, ')
          ..write('reasonEn: $reasonEn, ')
          ..write('allocationVersion: $allocationVersion, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProgressEntriesTable extends ProgressEntries
    with TableInfo<$ProgressEntriesTable, ProgressEntryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workDateMeta = const VerificationMeta(
    'workDate',
  );
  @override
  late final GeneratedColumn<String> workDate = GeneratedColumn<String>(
    'work_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<int> units = GeneratedColumn<int>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptedUnitsMeta = const VerificationMeta(
    'acceptedUnits',
  );
  @override
  late final GeneratedColumn<int> acceptedUnits = GeneratedColumn<int>(
    'accepted_units',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sttConfidenceBpsMeta = const VerificationMeta(
    'sttConfidenceBps',
  );
  @override
  late final GeneratedColumn<int> sttConfidenceBps = GeneratedColumn<int>(
    'stt_confidence_bps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reportedByProfileIdMeta =
      const VerificationMeta('reportedByProfileId');
  @override
  late final GeneratedColumn<String> reportedByProfileId =
      GeneratedColumn<String>(
        'reported_by_profile_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    orderId,
    memberId,
    workDate,
    units,
    acceptedUnits,
    channel,
    transcript,
    sttConfidenceBps,
    reportedByProfileId,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressEntryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('work_date')) {
      context.handle(
        _workDateMeta,
        workDate.isAcceptableOrUnknown(data['work_date']!, _workDateMeta),
      );
    } else if (isInserting) {
      context.missing(_workDateMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    if (data.containsKey('accepted_units')) {
      context.handle(
        _acceptedUnitsMeta,
        acceptedUnits.isAcceptableOrUnknown(
          data['accepted_units']!,
          _acceptedUnitsMeta,
        ),
      );
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    } else if (isInserting) {
      context.missing(_channelMeta);
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    }
    if (data.containsKey('stt_confidence_bps')) {
      context.handle(
        _sttConfidenceBpsMeta,
        sttConfidenceBps.isAcceptableOrUnknown(
          data['stt_confidence_bps']!,
          _sttConfidenceBpsMeta,
        ),
      );
    }
    if (data.containsKey('reported_by_profile_id')) {
      context.handle(
        _reportedByProfileIdMeta,
        reportedByProfileId.isAcceptableOrUnknown(
          data['reported_by_profile_id']!,
          _reportedByProfileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reportedByProfileIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProgressEntryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressEntryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      workDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_date'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}units'],
      )!,
      acceptedUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accepted_units'],
      ),
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      )!,
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      ),
      sttConfidenceBps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stt_confidence_bps'],
      ),
      reportedByProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reported_by_profile_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $ProgressEntriesTable createAlias(String alias) {
    return $ProgressEntriesTable(attachedDatabase, alias);
  }
}

class ProgressEntryData extends DataClass
    implements Insertable<ProgressEntryData> {
  final String id;
  final String groupId;
  final String orderId;
  final String memberId;
  final String workDate;
  final int units;
  final int? acceptedUnits;
  final String channel;
  final String? transcript;
  final int? sttConfidenceBps;
  final String reportedByProfileId;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const ProgressEntryData({
    required this.id,
    required this.groupId,
    required this.orderId,
    required this.memberId,
    required this.workDate,
    required this.units,
    this.acceptedUnits,
    required this.channel,
    this.transcript,
    this.sttConfidenceBps,
    required this.reportedByProfileId,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['order_id'] = Variable<String>(orderId);
    map['member_id'] = Variable<String>(memberId);
    map['work_date'] = Variable<String>(workDate);
    map['units'] = Variable<int>(units);
    if (!nullToAbsent || acceptedUnits != null) {
      map['accepted_units'] = Variable<int>(acceptedUnits);
    }
    map['channel'] = Variable<String>(channel);
    if (!nullToAbsent || transcript != null) {
      map['transcript'] = Variable<String>(transcript);
    }
    if (!nullToAbsent || sttConfidenceBps != null) {
      map['stt_confidence_bps'] = Variable<int>(sttConfidenceBps);
    }
    map['reported_by_profile_id'] = Variable<String>(reportedByProfileId);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  ProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return ProgressEntriesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      orderId: Value(orderId),
      memberId: Value(memberId),
      workDate: Value(workDate),
      units: Value(units),
      acceptedUnits: acceptedUnits == null && nullToAbsent
          ? const Value.absent()
          : Value(acceptedUnits),
      channel: Value(channel),
      transcript: transcript == null && nullToAbsent
          ? const Value.absent()
          : Value(transcript),
      sttConfidenceBps: sttConfidenceBps == null && nullToAbsent
          ? const Value.absent()
          : Value(sttConfidenceBps),
      reportedByProfileId: Value(reportedByProfileId),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory ProgressEntryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressEntryData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      workDate: serializer.fromJson<String>(json['workDate']),
      units: serializer.fromJson<int>(json['units']),
      acceptedUnits: serializer.fromJson<int?>(json['acceptedUnits']),
      channel: serializer.fromJson<String>(json['channel']),
      transcript: serializer.fromJson<String?>(json['transcript']),
      sttConfidenceBps: serializer.fromJson<int?>(json['sttConfidenceBps']),
      reportedByProfileId: serializer.fromJson<String>(
        json['reportedByProfileId'],
      ),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'orderId': serializer.toJson<String>(orderId),
      'memberId': serializer.toJson<String>(memberId),
      'workDate': serializer.toJson<String>(workDate),
      'units': serializer.toJson<int>(units),
      'acceptedUnits': serializer.toJson<int?>(acceptedUnits),
      'channel': serializer.toJson<String>(channel),
      'transcript': serializer.toJson<String?>(transcript),
      'sttConfidenceBps': serializer.toJson<int?>(sttConfidenceBps),
      'reportedByProfileId': serializer.toJson<String>(reportedByProfileId),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  ProgressEntryData copyWith({
    String? id,
    String? groupId,
    String? orderId,
    String? memberId,
    String? workDate,
    int? units,
    Value<int?> acceptedUnits = const Value.absent(),
    String? channel,
    Value<String?> transcript = const Value.absent(),
    Value<int?> sttConfidenceBps = const Value.absent(),
    String? reportedByProfileId,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => ProgressEntryData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    orderId: orderId ?? this.orderId,
    memberId: memberId ?? this.memberId,
    workDate: workDate ?? this.workDate,
    units: units ?? this.units,
    acceptedUnits: acceptedUnits.present
        ? acceptedUnits.value
        : this.acceptedUnits,
    channel: channel ?? this.channel,
    transcript: transcript.present ? transcript.value : this.transcript,
    sttConfidenceBps: sttConfidenceBps.present
        ? sttConfidenceBps.value
        : this.sttConfidenceBps,
    reportedByProfileId: reportedByProfileId ?? this.reportedByProfileId,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  ProgressEntryData copyWithCompanion(ProgressEntriesCompanion data) {
    return ProgressEntryData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      workDate: data.workDate.present ? data.workDate.value : this.workDate,
      units: data.units.present ? data.units.value : this.units,
      acceptedUnits: data.acceptedUnits.present
          ? data.acceptedUnits.value
          : this.acceptedUnits,
      channel: data.channel.present ? data.channel.value : this.channel,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      sttConfidenceBps: data.sttConfidenceBps.present
          ? data.sttConfidenceBps.value
          : this.sttConfidenceBps,
      reportedByProfileId: data.reportedByProfileId.present
          ? data.reportedByProfileId.value
          : this.reportedByProfileId,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressEntryData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('memberId: $memberId, ')
          ..write('workDate: $workDate, ')
          ..write('units: $units, ')
          ..write('acceptedUnits: $acceptedUnits, ')
          ..write('channel: $channel, ')
          ..write('transcript: $transcript, ')
          ..write('sttConfidenceBps: $sttConfidenceBps, ')
          ..write('reportedByProfileId: $reportedByProfileId, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    orderId,
    memberId,
    workDate,
    units,
    acceptedUnits,
    channel,
    transcript,
    sttConfidenceBps,
    reportedByProfileId,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressEntryData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.orderId == this.orderId &&
          other.memberId == this.memberId &&
          other.workDate == this.workDate &&
          other.units == this.units &&
          other.acceptedUnits == this.acceptedUnits &&
          other.channel == this.channel &&
          other.transcript == this.transcript &&
          other.sttConfidenceBps == this.sttConfidenceBps &&
          other.reportedByProfileId == this.reportedByProfileId &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class ProgressEntriesCompanion extends UpdateCompanion<ProgressEntryData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> orderId;
  final Value<String> memberId;
  final Value<String> workDate;
  final Value<int> units;
  final Value<int?> acceptedUnits;
  final Value<String> channel;
  final Value<String?> transcript;
  final Value<int?> sttConfidenceBps;
  final Value<String> reportedByProfileId;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const ProgressEntriesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.workDate = const Value.absent(),
    this.units = const Value.absent(),
    this.acceptedUnits = const Value.absent(),
    this.channel = const Value.absent(),
    this.transcript = const Value.absent(),
    this.sttConfidenceBps = const Value.absent(),
    this.reportedByProfileId = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressEntriesCompanion.insert({
    required String id,
    required String groupId,
    required String orderId,
    required String memberId,
    required String workDate,
    required int units,
    this.acceptedUnits = const Value.absent(),
    required String channel,
    this.transcript = const Value.absent(),
    this.sttConfidenceBps = const Value.absent(),
    required String reportedByProfileId,
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       orderId = Value(orderId),
       memberId = Value(memberId),
       workDate = Value(workDate),
       units = Value(units),
       channel = Value(channel),
       reportedByProfileId = Value(reportedByProfileId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<ProgressEntryData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? orderId,
    Expression<String>? memberId,
    Expression<String>? workDate,
    Expression<int>? units,
    Expression<int>? acceptedUnits,
    Expression<String>? channel,
    Expression<String>? transcript,
    Expression<int>? sttConfidenceBps,
    Expression<String>? reportedByProfileId,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (orderId != null) 'order_id': orderId,
      if (memberId != null) 'member_id': memberId,
      if (workDate != null) 'work_date': workDate,
      if (units != null) 'units': units,
      if (acceptedUnits != null) 'accepted_units': acceptedUnits,
      if (channel != null) 'channel': channel,
      if (transcript != null) 'transcript': transcript,
      if (sttConfidenceBps != null) 'stt_confidence_bps': sttConfidenceBps,
      if (reportedByProfileId != null)
        'reported_by_profile_id': reportedByProfileId,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? orderId,
    Value<String>? memberId,
    Value<String>? workDate,
    Value<int>? units,
    Value<int?>? acceptedUnits,
    Value<String>? channel,
    Value<String?>? transcript,
    Value<int?>? sttConfidenceBps,
    Value<String>? reportedByProfileId,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return ProgressEntriesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      orderId: orderId ?? this.orderId,
      memberId: memberId ?? this.memberId,
      workDate: workDate ?? this.workDate,
      units: units ?? this.units,
      acceptedUnits: acceptedUnits ?? this.acceptedUnits,
      channel: channel ?? this.channel,
      transcript: transcript ?? this.transcript,
      sttConfidenceBps: sttConfidenceBps ?? this.sttConfidenceBps,
      reportedByProfileId: reportedByProfileId ?? this.reportedByProfileId,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (workDate.present) {
      map['work_date'] = Variable<String>(workDate.value);
    }
    if (units.present) {
      map['units'] = Variable<int>(units.value);
    }
    if (acceptedUnits.present) {
      map['accepted_units'] = Variable<int>(acceptedUnits.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (sttConfidenceBps.present) {
      map['stt_confidence_bps'] = Variable<int>(sttConfidenceBps.value);
    }
    if (reportedByProfileId.present) {
      map['reported_by_profile_id'] = Variable<String>(
        reportedByProfileId.value,
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressEntriesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('memberId: $memberId, ')
          ..write('workDate: $workDate, ')
          ..write('units: $units, ')
          ..write('acceptedUnits: $acceptedUnits, ')
          ..write('channel: $channel, ')
          ..write('transcript: $transcript, ')
          ..write('sttConfidenceBps: $sttConfidenceBps, ')
          ..write('reportedByProfileId: $reportedByProfileId, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DelayAlertsTable extends DelayAlerts
    with TableInfo<$DelayAlertsTable, DelayAlertData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DelayAlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forecastFinishMeta = const VerificationMeta(
    'forecastFinish',
  );
  @override
  late final GeneratedColumn<String> forecastFinish = GeneratedColumn<String>(
    'forecast_finish',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _daysLateMeta = const VerificationMeta(
    'daysLate',
  );
  @override
  late final GeneratedColumn<int> daysLate = GeneratedColumn<int>(
    'days_late',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    orderId,
    memberId,
    forecastFinish,
    daysLate,
    severity,
    status,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'delay_alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DelayAlertData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    }
    if (data.containsKey('forecast_finish')) {
      context.handle(
        _forecastFinishMeta,
        forecastFinish.isAcceptableOrUnknown(
          data['forecast_finish']!,
          _forecastFinishMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_forecastFinishMeta);
    }
    if (data.containsKey('days_late')) {
      context.handle(
        _daysLateMeta,
        daysLate.isAcceptableOrUnknown(data['days_late']!, _daysLateMeta),
      );
    } else if (isInserting) {
      context.missing(_daysLateMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DelayAlertData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DelayAlertData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      ),
      forecastFinish: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forecast_finish'],
      )!,
      daysLate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days_late'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $DelayAlertsTable createAlias(String alias) {
    return $DelayAlertsTable(attachedDatabase, alias);
  }
}

class DelayAlertData extends DataClass implements Insertable<DelayAlertData> {
  final String id;
  final String groupId;
  final String orderId;
  final String? memberId;
  final String forecastFinish;
  final int daysLate;
  final String severity;
  final String status;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const DelayAlertData({
    required this.id,
    required this.groupId,
    required this.orderId,
    this.memberId,
    required this.forecastFinish,
    required this.daysLate,
    required this.severity,
    required this.status,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['order_id'] = Variable<String>(orderId);
    if (!nullToAbsent || memberId != null) {
      map['member_id'] = Variable<String>(memberId);
    }
    map['forecast_finish'] = Variable<String>(forecastFinish);
    map['days_late'] = Variable<int>(daysLate);
    map['severity'] = Variable<String>(severity);
    map['status'] = Variable<String>(status);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  DelayAlertsCompanion toCompanion(bool nullToAbsent) {
    return DelayAlertsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      orderId: Value(orderId),
      memberId: memberId == null && nullToAbsent
          ? const Value.absent()
          : Value(memberId),
      forecastFinish: Value(forecastFinish),
      daysLate: Value(daysLate),
      severity: Value(severity),
      status: Value(status),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory DelayAlertData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DelayAlertData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      memberId: serializer.fromJson<String?>(json['memberId']),
      forecastFinish: serializer.fromJson<String>(json['forecastFinish']),
      daysLate: serializer.fromJson<int>(json['daysLate']),
      severity: serializer.fromJson<String>(json['severity']),
      status: serializer.fromJson<String>(json['status']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'orderId': serializer.toJson<String>(orderId),
      'memberId': serializer.toJson<String?>(memberId),
      'forecastFinish': serializer.toJson<String>(forecastFinish),
      'daysLate': serializer.toJson<int>(daysLate),
      'severity': serializer.toJson<String>(severity),
      'status': serializer.toJson<String>(status),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  DelayAlertData copyWith({
    String? id,
    String? groupId,
    String? orderId,
    Value<String?> memberId = const Value.absent(),
    String? forecastFinish,
    int? daysLate,
    String? severity,
    String? status,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => DelayAlertData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    orderId: orderId ?? this.orderId,
    memberId: memberId.present ? memberId.value : this.memberId,
    forecastFinish: forecastFinish ?? this.forecastFinish,
    daysLate: daysLate ?? this.daysLate,
    severity: severity ?? this.severity,
    status: status ?? this.status,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  DelayAlertData copyWithCompanion(DelayAlertsCompanion data) {
    return DelayAlertData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      forecastFinish: data.forecastFinish.present
          ? data.forecastFinish.value
          : this.forecastFinish,
      daysLate: data.daysLate.present ? data.daysLate.value : this.daysLate,
      severity: data.severity.present ? data.severity.value : this.severity,
      status: data.status.present ? data.status.value : this.status,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DelayAlertData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('memberId: $memberId, ')
          ..write('forecastFinish: $forecastFinish, ')
          ..write('daysLate: $daysLate, ')
          ..write('severity: $severity, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    orderId,
    memberId,
    forecastFinish,
    daysLate,
    severity,
    status,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DelayAlertData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.orderId == this.orderId &&
          other.memberId == this.memberId &&
          other.forecastFinish == this.forecastFinish &&
          other.daysLate == this.daysLate &&
          other.severity == this.severity &&
          other.status == this.status &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class DelayAlertsCompanion extends UpdateCompanion<DelayAlertData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> orderId;
  final Value<String?> memberId;
  final Value<String> forecastFinish;
  final Value<int> daysLate;
  final Value<String> severity;
  final Value<String> status;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const DelayAlertsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.forecastFinish = const Value.absent(),
    this.daysLate = const Value.absent(),
    this.severity = const Value.absent(),
    this.status = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DelayAlertsCompanion.insert({
    required String id,
    required String groupId,
    required String orderId,
    this.memberId = const Value.absent(),
    required String forecastFinish,
    required int daysLate,
    required String severity,
    required String status,
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       orderId = Value(orderId),
       forecastFinish = Value(forecastFinish),
       daysLate = Value(daysLate),
       severity = Value(severity),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<DelayAlertData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? orderId,
    Expression<String>? memberId,
    Expression<String>? forecastFinish,
    Expression<int>? daysLate,
    Expression<String>? severity,
    Expression<String>? status,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (orderId != null) 'order_id': orderId,
      if (memberId != null) 'member_id': memberId,
      if (forecastFinish != null) 'forecast_finish': forecastFinish,
      if (daysLate != null) 'days_late': daysLate,
      if (severity != null) 'severity': severity,
      if (status != null) 'status': status,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DelayAlertsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? orderId,
    Value<String?>? memberId,
    Value<String>? forecastFinish,
    Value<int>? daysLate,
    Value<String>? severity,
    Value<String>? status,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return DelayAlertsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      orderId: orderId ?? this.orderId,
      memberId: memberId ?? this.memberId,
      forecastFinish: forecastFinish ?? this.forecastFinish,
      daysLate: daysLate ?? this.daysLate,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (forecastFinish.present) {
      map['forecast_finish'] = Variable<String>(forecastFinish.value);
    }
    if (daysLate.present) {
      map['days_late'] = Variable<int>(daysLate.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DelayAlertsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('memberId: $memberId, ')
          ..write('forecastFinish: $forecastFinish, ')
          ..write('daysLate: $daysLate, ')
          ..write('severity: $severity, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProposalsTable extends Proposals
    with TableInfo<$ProposalsTable, ProposalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProposalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonsJsonMeta = const VerificationMeta(
    'reasonsJson',
  );
  @override
  late final GeneratedColumn<String> reasonsJson = GeneratedColumn<String>(
    'reasons_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decidedByProfileIdMeta =
      const VerificationMeta('decidedByProfileId');
  @override
  late final GeneratedColumn<String> decidedByProfileId =
      GeneratedColumn<String>(
        'decided_by_profile_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _decidedAtMeta = const VerificationMeta(
    'decidedAt',
  );
  @override
  late final GeneratedColumn<int> decidedAt = GeneratedColumn<int>(
    'decided_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    orderId,
    kind,
    payloadJson,
    reasonsJson,
    status,
    createdBy,
    decidedByProfileId,
    decidedAt,
    expiresAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proposals';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProposalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('reasons_json')) {
      context.handle(
        _reasonsJsonMeta,
        reasonsJson.isAcceptableOrUnknown(
          data['reasons_json']!,
          _reasonsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reasonsJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('decided_by_profile_id')) {
      context.handle(
        _decidedByProfileIdMeta,
        decidedByProfileId.isAcceptableOrUnknown(
          data['decided_by_profile_id']!,
          _decidedByProfileIdMeta,
        ),
      );
    }
    if (data.containsKey('decided_at')) {
      context.handle(
        _decidedAtMeta,
        decidedAt.isAcceptableOrUnknown(data['decided_at']!, _decidedAtMeta),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProposalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProposalData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      reasonsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reasons_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      decidedByProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decided_by_profile_id'],
      ),
      decidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}decided_at'],
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $ProposalsTable createAlias(String alias) {
    return $ProposalsTable(attachedDatabase, alias);
  }
}

class ProposalData extends DataClass implements Insertable<ProposalData> {
  final String id;
  final String groupId;
  final String orderId;
  final String kind;
  final String payloadJson;
  final String reasonsJson;
  final String status;
  final String createdBy;
  final String? decidedByProfileId;
  final int? decidedAt;
  final int expiresAt;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const ProposalData({
    required this.id,
    required this.groupId,
    required this.orderId,
    required this.kind,
    required this.payloadJson,
    required this.reasonsJson,
    required this.status,
    required this.createdBy,
    this.decidedByProfileId,
    this.decidedAt,
    required this.expiresAt,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['order_id'] = Variable<String>(orderId);
    map['kind'] = Variable<String>(kind);
    map['payload_json'] = Variable<String>(payloadJson);
    map['reasons_json'] = Variable<String>(reasonsJson);
    map['status'] = Variable<String>(status);
    map['created_by'] = Variable<String>(createdBy);
    if (!nullToAbsent || decidedByProfileId != null) {
      map['decided_by_profile_id'] = Variable<String>(decidedByProfileId);
    }
    if (!nullToAbsent || decidedAt != null) {
      map['decided_at'] = Variable<int>(decidedAt);
    }
    map['expires_at'] = Variable<int>(expiresAt);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  ProposalsCompanion toCompanion(bool nullToAbsent) {
    return ProposalsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      orderId: Value(orderId),
      kind: Value(kind),
      payloadJson: Value(payloadJson),
      reasonsJson: Value(reasonsJson),
      status: Value(status),
      createdBy: Value(createdBy),
      decidedByProfileId: decidedByProfileId == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedByProfileId),
      decidedAt: decidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedAt),
      expiresAt: Value(expiresAt),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory ProposalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProposalData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      kind: serializer.fromJson<String>(json['kind']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      reasonsJson: serializer.fromJson<String>(json['reasonsJson']),
      status: serializer.fromJson<String>(json['status']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      decidedByProfileId: serializer.fromJson<String?>(
        json['decidedByProfileId'],
      ),
      decidedAt: serializer.fromJson<int?>(json['decidedAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'orderId': serializer.toJson<String>(orderId),
      'kind': serializer.toJson<String>(kind),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'reasonsJson': serializer.toJson<String>(reasonsJson),
      'status': serializer.toJson<String>(status),
      'createdBy': serializer.toJson<String>(createdBy),
      'decidedByProfileId': serializer.toJson<String?>(decidedByProfileId),
      'decidedAt': serializer.toJson<int?>(decidedAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  ProposalData copyWith({
    String? id,
    String? groupId,
    String? orderId,
    String? kind,
    String? payloadJson,
    String? reasonsJson,
    String? status,
    String? createdBy,
    Value<String?> decidedByProfileId = const Value.absent(),
    Value<int?> decidedAt = const Value.absent(),
    int? expiresAt,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => ProposalData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    orderId: orderId ?? this.orderId,
    kind: kind ?? this.kind,
    payloadJson: payloadJson ?? this.payloadJson,
    reasonsJson: reasonsJson ?? this.reasonsJson,
    status: status ?? this.status,
    createdBy: createdBy ?? this.createdBy,
    decidedByProfileId: decidedByProfileId.present
        ? decidedByProfileId.value
        : this.decidedByProfileId,
    decidedAt: decidedAt.present ? decidedAt.value : this.decidedAt,
    expiresAt: expiresAt ?? this.expiresAt,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  ProposalData copyWithCompanion(ProposalsCompanion data) {
    return ProposalData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      kind: data.kind.present ? data.kind.value : this.kind,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      reasonsJson: data.reasonsJson.present
          ? data.reasonsJson.value
          : this.reasonsJson,
      status: data.status.present ? data.status.value : this.status,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      decidedByProfileId: data.decidedByProfileId.present
          ? data.decidedByProfileId.value
          : this.decidedByProfileId,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProposalData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('kind: $kind, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('reasonsJson: $reasonsJson, ')
          ..write('status: $status, ')
          ..write('createdBy: $createdBy, ')
          ..write('decidedByProfileId: $decidedByProfileId, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    orderId,
    kind,
    payloadJson,
    reasonsJson,
    status,
    createdBy,
    decidedByProfileId,
    decidedAt,
    expiresAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProposalData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.orderId == this.orderId &&
          other.kind == this.kind &&
          other.payloadJson == this.payloadJson &&
          other.reasonsJson == this.reasonsJson &&
          other.status == this.status &&
          other.createdBy == this.createdBy &&
          other.decidedByProfileId == this.decidedByProfileId &&
          other.decidedAt == this.decidedAt &&
          other.expiresAt == this.expiresAt &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class ProposalsCompanion extends UpdateCompanion<ProposalData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> orderId;
  final Value<String> kind;
  final Value<String> payloadJson;
  final Value<String> reasonsJson;
  final Value<String> status;
  final Value<String> createdBy;
  final Value<String?> decidedByProfileId;
  final Value<int?> decidedAt;
  final Value<int> expiresAt;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const ProposalsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.kind = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.reasonsJson = const Value.absent(),
    this.status = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.decidedByProfileId = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProposalsCompanion.insert({
    required String id,
    required String groupId,
    required String orderId,
    required String kind,
    required String payloadJson,
    required String reasonsJson,
    required String status,
    required String createdBy,
    this.decidedByProfileId = const Value.absent(),
    this.decidedAt = const Value.absent(),
    required int expiresAt,
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       orderId = Value(orderId),
       kind = Value(kind),
       payloadJson = Value(payloadJson),
       reasonsJson = Value(reasonsJson),
       status = Value(status),
       createdBy = Value(createdBy),
       expiresAt = Value(expiresAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<ProposalData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? orderId,
    Expression<String>? kind,
    Expression<String>? payloadJson,
    Expression<String>? reasonsJson,
    Expression<String>? status,
    Expression<String>? createdBy,
    Expression<String>? decidedByProfileId,
    Expression<int>? decidedAt,
    Expression<int>? expiresAt,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (orderId != null) 'order_id': orderId,
      if (kind != null) 'kind': kind,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (reasonsJson != null) 'reasons_json': reasonsJson,
      if (status != null) 'status': status,
      if (createdBy != null) 'created_by': createdBy,
      if (decidedByProfileId != null)
        'decided_by_profile_id': decidedByProfileId,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProposalsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? orderId,
    Value<String>? kind,
    Value<String>? payloadJson,
    Value<String>? reasonsJson,
    Value<String>? status,
    Value<String>? createdBy,
    Value<String?>? decidedByProfileId,
    Value<int?>? decidedAt,
    Value<int>? expiresAt,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return ProposalsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      orderId: orderId ?? this.orderId,
      kind: kind ?? this.kind,
      payloadJson: payloadJson ?? this.payloadJson,
      reasonsJson: reasonsJson ?? this.reasonsJson,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      decidedByProfileId: decidedByProfileId ?? this.decidedByProfileId,
      decidedAt: decidedAt ?? this.decidedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (reasonsJson.present) {
      map['reasons_json'] = Variable<String>(reasonsJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (decidedByProfileId.present) {
      map['decided_by_profile_id'] = Variable<String>(decidedByProfileId.value);
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<int>(decidedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProposalsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('kind: $kind, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('reasonsJson: $reasonsJson, ')
          ..write('status: $status, ')
          ..write('createdBy: $createdBy, ')
          ..write('decidedByProfileId: $decidedByProfileId, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgersTable extends Ledgers with TableInfo<$LedgersTable, LedgerData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ruleVersionMeta = const VerificationMeta(
    'ruleVersion',
  );
  @override
  late final GeneratedColumn<int> ruleVersion = GeneratedColumn<int>(
    'rule_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _poolPaiseMeta = const VerificationMeta(
    'poolPaise',
  );
  @override
  late final GeneratedColumn<int> poolPaise = GeneratedColumn<int>(
    'pool_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalGrossPaiseMeta = const VerificationMeta(
    'totalGrossPaise',
  );
  @override
  late final GeneratedColumn<int> totalGrossPaise = GeneratedColumn<int>(
    'total_gross_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalNetPaiseMeta = const VerificationMeta(
    'totalNetPaise',
  );
  @override
  late final GeneratedColumn<int> totalNetPaise = GeneratedColumn<int>(
    'total_net_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _residualToFundPaiseMeta =
      const VerificationMeta('residualToFundPaise');
  @override
  late final GeneratedColumn<int> residualToFundPaise = GeneratedColumn<int>(
    'residual_to_fund_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputHashMeta = const VerificationMeta(
    'inputHash',
  );
  @override
  late final GeneratedColumn<String> inputHash = GeneratedColumn<String>(
    'input_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceResultHashMeta = const VerificationMeta(
    'deviceResultHash',
  );
  @override
  late final GeneratedColumn<String> deviceResultHash = GeneratedColumn<String>(
    'device_result_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverResultHashMeta = const VerificationMeta(
    'serverResultHash',
  );
  @override
  late final GeneratedColumn<String> serverResultHash = GeneratedColumn<String>(
    'server_result_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedMeta = const VerificationMeta(
    'verified',
  );
  @override
  late final GeneratedColumn<bool> verified = GeneratedColumn<bool>(
    'verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("verified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<int> publishedAt = GeneratedColumn<int>(
    'published_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _disputeWindowEndsAtMeta =
      const VerificationMeta('disputeWindowEndsAt');
  @override
  late final GeneratedColumn<int> disputeWindowEndsAt = GeneratedColumn<int>(
    'dispute_window_ends_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    orderId,
    ruleVersion,
    poolPaise,
    totalGrossPaise,
    totalNetPaise,
    residualToFundPaise,
    inputHash,
    deviceResultHash,
    serverResultHash,
    verified,
    status,
    publishedAt,
    disputeWindowEndsAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledgers';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('rule_version')) {
      context.handle(
        _ruleVersionMeta,
        ruleVersion.isAcceptableOrUnknown(
          data['rule_version']!,
          _ruleVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ruleVersionMeta);
    }
    if (data.containsKey('pool_paise')) {
      context.handle(
        _poolPaiseMeta,
        poolPaise.isAcceptableOrUnknown(data['pool_paise']!, _poolPaiseMeta),
      );
    } else if (isInserting) {
      context.missing(_poolPaiseMeta);
    }
    if (data.containsKey('total_gross_paise')) {
      context.handle(
        _totalGrossPaiseMeta,
        totalGrossPaise.isAcceptableOrUnknown(
          data['total_gross_paise']!,
          _totalGrossPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalGrossPaiseMeta);
    }
    if (data.containsKey('total_net_paise')) {
      context.handle(
        _totalNetPaiseMeta,
        totalNetPaise.isAcceptableOrUnknown(
          data['total_net_paise']!,
          _totalNetPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalNetPaiseMeta);
    }
    if (data.containsKey('residual_to_fund_paise')) {
      context.handle(
        _residualToFundPaiseMeta,
        residualToFundPaise.isAcceptableOrUnknown(
          data['residual_to_fund_paise']!,
          _residualToFundPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_residualToFundPaiseMeta);
    }
    if (data.containsKey('input_hash')) {
      context.handle(
        _inputHashMeta,
        inputHash.isAcceptableOrUnknown(data['input_hash']!, _inputHashMeta),
      );
    } else if (isInserting) {
      context.missing(_inputHashMeta);
    }
    if (data.containsKey('device_result_hash')) {
      context.handle(
        _deviceResultHashMeta,
        deviceResultHash.isAcceptableOrUnknown(
          data['device_result_hash']!,
          _deviceResultHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deviceResultHashMeta);
    }
    if (data.containsKey('server_result_hash')) {
      context.handle(
        _serverResultHashMeta,
        serverResultHash.isAcceptableOrUnknown(
          data['server_result_hash']!,
          _serverResultHashMeta,
        ),
      );
    }
    if (data.containsKey('verified')) {
      context.handle(
        _verifiedMeta,
        verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    }
    if (data.containsKey('dispute_window_ends_at')) {
      context.handle(
        _disputeWindowEndsAtMeta,
        disputeWindowEndsAt.isAcceptableOrUnknown(
          data['dispute_window_ends_at']!,
          _disputeWindowEndsAtMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      ruleVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rule_version'],
      )!,
      poolPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pool_paise'],
      )!,
      totalGrossPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_gross_paise'],
      )!,
      totalNetPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_net_paise'],
      )!,
      residualToFundPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}residual_to_fund_paise'],
      )!,
      inputHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}input_hash'],
      )!,
      deviceResultHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_result_hash'],
      )!,
      serverResultHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_result_hash'],
      ),
      verified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}verified'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}published_at'],
      ),
      disputeWindowEndsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dispute_window_ends_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $LedgersTable createAlias(String alias) {
    return $LedgersTable(attachedDatabase, alias);
  }
}

class LedgerData extends DataClass implements Insertable<LedgerData> {
  final String id;
  final String groupId;
  final String orderId;
  final int ruleVersion;
  final int poolPaise;
  final int totalGrossPaise;
  final int totalNetPaise;
  final int residualToFundPaise;
  final String inputHash;
  final String deviceResultHash;
  final String? serverResultHash;
  final bool verified;
  final String status;
  final int? publishedAt;
  final int? disputeWindowEndsAt;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const LedgerData({
    required this.id,
    required this.groupId,
    required this.orderId,
    required this.ruleVersion,
    required this.poolPaise,
    required this.totalGrossPaise,
    required this.totalNetPaise,
    required this.residualToFundPaise,
    required this.inputHash,
    required this.deviceResultHash,
    this.serverResultHash,
    required this.verified,
    required this.status,
    this.publishedAt,
    this.disputeWindowEndsAt,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['order_id'] = Variable<String>(orderId);
    map['rule_version'] = Variable<int>(ruleVersion);
    map['pool_paise'] = Variable<int>(poolPaise);
    map['total_gross_paise'] = Variable<int>(totalGrossPaise);
    map['total_net_paise'] = Variable<int>(totalNetPaise);
    map['residual_to_fund_paise'] = Variable<int>(residualToFundPaise);
    map['input_hash'] = Variable<String>(inputHash);
    map['device_result_hash'] = Variable<String>(deviceResultHash);
    if (!nullToAbsent || serverResultHash != null) {
      map['server_result_hash'] = Variable<String>(serverResultHash);
    }
    map['verified'] = Variable<bool>(verified);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || publishedAt != null) {
      map['published_at'] = Variable<int>(publishedAt);
    }
    if (!nullToAbsent || disputeWindowEndsAt != null) {
      map['dispute_window_ends_at'] = Variable<int>(disputeWindowEndsAt);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  LedgersCompanion toCompanion(bool nullToAbsent) {
    return LedgersCompanion(
      id: Value(id),
      groupId: Value(groupId),
      orderId: Value(orderId),
      ruleVersion: Value(ruleVersion),
      poolPaise: Value(poolPaise),
      totalGrossPaise: Value(totalGrossPaise),
      totalNetPaise: Value(totalNetPaise),
      residualToFundPaise: Value(residualToFundPaise),
      inputHash: Value(inputHash),
      deviceResultHash: Value(deviceResultHash),
      serverResultHash: serverResultHash == null && nullToAbsent
          ? const Value.absent()
          : Value(serverResultHash),
      verified: Value(verified),
      status: Value(status),
      publishedAt: publishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(publishedAt),
      disputeWindowEndsAt: disputeWindowEndsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(disputeWindowEndsAt),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory LedgerData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      ruleVersion: serializer.fromJson<int>(json['ruleVersion']),
      poolPaise: serializer.fromJson<int>(json['poolPaise']),
      totalGrossPaise: serializer.fromJson<int>(json['totalGrossPaise']),
      totalNetPaise: serializer.fromJson<int>(json['totalNetPaise']),
      residualToFundPaise: serializer.fromJson<int>(
        json['residualToFundPaise'],
      ),
      inputHash: serializer.fromJson<String>(json['inputHash']),
      deviceResultHash: serializer.fromJson<String>(json['deviceResultHash']),
      serverResultHash: serializer.fromJson<String?>(json['serverResultHash']),
      verified: serializer.fromJson<bool>(json['verified']),
      status: serializer.fromJson<String>(json['status']),
      publishedAt: serializer.fromJson<int?>(json['publishedAt']),
      disputeWindowEndsAt: serializer.fromJson<int?>(
        json['disputeWindowEndsAt'],
      ),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'orderId': serializer.toJson<String>(orderId),
      'ruleVersion': serializer.toJson<int>(ruleVersion),
      'poolPaise': serializer.toJson<int>(poolPaise),
      'totalGrossPaise': serializer.toJson<int>(totalGrossPaise),
      'totalNetPaise': serializer.toJson<int>(totalNetPaise),
      'residualToFundPaise': serializer.toJson<int>(residualToFundPaise),
      'inputHash': serializer.toJson<String>(inputHash),
      'deviceResultHash': serializer.toJson<String>(deviceResultHash),
      'serverResultHash': serializer.toJson<String?>(serverResultHash),
      'verified': serializer.toJson<bool>(verified),
      'status': serializer.toJson<String>(status),
      'publishedAt': serializer.toJson<int?>(publishedAt),
      'disputeWindowEndsAt': serializer.toJson<int?>(disputeWindowEndsAt),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  LedgerData copyWith({
    String? id,
    String? groupId,
    String? orderId,
    int? ruleVersion,
    int? poolPaise,
    int? totalGrossPaise,
    int? totalNetPaise,
    int? residualToFundPaise,
    String? inputHash,
    String? deviceResultHash,
    Value<String?> serverResultHash = const Value.absent(),
    bool? verified,
    String? status,
    Value<int?> publishedAt = const Value.absent(),
    Value<int?> disputeWindowEndsAt = const Value.absent(),
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => LedgerData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    orderId: orderId ?? this.orderId,
    ruleVersion: ruleVersion ?? this.ruleVersion,
    poolPaise: poolPaise ?? this.poolPaise,
    totalGrossPaise: totalGrossPaise ?? this.totalGrossPaise,
    totalNetPaise: totalNetPaise ?? this.totalNetPaise,
    residualToFundPaise: residualToFundPaise ?? this.residualToFundPaise,
    inputHash: inputHash ?? this.inputHash,
    deviceResultHash: deviceResultHash ?? this.deviceResultHash,
    serverResultHash: serverResultHash.present
        ? serverResultHash.value
        : this.serverResultHash,
    verified: verified ?? this.verified,
    status: status ?? this.status,
    publishedAt: publishedAt.present ? publishedAt.value : this.publishedAt,
    disputeWindowEndsAt: disputeWindowEndsAt.present
        ? disputeWindowEndsAt.value
        : this.disputeWindowEndsAt,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  LedgerData copyWithCompanion(LedgersCompanion data) {
    return LedgerData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      ruleVersion: data.ruleVersion.present
          ? data.ruleVersion.value
          : this.ruleVersion,
      poolPaise: data.poolPaise.present ? data.poolPaise.value : this.poolPaise,
      totalGrossPaise: data.totalGrossPaise.present
          ? data.totalGrossPaise.value
          : this.totalGrossPaise,
      totalNetPaise: data.totalNetPaise.present
          ? data.totalNetPaise.value
          : this.totalNetPaise,
      residualToFundPaise: data.residualToFundPaise.present
          ? data.residualToFundPaise.value
          : this.residualToFundPaise,
      inputHash: data.inputHash.present ? data.inputHash.value : this.inputHash,
      deviceResultHash: data.deviceResultHash.present
          ? data.deviceResultHash.value
          : this.deviceResultHash,
      serverResultHash: data.serverResultHash.present
          ? data.serverResultHash.value
          : this.serverResultHash,
      verified: data.verified.present ? data.verified.value : this.verified,
      status: data.status.present ? data.status.value : this.status,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      disputeWindowEndsAt: data.disputeWindowEndsAt.present
          ? data.disputeWindowEndsAt.value
          : this.disputeWindowEndsAt,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('poolPaise: $poolPaise, ')
          ..write('totalGrossPaise: $totalGrossPaise, ')
          ..write('totalNetPaise: $totalNetPaise, ')
          ..write('residualToFundPaise: $residualToFundPaise, ')
          ..write('inputHash: $inputHash, ')
          ..write('deviceResultHash: $deviceResultHash, ')
          ..write('serverResultHash: $serverResultHash, ')
          ..write('verified: $verified, ')
          ..write('status: $status, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('disputeWindowEndsAt: $disputeWindowEndsAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    orderId,
    ruleVersion,
    poolPaise,
    totalGrossPaise,
    totalNetPaise,
    residualToFundPaise,
    inputHash,
    deviceResultHash,
    serverResultHash,
    verified,
    status,
    publishedAt,
    disputeWindowEndsAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.orderId == this.orderId &&
          other.ruleVersion == this.ruleVersion &&
          other.poolPaise == this.poolPaise &&
          other.totalGrossPaise == this.totalGrossPaise &&
          other.totalNetPaise == this.totalNetPaise &&
          other.residualToFundPaise == this.residualToFundPaise &&
          other.inputHash == this.inputHash &&
          other.deviceResultHash == this.deviceResultHash &&
          other.serverResultHash == this.serverResultHash &&
          other.verified == this.verified &&
          other.status == this.status &&
          other.publishedAt == this.publishedAt &&
          other.disputeWindowEndsAt == this.disputeWindowEndsAt &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class LedgersCompanion extends UpdateCompanion<LedgerData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> orderId;
  final Value<int> ruleVersion;
  final Value<int> poolPaise;
  final Value<int> totalGrossPaise;
  final Value<int> totalNetPaise;
  final Value<int> residualToFundPaise;
  final Value<String> inputHash;
  final Value<String> deviceResultHash;
  final Value<String?> serverResultHash;
  final Value<bool> verified;
  final Value<String> status;
  final Value<int?> publishedAt;
  final Value<int?> disputeWindowEndsAt;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const LedgersCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.ruleVersion = const Value.absent(),
    this.poolPaise = const Value.absent(),
    this.totalGrossPaise = const Value.absent(),
    this.totalNetPaise = const Value.absent(),
    this.residualToFundPaise = const Value.absent(),
    this.inputHash = const Value.absent(),
    this.deviceResultHash = const Value.absent(),
    this.serverResultHash = const Value.absent(),
    this.verified = const Value.absent(),
    this.status = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.disputeWindowEndsAt = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgersCompanion.insert({
    required String id,
    required String groupId,
    required String orderId,
    required int ruleVersion,
    required int poolPaise,
    required int totalGrossPaise,
    required int totalNetPaise,
    required int residualToFundPaise,
    required String inputHash,
    required String deviceResultHash,
    this.serverResultHash = const Value.absent(),
    this.verified = const Value.absent(),
    required String status,
    this.publishedAt = const Value.absent(),
    this.disputeWindowEndsAt = const Value.absent(),
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       orderId = Value(orderId),
       ruleVersion = Value(ruleVersion),
       poolPaise = Value(poolPaise),
       totalGrossPaise = Value(totalGrossPaise),
       totalNetPaise = Value(totalNetPaise),
       residualToFundPaise = Value(residualToFundPaise),
       inputHash = Value(inputHash),
       deviceResultHash = Value(deviceResultHash),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<LedgerData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? orderId,
    Expression<int>? ruleVersion,
    Expression<int>? poolPaise,
    Expression<int>? totalGrossPaise,
    Expression<int>? totalNetPaise,
    Expression<int>? residualToFundPaise,
    Expression<String>? inputHash,
    Expression<String>? deviceResultHash,
    Expression<String>? serverResultHash,
    Expression<bool>? verified,
    Expression<String>? status,
    Expression<int>? publishedAt,
    Expression<int>? disputeWindowEndsAt,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (orderId != null) 'order_id': orderId,
      if (ruleVersion != null) 'rule_version': ruleVersion,
      if (poolPaise != null) 'pool_paise': poolPaise,
      if (totalGrossPaise != null) 'total_gross_paise': totalGrossPaise,
      if (totalNetPaise != null) 'total_net_paise': totalNetPaise,
      if (residualToFundPaise != null)
        'residual_to_fund_paise': residualToFundPaise,
      if (inputHash != null) 'input_hash': inputHash,
      if (deviceResultHash != null) 'device_result_hash': deviceResultHash,
      if (serverResultHash != null) 'server_result_hash': serverResultHash,
      if (verified != null) 'verified': verified,
      if (status != null) 'status': status,
      if (publishedAt != null) 'published_at': publishedAt,
      if (disputeWindowEndsAt != null)
        'dispute_window_ends_at': disputeWindowEndsAt,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgersCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? orderId,
    Value<int>? ruleVersion,
    Value<int>? poolPaise,
    Value<int>? totalGrossPaise,
    Value<int>? totalNetPaise,
    Value<int>? residualToFundPaise,
    Value<String>? inputHash,
    Value<String>? deviceResultHash,
    Value<String?>? serverResultHash,
    Value<bool>? verified,
    Value<String>? status,
    Value<int?>? publishedAt,
    Value<int?>? disputeWindowEndsAt,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return LedgersCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      orderId: orderId ?? this.orderId,
      ruleVersion: ruleVersion ?? this.ruleVersion,
      poolPaise: poolPaise ?? this.poolPaise,
      totalGrossPaise: totalGrossPaise ?? this.totalGrossPaise,
      totalNetPaise: totalNetPaise ?? this.totalNetPaise,
      residualToFundPaise: residualToFundPaise ?? this.residualToFundPaise,
      inputHash: inputHash ?? this.inputHash,
      deviceResultHash: deviceResultHash ?? this.deviceResultHash,
      serverResultHash: serverResultHash ?? this.serverResultHash,
      verified: verified ?? this.verified,
      status: status ?? this.status,
      publishedAt: publishedAt ?? this.publishedAt,
      disputeWindowEndsAt: disputeWindowEndsAt ?? this.disputeWindowEndsAt,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (ruleVersion.present) {
      map['rule_version'] = Variable<int>(ruleVersion.value);
    }
    if (poolPaise.present) {
      map['pool_paise'] = Variable<int>(poolPaise.value);
    }
    if (totalGrossPaise.present) {
      map['total_gross_paise'] = Variable<int>(totalGrossPaise.value);
    }
    if (totalNetPaise.present) {
      map['total_net_paise'] = Variable<int>(totalNetPaise.value);
    }
    if (residualToFundPaise.present) {
      map['residual_to_fund_paise'] = Variable<int>(residualToFundPaise.value);
    }
    if (inputHash.present) {
      map['input_hash'] = Variable<String>(inputHash.value);
    }
    if (deviceResultHash.present) {
      map['device_result_hash'] = Variable<String>(deviceResultHash.value);
    }
    if (serverResultHash.present) {
      map['server_result_hash'] = Variable<String>(serverResultHash.value);
    }
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<int>(publishedAt.value);
    }
    if (disputeWindowEndsAt.present) {
      map['dispute_window_ends_at'] = Variable<int>(disputeWindowEndsAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgersCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('poolPaise: $poolPaise, ')
          ..write('totalGrossPaise: $totalGrossPaise, ')
          ..write('totalNetPaise: $totalNetPaise, ')
          ..write('residualToFundPaise: $residualToFundPaise, ')
          ..write('inputHash: $inputHash, ')
          ..write('deviceResultHash: $deviceResultHash, ')
          ..write('serverResultHash: $serverResultHash, ')
          ..write('verified: $verified, ')
          ..write('status: $status, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('disputeWindowEndsAt: $disputeWindowEndsAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerLinesTable extends LedgerLines
    with TableInfo<$LedgerLinesTable, LedgerLineData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ledgerIdMeta = const VerificationMeta(
    'ledgerId',
  );
  @override
  late final GeneratedColumn<String> ledgerId = GeneratedColumn<String>(
    'ledger_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<int> units = GeneratedColumn<int>(
    'units',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratePaiseMeta = const VerificationMeta(
    'ratePaise',
  );
  @override
  late final GeneratedColumn<int> ratePaise = GeneratedColumn<int>(
    'rate_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationTaMeta = const VerificationMeta(
    'explanationTa',
  );
  @override
  late final GeneratedColumn<String> explanationTa = GeneratedColumn<String>(
    'explanation_ta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationEnMeta = const VerificationMeta(
    'explanationEn',
  );
  @override
  late final GeneratedColumn<String> explanationEn = GeneratedColumn<String>(
    'explanation_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    ledgerId,
    memberId,
    kind,
    units,
    ratePaise,
    amountPaise,
    explanationTa,
    explanationEn,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerLineData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('ledger_id')) {
      context.handle(
        _ledgerIdMeta,
        ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    }
    if (data.containsKey('rate_paise')) {
      context.handle(
        _ratePaiseMeta,
        ratePaise.isAcceptableOrUnknown(data['rate_paise']!, _ratePaiseMeta),
      );
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('explanation_ta')) {
      context.handle(
        _explanationTaMeta,
        explanationTa.isAcceptableOrUnknown(
          data['explanation_ta']!,
          _explanationTaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationTaMeta);
    }
    if (data.containsKey('explanation_en')) {
      context.handle(
        _explanationEnMeta,
        explanationEn.isAcceptableOrUnknown(
          data['explanation_en']!,
          _explanationEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationEnMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ledgerId, memberId, kind},
  ];
  @override
  LedgerLineData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerLineData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      ledgerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ledger_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}units'],
      ),
      ratePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_paise'],
      ),
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      explanationTa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation_ta'],
      )!,
      explanationEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation_en'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $LedgerLinesTable createAlias(String alias) {
    return $LedgerLinesTable(attachedDatabase, alias);
  }
}

class LedgerLineData extends DataClass implements Insertable<LedgerLineData> {
  final String id;
  final String groupId;
  final String ledgerId;
  final String? memberId;
  final String kind;
  final int? units;
  final int? ratePaise;
  final int amountPaise;
  final String explanationTa;
  final String explanationEn;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const LedgerLineData({
    required this.id,
    required this.groupId,
    required this.ledgerId,
    this.memberId,
    required this.kind,
    this.units,
    this.ratePaise,
    required this.amountPaise,
    required this.explanationTa,
    required this.explanationEn,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['ledger_id'] = Variable<String>(ledgerId);
    if (!nullToAbsent || memberId != null) {
      map['member_id'] = Variable<String>(memberId);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || units != null) {
      map['units'] = Variable<int>(units);
    }
    if (!nullToAbsent || ratePaise != null) {
      map['rate_paise'] = Variable<int>(ratePaise);
    }
    map['amount_paise'] = Variable<int>(amountPaise);
    map['explanation_ta'] = Variable<String>(explanationTa);
    map['explanation_en'] = Variable<String>(explanationEn);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  LedgerLinesCompanion toCompanion(bool nullToAbsent) {
    return LedgerLinesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      ledgerId: Value(ledgerId),
      memberId: memberId == null && nullToAbsent
          ? const Value.absent()
          : Value(memberId),
      kind: Value(kind),
      units: units == null && nullToAbsent
          ? const Value.absent()
          : Value(units),
      ratePaise: ratePaise == null && nullToAbsent
          ? const Value.absent()
          : Value(ratePaise),
      amountPaise: Value(amountPaise),
      explanationTa: Value(explanationTa),
      explanationEn: Value(explanationEn),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory LedgerLineData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerLineData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      ledgerId: serializer.fromJson<String>(json['ledgerId']),
      memberId: serializer.fromJson<String?>(json['memberId']),
      kind: serializer.fromJson<String>(json['kind']),
      units: serializer.fromJson<int?>(json['units']),
      ratePaise: serializer.fromJson<int?>(json['ratePaise']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      explanationTa: serializer.fromJson<String>(json['explanationTa']),
      explanationEn: serializer.fromJson<String>(json['explanationEn']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'ledgerId': serializer.toJson<String>(ledgerId),
      'memberId': serializer.toJson<String?>(memberId),
      'kind': serializer.toJson<String>(kind),
      'units': serializer.toJson<int?>(units),
      'ratePaise': serializer.toJson<int?>(ratePaise),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'explanationTa': serializer.toJson<String>(explanationTa),
      'explanationEn': serializer.toJson<String>(explanationEn),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  LedgerLineData copyWith({
    String? id,
    String? groupId,
    String? ledgerId,
    Value<String?> memberId = const Value.absent(),
    String? kind,
    Value<int?> units = const Value.absent(),
    Value<int?> ratePaise = const Value.absent(),
    int? amountPaise,
    String? explanationTa,
    String? explanationEn,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => LedgerLineData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    ledgerId: ledgerId ?? this.ledgerId,
    memberId: memberId.present ? memberId.value : this.memberId,
    kind: kind ?? this.kind,
    units: units.present ? units.value : this.units,
    ratePaise: ratePaise.present ? ratePaise.value : this.ratePaise,
    amountPaise: amountPaise ?? this.amountPaise,
    explanationTa: explanationTa ?? this.explanationTa,
    explanationEn: explanationEn ?? this.explanationEn,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  LedgerLineData copyWithCompanion(LedgerLinesCompanion data) {
    return LedgerLineData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      kind: data.kind.present ? data.kind.value : this.kind,
      units: data.units.present ? data.units.value : this.units,
      ratePaise: data.ratePaise.present ? data.ratePaise.value : this.ratePaise,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      explanationTa: data.explanationTa.present
          ? data.explanationTa.value
          : this.explanationTa,
      explanationEn: data.explanationEn.present
          ? data.explanationEn.value
          : this.explanationEn,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerLineData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('memberId: $memberId, ')
          ..write('kind: $kind, ')
          ..write('units: $units, ')
          ..write('ratePaise: $ratePaise, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('explanationTa: $explanationTa, ')
          ..write('explanationEn: $explanationEn, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    ledgerId,
    memberId,
    kind,
    units,
    ratePaise,
    amountPaise,
    explanationTa,
    explanationEn,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerLineData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.ledgerId == this.ledgerId &&
          other.memberId == this.memberId &&
          other.kind == this.kind &&
          other.units == this.units &&
          other.ratePaise == this.ratePaise &&
          other.amountPaise == this.amountPaise &&
          other.explanationTa == this.explanationTa &&
          other.explanationEn == this.explanationEn &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class LedgerLinesCompanion extends UpdateCompanion<LedgerLineData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> ledgerId;
  final Value<String?> memberId;
  final Value<String> kind;
  final Value<int?> units;
  final Value<int?> ratePaise;
  final Value<int> amountPaise;
  final Value<String> explanationTa;
  final Value<String> explanationEn;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const LedgerLinesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.kind = const Value.absent(),
    this.units = const Value.absent(),
    this.ratePaise = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.explanationTa = const Value.absent(),
    this.explanationEn = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerLinesCompanion.insert({
    required String id,
    required String groupId,
    required String ledgerId,
    this.memberId = const Value.absent(),
    required String kind,
    this.units = const Value.absent(),
    this.ratePaise = const Value.absent(),
    required int amountPaise,
    required String explanationTa,
    required String explanationEn,
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       ledgerId = Value(ledgerId),
       kind = Value(kind),
       amountPaise = Value(amountPaise),
       explanationTa = Value(explanationTa),
       explanationEn = Value(explanationEn),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<LedgerLineData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? ledgerId,
    Expression<String>? memberId,
    Expression<String>? kind,
    Expression<int>? units,
    Expression<int>? ratePaise,
    Expression<int>? amountPaise,
    Expression<String>? explanationTa,
    Expression<String>? explanationEn,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (memberId != null) 'member_id': memberId,
      if (kind != null) 'kind': kind,
      if (units != null) 'units': units,
      if (ratePaise != null) 'rate_paise': ratePaise,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (explanationTa != null) 'explanation_ta': explanationTa,
      if (explanationEn != null) 'explanation_en': explanationEn,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? ledgerId,
    Value<String?>? memberId,
    Value<String>? kind,
    Value<int?>? units,
    Value<int?>? ratePaise,
    Value<int>? amountPaise,
    Value<String>? explanationTa,
    Value<String>? explanationEn,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return LedgerLinesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      ledgerId: ledgerId ?? this.ledgerId,
      memberId: memberId ?? this.memberId,
      kind: kind ?? this.kind,
      units: units ?? this.units,
      ratePaise: ratePaise ?? this.ratePaise,
      amountPaise: amountPaise ?? this.amountPaise,
      explanationTa: explanationTa ?? this.explanationTa,
      explanationEn: explanationEn ?? this.explanationEn,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<String>(ledgerId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (units.present) {
      map['units'] = Variable<int>(units.value);
    }
    if (ratePaise.present) {
      map['rate_paise'] = Variable<int>(ratePaise.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (explanationTa.present) {
      map['explanation_ta'] = Variable<String>(explanationTa.value);
    }
    if (explanationEn.present) {
      map['explanation_en'] = Variable<String>(explanationEn.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerLinesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('memberId: $memberId, ')
          ..write('kind: $kind, ')
          ..write('units: $units, ')
          ..write('ratePaise: $ratePaise, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('explanationTa: $explanationTa, ')
          ..write('explanationEn: $explanationEn, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DisputesTable extends Disputes
    with TableInfo<$DisputesTable, DisputeData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DisputesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ledgerLineIdMeta = const VerificationMeta(
    'ledgerLineId',
  );
  @override
  late final GeneratedColumn<String> ledgerLineId = GeneratedColumn<String>(
    'ledger_line_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _raisedByMemberIdMeta = const VerificationMeta(
    'raisedByMemberId',
  );
  @override
  late final GeneratedColumn<String> raisedByMemberId = GeneratedColumn<String>(
    'raised_by_member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonCodeMeta = const VerificationMeta(
    'reasonCode',
  );
  @override
  late final GeneratedColumn<String> reasonCode = GeneratedColumn<String>(
    'reason_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voiceTranscriptMeta = const VerificationMeta(
    'voiceTranscript',
  );
  @override
  late final GeneratedColumn<String> voiceTranscript = GeneratedColumn<String>(
    'voice_transcript',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _claimedUnitsMeta = const VerificationMeta(
    'claimedUnits',
  );
  @override
  late final GeneratedColumn<int> claimedUnits = GeneratedColumn<int>(
    'claimed_units',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolutionNoteMeta = const VerificationMeta(
    'resolutionNote',
  );
  @override
  late final GeneratedColumn<String> resolutionNote = GeneratedColumn<String>(
    'resolution_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resolvedByMeta = const VerificationMeta(
    'resolvedBy',
  );
  @override
  late final GeneratedColumn<String> resolvedBy = GeneratedColumn<String>(
    'resolved_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resolvedAtMeta = const VerificationMeta(
    'resolvedAt',
  );
  @override
  late final GeneratedColumn<int> resolvedAt = GeneratedColumn<int>(
    'resolved_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    ledgerLineId,
    raisedByMemberId,
    reasonCode,
    voiceTranscript,
    claimedUnits,
    status,
    resolutionNote,
    resolvedBy,
    resolvedAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'disputes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DisputeData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('ledger_line_id')) {
      context.handle(
        _ledgerLineIdMeta,
        ledgerLineId.isAcceptableOrUnknown(
          data['ledger_line_id']!,
          _ledgerLineIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ledgerLineIdMeta);
    }
    if (data.containsKey('raised_by_member_id')) {
      context.handle(
        _raisedByMemberIdMeta,
        raisedByMemberId.isAcceptableOrUnknown(
          data['raised_by_member_id']!,
          _raisedByMemberIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_raisedByMemberIdMeta);
    }
    if (data.containsKey('reason_code')) {
      context.handle(
        _reasonCodeMeta,
        reasonCode.isAcceptableOrUnknown(data['reason_code']!, _reasonCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonCodeMeta);
    }
    if (data.containsKey('voice_transcript')) {
      context.handle(
        _voiceTranscriptMeta,
        voiceTranscript.isAcceptableOrUnknown(
          data['voice_transcript']!,
          _voiceTranscriptMeta,
        ),
      );
    }
    if (data.containsKey('claimed_units')) {
      context.handle(
        _claimedUnitsMeta,
        claimedUnits.isAcceptableOrUnknown(
          data['claimed_units']!,
          _claimedUnitsMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('resolution_note')) {
      context.handle(
        _resolutionNoteMeta,
        resolutionNote.isAcceptableOrUnknown(
          data['resolution_note']!,
          _resolutionNoteMeta,
        ),
      );
    }
    if (data.containsKey('resolved_by')) {
      context.handle(
        _resolvedByMeta,
        resolvedBy.isAcceptableOrUnknown(data['resolved_by']!, _resolvedByMeta),
      );
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
        _resolvedAtMeta,
        resolvedAt.isAcceptableOrUnknown(data['resolved_at']!, _resolvedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DisputeData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DisputeData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      ledgerLineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ledger_line_id'],
      )!,
      raisedByMemberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raised_by_member_id'],
      )!,
      reasonCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_code'],
      )!,
      voiceTranscript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_transcript'],
      ),
      claimedUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}claimed_units'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      resolutionNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolution_note'],
      ),
      resolvedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolved_by'],
      ),
      resolvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resolved_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $DisputesTable createAlias(String alias) {
    return $DisputesTable(attachedDatabase, alias);
  }
}

class DisputeData extends DataClass implements Insertable<DisputeData> {
  final String id;
  final String groupId;
  final String ledgerLineId;
  final String raisedByMemberId;
  final String reasonCode;
  final String? voiceTranscript;
  final int? claimedUnits;
  final String status;
  final String? resolutionNote;
  final String? resolvedBy;
  final int? resolvedAt;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const DisputeData({
    required this.id,
    required this.groupId,
    required this.ledgerLineId,
    required this.raisedByMemberId,
    required this.reasonCode,
    this.voiceTranscript,
    this.claimedUnits,
    required this.status,
    this.resolutionNote,
    this.resolvedBy,
    this.resolvedAt,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['ledger_line_id'] = Variable<String>(ledgerLineId);
    map['raised_by_member_id'] = Variable<String>(raisedByMemberId);
    map['reason_code'] = Variable<String>(reasonCode);
    if (!nullToAbsent || voiceTranscript != null) {
      map['voice_transcript'] = Variable<String>(voiceTranscript);
    }
    if (!nullToAbsent || claimedUnits != null) {
      map['claimed_units'] = Variable<int>(claimedUnits);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || resolutionNote != null) {
      map['resolution_note'] = Variable<String>(resolutionNote);
    }
    if (!nullToAbsent || resolvedBy != null) {
      map['resolved_by'] = Variable<String>(resolvedBy);
    }
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<int>(resolvedAt);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  DisputesCompanion toCompanion(bool nullToAbsent) {
    return DisputesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      ledgerLineId: Value(ledgerLineId),
      raisedByMemberId: Value(raisedByMemberId),
      reasonCode: Value(reasonCode),
      voiceTranscript: voiceTranscript == null && nullToAbsent
          ? const Value.absent()
          : Value(voiceTranscript),
      claimedUnits: claimedUnits == null && nullToAbsent
          ? const Value.absent()
          : Value(claimedUnits),
      status: Value(status),
      resolutionNote: resolutionNote == null && nullToAbsent
          ? const Value.absent()
          : Value(resolutionNote),
      resolvedBy: resolvedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedBy),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory DisputeData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DisputeData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      ledgerLineId: serializer.fromJson<String>(json['ledgerLineId']),
      raisedByMemberId: serializer.fromJson<String>(json['raisedByMemberId']),
      reasonCode: serializer.fromJson<String>(json['reasonCode']),
      voiceTranscript: serializer.fromJson<String?>(json['voiceTranscript']),
      claimedUnits: serializer.fromJson<int?>(json['claimedUnits']),
      status: serializer.fromJson<String>(json['status']),
      resolutionNote: serializer.fromJson<String?>(json['resolutionNote']),
      resolvedBy: serializer.fromJson<String?>(json['resolvedBy']),
      resolvedAt: serializer.fromJson<int?>(json['resolvedAt']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'ledgerLineId': serializer.toJson<String>(ledgerLineId),
      'raisedByMemberId': serializer.toJson<String>(raisedByMemberId),
      'reasonCode': serializer.toJson<String>(reasonCode),
      'voiceTranscript': serializer.toJson<String?>(voiceTranscript),
      'claimedUnits': serializer.toJson<int?>(claimedUnits),
      'status': serializer.toJson<String>(status),
      'resolutionNote': serializer.toJson<String?>(resolutionNote),
      'resolvedBy': serializer.toJson<String?>(resolvedBy),
      'resolvedAt': serializer.toJson<int?>(resolvedAt),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  DisputeData copyWith({
    String? id,
    String? groupId,
    String? ledgerLineId,
    String? raisedByMemberId,
    String? reasonCode,
    Value<String?> voiceTranscript = const Value.absent(),
    Value<int?> claimedUnits = const Value.absent(),
    String? status,
    Value<String?> resolutionNote = const Value.absent(),
    Value<String?> resolvedBy = const Value.absent(),
    Value<int?> resolvedAt = const Value.absent(),
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => DisputeData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    ledgerLineId: ledgerLineId ?? this.ledgerLineId,
    raisedByMemberId: raisedByMemberId ?? this.raisedByMemberId,
    reasonCode: reasonCode ?? this.reasonCode,
    voiceTranscript: voiceTranscript.present
        ? voiceTranscript.value
        : this.voiceTranscript,
    claimedUnits: claimedUnits.present ? claimedUnits.value : this.claimedUnits,
    status: status ?? this.status,
    resolutionNote: resolutionNote.present
        ? resolutionNote.value
        : this.resolutionNote,
    resolvedBy: resolvedBy.present ? resolvedBy.value : this.resolvedBy,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  DisputeData copyWithCompanion(DisputesCompanion data) {
    return DisputeData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      ledgerLineId: data.ledgerLineId.present
          ? data.ledgerLineId.value
          : this.ledgerLineId,
      raisedByMemberId: data.raisedByMemberId.present
          ? data.raisedByMemberId.value
          : this.raisedByMemberId,
      reasonCode: data.reasonCode.present
          ? data.reasonCode.value
          : this.reasonCode,
      voiceTranscript: data.voiceTranscript.present
          ? data.voiceTranscript.value
          : this.voiceTranscript,
      claimedUnits: data.claimedUnits.present
          ? data.claimedUnits.value
          : this.claimedUnits,
      status: data.status.present ? data.status.value : this.status,
      resolutionNote: data.resolutionNote.present
          ? data.resolutionNote.value
          : this.resolutionNote,
      resolvedBy: data.resolvedBy.present
          ? data.resolvedBy.value
          : this.resolvedBy,
      resolvedAt: data.resolvedAt.present
          ? data.resolvedAt.value
          : this.resolvedAt,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DisputeData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('ledgerLineId: $ledgerLineId, ')
          ..write('raisedByMemberId: $raisedByMemberId, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('voiceTranscript: $voiceTranscript, ')
          ..write('claimedUnits: $claimedUnits, ')
          ..write('status: $status, ')
          ..write('resolutionNote: $resolutionNote, ')
          ..write('resolvedBy: $resolvedBy, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    ledgerLineId,
    raisedByMemberId,
    reasonCode,
    voiceTranscript,
    claimedUnits,
    status,
    resolutionNote,
    resolvedBy,
    resolvedAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DisputeData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.ledgerLineId == this.ledgerLineId &&
          other.raisedByMemberId == this.raisedByMemberId &&
          other.reasonCode == this.reasonCode &&
          other.voiceTranscript == this.voiceTranscript &&
          other.claimedUnits == this.claimedUnits &&
          other.status == this.status &&
          other.resolutionNote == this.resolutionNote &&
          other.resolvedBy == this.resolvedBy &&
          other.resolvedAt == this.resolvedAt &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class DisputesCompanion extends UpdateCompanion<DisputeData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> ledgerLineId;
  final Value<String> raisedByMemberId;
  final Value<String> reasonCode;
  final Value<String?> voiceTranscript;
  final Value<int?> claimedUnits;
  final Value<String> status;
  final Value<String?> resolutionNote;
  final Value<String?> resolvedBy;
  final Value<int?> resolvedAt;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const DisputesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.ledgerLineId = const Value.absent(),
    this.raisedByMemberId = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.voiceTranscript = const Value.absent(),
    this.claimedUnits = const Value.absent(),
    this.status = const Value.absent(),
    this.resolutionNote = const Value.absent(),
    this.resolvedBy = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DisputesCompanion.insert({
    required String id,
    required String groupId,
    required String ledgerLineId,
    required String raisedByMemberId,
    required String reasonCode,
    this.voiceTranscript = const Value.absent(),
    this.claimedUnits = const Value.absent(),
    required String status,
    this.resolutionNote = const Value.absent(),
    this.resolvedBy = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       ledgerLineId = Value(ledgerLineId),
       raisedByMemberId = Value(raisedByMemberId),
       reasonCode = Value(reasonCode),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<DisputeData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? ledgerLineId,
    Expression<String>? raisedByMemberId,
    Expression<String>? reasonCode,
    Expression<String>? voiceTranscript,
    Expression<int>? claimedUnits,
    Expression<String>? status,
    Expression<String>? resolutionNote,
    Expression<String>? resolvedBy,
    Expression<int>? resolvedAt,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (ledgerLineId != null) 'ledger_line_id': ledgerLineId,
      if (raisedByMemberId != null) 'raised_by_member_id': raisedByMemberId,
      if (reasonCode != null) 'reason_code': reasonCode,
      if (voiceTranscript != null) 'voice_transcript': voiceTranscript,
      if (claimedUnits != null) 'claimed_units': claimedUnits,
      if (status != null) 'status': status,
      if (resolutionNote != null) 'resolution_note': resolutionNote,
      if (resolvedBy != null) 'resolved_by': resolvedBy,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DisputesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? ledgerLineId,
    Value<String>? raisedByMemberId,
    Value<String>? reasonCode,
    Value<String?>? voiceTranscript,
    Value<int?>? claimedUnits,
    Value<String>? status,
    Value<String?>? resolutionNote,
    Value<String?>? resolvedBy,
    Value<int?>? resolvedAt,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return DisputesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      ledgerLineId: ledgerLineId ?? this.ledgerLineId,
      raisedByMemberId: raisedByMemberId ?? this.raisedByMemberId,
      reasonCode: reasonCode ?? this.reasonCode,
      voiceTranscript: voiceTranscript ?? this.voiceTranscript,
      claimedUnits: claimedUnits ?? this.claimedUnits,
      status: status ?? this.status,
      resolutionNote: resolutionNote ?? this.resolutionNote,
      resolvedBy: resolvedBy ?? this.resolvedBy,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (ledgerLineId.present) {
      map['ledger_line_id'] = Variable<String>(ledgerLineId.value);
    }
    if (raisedByMemberId.present) {
      map['raised_by_member_id'] = Variable<String>(raisedByMemberId.value);
    }
    if (reasonCode.present) {
      map['reason_code'] = Variable<String>(reasonCode.value);
    }
    if (voiceTranscript.present) {
      map['voice_transcript'] = Variable<String>(voiceTranscript.value);
    }
    if (claimedUnits.present) {
      map['claimed_units'] = Variable<int>(claimedUnits.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (resolutionNote.present) {
      map['resolution_note'] = Variable<String>(resolutionNote.value);
    }
    if (resolvedBy.present) {
      map['resolved_by'] = Variable<String>(resolvedBy.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<int>(resolvedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DisputesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('ledgerLineId: $ledgerLineId, ')
          ..write('raisedByMemberId: $raisedByMemberId, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('voiceTranscript: $voiceTranscript, ')
          ..write('claimedUnits: $claimedUnits, ')
          ..write('status: $status, ')
          ..write('resolutionNote: $resolutionNote, ')
          ..write('resolvedBy: $resolvedBy, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ApprovalsTable extends Approvals
    with TableInfo<$ApprovalsTable, ApprovalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ApprovalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ledgerIdMeta = const VerificationMeta(
    'ledgerId',
  );
  @override
  late final GeneratedColumn<String> ledgerId = GeneratedColumn<String>(
    'ledger_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleAtApprovalMeta = const VerificationMeta(
    'roleAtApproval',
  );
  @override
  late final GeneratedColumn<String> roleAtApproval = GeneratedColumn<String>(
    'role_at_approval',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decisionMeta = const VerificationMeta(
    'decision',
  );
  @override
  late final GeneratedColumn<String> decision = GeneratedColumn<String>(
    'decision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinVerifiedMeta = const VerificationMeta(
    'pinVerified',
  );
  @override
  late final GeneratedColumn<bool> pinVerified = GeneratedColumn<bool>(
    'pin_verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pin_verified" IN (0, 1))',
    ),
  );
  static const VerificationMeta _decidedAtMeta = const VerificationMeta(
    'decidedAt',
  );
  @override
  late final GeneratedColumn<int> decidedAt = GeneratedColumn<int>(
    'decided_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    ledgerId,
    profileId,
    roleAtApproval,
    decision,
    pinVerified,
    decidedAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'approvals';
  @override
  VerificationContext validateIntegrity(
    Insertable<ApprovalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('ledger_id')) {
      context.handle(
        _ledgerIdMeta,
        ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('role_at_approval')) {
      context.handle(
        _roleAtApprovalMeta,
        roleAtApproval.isAcceptableOrUnknown(
          data['role_at_approval']!,
          _roleAtApprovalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_roleAtApprovalMeta);
    }
    if (data.containsKey('decision')) {
      context.handle(
        _decisionMeta,
        decision.isAcceptableOrUnknown(data['decision']!, _decisionMeta),
      );
    } else if (isInserting) {
      context.missing(_decisionMeta);
    }
    if (data.containsKey('pin_verified')) {
      context.handle(
        _pinVerifiedMeta,
        pinVerified.isAcceptableOrUnknown(
          data['pin_verified']!,
          _pinVerifiedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pinVerifiedMeta);
    }
    if (data.containsKey('decided_at')) {
      context.handle(
        _decidedAtMeta,
        decidedAt.isAcceptableOrUnknown(data['decided_at']!, _decidedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_decidedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ledgerId, profileId, roleAtApproval},
  ];
  @override
  ApprovalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ApprovalData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      ledgerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ledger_id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      roleAtApproval: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_at_approval'],
      )!,
      decision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decision'],
      )!,
      pinVerified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pin_verified'],
      )!,
      decidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}decided_at'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $ApprovalsTable createAlias(String alias) {
    return $ApprovalsTable(attachedDatabase, alias);
  }
}

class ApprovalData extends DataClass implements Insertable<ApprovalData> {
  final String id;
  final String groupId;
  final String ledgerId;
  final String profileId;
  final String roleAtApproval;
  final String decision;
  final bool pinVerified;
  final int decidedAt;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const ApprovalData({
    required this.id,
    required this.groupId,
    required this.ledgerId,
    required this.profileId,
    required this.roleAtApproval,
    required this.decision,
    required this.pinVerified,
    required this.decidedAt,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['ledger_id'] = Variable<String>(ledgerId);
    map['profile_id'] = Variable<String>(profileId);
    map['role_at_approval'] = Variable<String>(roleAtApproval);
    map['decision'] = Variable<String>(decision);
    map['pin_verified'] = Variable<bool>(pinVerified);
    map['decided_at'] = Variable<int>(decidedAt);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  ApprovalsCompanion toCompanion(bool nullToAbsent) {
    return ApprovalsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      ledgerId: Value(ledgerId),
      profileId: Value(profileId),
      roleAtApproval: Value(roleAtApproval),
      decision: Value(decision),
      pinVerified: Value(pinVerified),
      decidedAt: Value(decidedAt),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory ApprovalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ApprovalData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      ledgerId: serializer.fromJson<String>(json['ledgerId']),
      profileId: serializer.fromJson<String>(json['profileId']),
      roleAtApproval: serializer.fromJson<String>(json['roleAtApproval']),
      decision: serializer.fromJson<String>(json['decision']),
      pinVerified: serializer.fromJson<bool>(json['pinVerified']),
      decidedAt: serializer.fromJson<int>(json['decidedAt']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'ledgerId': serializer.toJson<String>(ledgerId),
      'profileId': serializer.toJson<String>(profileId),
      'roleAtApproval': serializer.toJson<String>(roleAtApproval),
      'decision': serializer.toJson<String>(decision),
      'pinVerified': serializer.toJson<bool>(pinVerified),
      'decidedAt': serializer.toJson<int>(decidedAt),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  ApprovalData copyWith({
    String? id,
    String? groupId,
    String? ledgerId,
    String? profileId,
    String? roleAtApproval,
    String? decision,
    bool? pinVerified,
    int? decidedAt,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => ApprovalData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    ledgerId: ledgerId ?? this.ledgerId,
    profileId: profileId ?? this.profileId,
    roleAtApproval: roleAtApproval ?? this.roleAtApproval,
    decision: decision ?? this.decision,
    pinVerified: pinVerified ?? this.pinVerified,
    decidedAt: decidedAt ?? this.decidedAt,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  ApprovalData copyWithCompanion(ApprovalsCompanion data) {
    return ApprovalData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      roleAtApproval: data.roleAtApproval.present
          ? data.roleAtApproval.value
          : this.roleAtApproval,
      decision: data.decision.present ? data.decision.value : this.decision,
      pinVerified: data.pinVerified.present
          ? data.pinVerified.value
          : this.pinVerified,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ApprovalData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('profileId: $profileId, ')
          ..write('roleAtApproval: $roleAtApproval, ')
          ..write('decision: $decision, ')
          ..write('pinVerified: $pinVerified, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    ledgerId,
    profileId,
    roleAtApproval,
    decision,
    pinVerified,
    decidedAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ApprovalData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.ledgerId == this.ledgerId &&
          other.profileId == this.profileId &&
          other.roleAtApproval == this.roleAtApproval &&
          other.decision == this.decision &&
          other.pinVerified == this.pinVerified &&
          other.decidedAt == this.decidedAt &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class ApprovalsCompanion extends UpdateCompanion<ApprovalData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> ledgerId;
  final Value<String> profileId;
  final Value<String> roleAtApproval;
  final Value<String> decision;
  final Value<bool> pinVerified;
  final Value<int> decidedAt;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const ApprovalsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.profileId = const Value.absent(),
    this.roleAtApproval = const Value.absent(),
    this.decision = const Value.absent(),
    this.pinVerified = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ApprovalsCompanion.insert({
    required String id,
    required String groupId,
    required String ledgerId,
    required String profileId,
    required String roleAtApproval,
    required String decision,
    required bool pinVerified,
    required int decidedAt,
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       ledgerId = Value(ledgerId),
       profileId = Value(profileId),
       roleAtApproval = Value(roleAtApproval),
       decision = Value(decision),
       pinVerified = Value(pinVerified),
       decidedAt = Value(decidedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<ApprovalData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? ledgerId,
    Expression<String>? profileId,
    Expression<String>? roleAtApproval,
    Expression<String>? decision,
    Expression<bool>? pinVerified,
    Expression<int>? decidedAt,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (profileId != null) 'profile_id': profileId,
      if (roleAtApproval != null) 'role_at_approval': roleAtApproval,
      if (decision != null) 'decision': decision,
      if (pinVerified != null) 'pin_verified': pinVerified,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ApprovalsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? ledgerId,
    Value<String>? profileId,
    Value<String>? roleAtApproval,
    Value<String>? decision,
    Value<bool>? pinVerified,
    Value<int>? decidedAt,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return ApprovalsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      ledgerId: ledgerId ?? this.ledgerId,
      profileId: profileId ?? this.profileId,
      roleAtApproval: roleAtApproval ?? this.roleAtApproval,
      decision: decision ?? this.decision,
      pinVerified: pinVerified ?? this.pinVerified,
      decidedAt: decidedAt ?? this.decidedAt,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<String>(ledgerId.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (roleAtApproval.present) {
      map['role_at_approval'] = Variable<String>(roleAtApproval.value);
    }
    if (decision.present) {
      map['decision'] = Variable<String>(decision.value);
    }
    if (pinVerified.present) {
      map['pin_verified'] = Variable<bool>(pinVerified.value);
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<int>(decidedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ApprovalsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('profileId: $profileId, ')
          ..write('roleAtApproval: $roleAtApproval, ')
          ..write('decision: $decision, ')
          ..write('pinVerified: $pinVerified, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PayoutBatchesTable extends PayoutBatches
    with TableInfo<$PayoutBatchesTable, PayoutBatchData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayoutBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ledgerIdMeta = const VerificationMeta(
    'ledgerId',
  );
  @override
  late final GeneratedColumn<String> ledgerId = GeneratedColumn<String>(
    'ledger_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    ledgerId,
    status,
    provider,
    idempotencyKey,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payout_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<PayoutBatchData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('ledger_id')) {
      context.handle(
        _ledgerIdMeta,
        ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    } else if (isInserting) {
      context.missing(_providerMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PayoutBatchData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PayoutBatchData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      ledgerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ledger_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $PayoutBatchesTable createAlias(String alias) {
    return $PayoutBatchesTable(attachedDatabase, alias);
  }
}

class PayoutBatchData extends DataClass implements Insertable<PayoutBatchData> {
  final String id;
  final String groupId;
  final String ledgerId;
  final String status;
  final String provider;
  final String idempotencyKey;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const PayoutBatchData({
    required this.id,
    required this.groupId,
    required this.ledgerId,
    required this.status,
    required this.provider,
    required this.idempotencyKey,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['ledger_id'] = Variable<String>(ledgerId);
    map['status'] = Variable<String>(status);
    map['provider'] = Variable<String>(provider);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  PayoutBatchesCompanion toCompanion(bool nullToAbsent) {
    return PayoutBatchesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      ledgerId: Value(ledgerId),
      status: Value(status),
      provider: Value(provider),
      idempotencyKey: Value(idempotencyKey),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory PayoutBatchData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PayoutBatchData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      ledgerId: serializer.fromJson<String>(json['ledgerId']),
      status: serializer.fromJson<String>(json['status']),
      provider: serializer.fromJson<String>(json['provider']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'ledgerId': serializer.toJson<String>(ledgerId),
      'status': serializer.toJson<String>(status),
      'provider': serializer.toJson<String>(provider),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  PayoutBatchData copyWith({
    String? id,
    String? groupId,
    String? ledgerId,
    String? status,
    String? provider,
    String? idempotencyKey,
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => PayoutBatchData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    ledgerId: ledgerId ?? this.ledgerId,
    status: status ?? this.status,
    provider: provider ?? this.provider,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  PayoutBatchData copyWithCompanion(PayoutBatchesCompanion data) {
    return PayoutBatchData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      status: data.status.present ? data.status.value : this.status,
      provider: data.provider.present ? data.provider.value : this.provider,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PayoutBatchData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('status: $status, ')
          ..write('provider: $provider, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    ledgerId,
    status,
    provider,
    idempotencyKey,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PayoutBatchData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.ledgerId == this.ledgerId &&
          other.status == this.status &&
          other.provider == this.provider &&
          other.idempotencyKey == this.idempotencyKey &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class PayoutBatchesCompanion extends UpdateCompanion<PayoutBatchData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> ledgerId;
  final Value<String> status;
  final Value<String> provider;
  final Value<String> idempotencyKey;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const PayoutBatchesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.status = const Value.absent(),
    this.provider = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PayoutBatchesCompanion.insert({
    required String id,
    required String groupId,
    required String ledgerId,
    required String status,
    required String provider,
    required String idempotencyKey,
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       ledgerId = Value(ledgerId),
       status = Value(status),
       provider = Value(provider),
       idempotencyKey = Value(idempotencyKey),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<PayoutBatchData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? ledgerId,
    Expression<String>? status,
    Expression<String>? provider,
    Expression<String>? idempotencyKey,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (status != null) 'status': status,
      if (provider != null) 'provider': provider,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PayoutBatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? ledgerId,
    Value<String>? status,
    Value<String>? provider,
    Value<String>? idempotencyKey,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return PayoutBatchesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      ledgerId: ledgerId ?? this.ledgerId,
      status: status ?? this.status,
      provider: provider ?? this.provider,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<String>(ledgerId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayoutBatchesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('status: $status, ')
          ..write('provider: $provider, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PayoutTxnsTable extends PayoutTxns
    with TableInfo<$PayoutTxnsTable, PayoutTxnData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayoutTxnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerRefMeta = const VerificationMeta(
    'providerRef',
  );
  @override
  late final GeneratedColumn<String> providerRef = GeneratedColumn<String>(
    'provider_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptSpokenAtMeta = const VerificationMeta(
    'receiptSpokenAt',
  );
  @override
  late final GeneratedColumn<int> receiptSpokenAt = GeneratedColumn<int>(
    'receipt_spoken_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    batchId,
    memberId,
    amountPaise,
    status,
    providerRef,
    attempts,
    lastError,
    receiptSpokenAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payout_txns';
  @override
  VerificationContext validateIntegrity(
    Insertable<PayoutTxnData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_batchIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('provider_ref')) {
      context.handle(
        _providerRefMeta,
        providerRef.isAcceptableOrUnknown(
          data['provider_ref']!,
          _providerRefMeta,
        ),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('receipt_spoken_at')) {
      context.handle(
        _receiptSpokenAtMeta,
        receiptSpokenAt.isAcceptableOrUnknown(
          data['receipt_spoken_at']!,
          _receiptSpokenAtMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PayoutTxnData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PayoutTxnData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      providerRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_ref'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      receiptSpokenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receipt_spoken_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $PayoutTxnsTable createAlias(String alias) {
    return $PayoutTxnsTable(attachedDatabase, alias);
  }
}

class PayoutTxnData extends DataClass implements Insertable<PayoutTxnData> {
  final String id;
  final String groupId;
  final String batchId;
  final String memberId;
  final int amountPaise;
  final String status;
  final String? providerRef;
  final int attempts;
  final String? lastError;
  final int? receiptSpokenAt;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const PayoutTxnData({
    required this.id,
    required this.groupId,
    required this.batchId,
    required this.memberId,
    required this.amountPaise,
    required this.status,
    this.providerRef,
    required this.attempts,
    this.lastError,
    this.receiptSpokenAt,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['batch_id'] = Variable<String>(batchId);
    map['member_id'] = Variable<String>(memberId);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || providerRef != null) {
      map['provider_ref'] = Variable<String>(providerRef);
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || receiptSpokenAt != null) {
      map['receipt_spoken_at'] = Variable<int>(receiptSpokenAt);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  PayoutTxnsCompanion toCompanion(bool nullToAbsent) {
    return PayoutTxnsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      batchId: Value(batchId),
      memberId: Value(memberId),
      amountPaise: Value(amountPaise),
      status: Value(status),
      providerRef: providerRef == null && nullToAbsent
          ? const Value.absent()
          : Value(providerRef),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      receiptSpokenAt: receiptSpokenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptSpokenAt),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory PayoutTxnData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PayoutTxnData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      batchId: serializer.fromJson<String>(json['batchId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      status: serializer.fromJson<String>(json['status']),
      providerRef: serializer.fromJson<String?>(json['providerRef']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      receiptSpokenAt: serializer.fromJson<int?>(json['receiptSpokenAt']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'batchId': serializer.toJson<String>(batchId),
      'memberId': serializer.toJson<String>(memberId),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'status': serializer.toJson<String>(status),
      'providerRef': serializer.toJson<String?>(providerRef),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'receiptSpokenAt': serializer.toJson<int?>(receiptSpokenAt),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  PayoutTxnData copyWith({
    String? id,
    String? groupId,
    String? batchId,
    String? memberId,
    int? amountPaise,
    String? status,
    Value<String?> providerRef = const Value.absent(),
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    Value<int?> receiptSpokenAt = const Value.absent(),
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => PayoutTxnData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    batchId: batchId ?? this.batchId,
    memberId: memberId ?? this.memberId,
    amountPaise: amountPaise ?? this.amountPaise,
    status: status ?? this.status,
    providerRef: providerRef.present ? providerRef.value : this.providerRef,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    receiptSpokenAt: receiptSpokenAt.present
        ? receiptSpokenAt.value
        : this.receiptSpokenAt,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  PayoutTxnData copyWithCompanion(PayoutTxnsCompanion data) {
    return PayoutTxnData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      status: data.status.present ? data.status.value : this.status,
      providerRef: data.providerRef.present
          ? data.providerRef.value
          : this.providerRef,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      receiptSpokenAt: data.receiptSpokenAt.present
          ? data.receiptSpokenAt.value
          : this.receiptSpokenAt,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PayoutTxnData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('batchId: $batchId, ')
          ..write('memberId: $memberId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('status: $status, ')
          ..write('providerRef: $providerRef, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('receiptSpokenAt: $receiptSpokenAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    batchId,
    memberId,
    amountPaise,
    status,
    providerRef,
    attempts,
    lastError,
    receiptSpokenAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PayoutTxnData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.batchId == this.batchId &&
          other.memberId == this.memberId &&
          other.amountPaise == this.amountPaise &&
          other.status == this.status &&
          other.providerRef == this.providerRef &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.receiptSpokenAt == this.receiptSpokenAt &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class PayoutTxnsCompanion extends UpdateCompanion<PayoutTxnData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> batchId;
  final Value<String> memberId;
  final Value<int> amountPaise;
  final Value<String> status;
  final Value<String?> providerRef;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<int?> receiptSpokenAt;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const PayoutTxnsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.batchId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.status = const Value.absent(),
    this.providerRef = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.receiptSpokenAt = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PayoutTxnsCompanion.insert({
    required String id,
    required String groupId,
    required String batchId,
    required String memberId,
    required int amountPaise,
    required String status,
    this.providerRef = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.receiptSpokenAt = const Value.absent(),
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       batchId = Value(batchId),
       memberId = Value(memberId),
       amountPaise = Value(amountPaise),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<PayoutTxnData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? batchId,
    Expression<String>? memberId,
    Expression<int>? amountPaise,
    Expression<String>? status,
    Expression<String>? providerRef,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<int>? receiptSpokenAt,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (batchId != null) 'batch_id': batchId,
      if (memberId != null) 'member_id': memberId,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (status != null) 'status': status,
      if (providerRef != null) 'provider_ref': providerRef,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (receiptSpokenAt != null) 'receipt_spoken_at': receiptSpokenAt,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PayoutTxnsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? batchId,
    Value<String>? memberId,
    Value<int>? amountPaise,
    Value<String>? status,
    Value<String?>? providerRef,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<int?>? receiptSpokenAt,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return PayoutTxnsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      batchId: batchId ?? this.batchId,
      memberId: memberId ?? this.memberId,
      amountPaise: amountPaise ?? this.amountPaise,
      status: status ?? this.status,
      providerRef: providerRef ?? this.providerRef,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      receiptSpokenAt: receiptSpokenAt ?? this.receiptSpokenAt,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (providerRef.present) {
      map['provider_ref'] = Variable<String>(providerRef.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (receiptSpokenAt.present) {
      map['receipt_spoken_at'] = Variable<int>(receiptSpokenAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayoutTxnsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('batchId: $batchId, ')
          ..write('memberId: $memberId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('status: $status, ')
          ..write('providerRef: $providerRef, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('receiptSpokenAt: $receiptSpokenAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnnouncementsTable extends Announcements
    with TableInfo<$AnnouncementsTable, AnnouncementData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnouncementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorProfileIdMeta = const VerificationMeta(
    'authorProfileId',
  );
  @override
  late final GeneratedColumn<String> authorProfileId = GeneratedColumn<String>(
    'author_profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textTaMeta = const VerificationMeta('textTa');
  @override
  late final GeneratedColumn<String> textTa = GeneratedColumn<String>(
    'text_ta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textEnMeta = const VerificationMeta('textEn');
  @override
  late final GeneratedColumn<String> textEn = GeneratedColumn<String>(
    'text_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioRefMeta = const VerificationMeta(
    'audioRef',
  );
  @override
  late final GeneratedColumn<String> audioRef = GeneratedColumn<String>(
    'audio_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    authorProfileId,
    textTa,
    textEn,
    audioRef,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'announcements';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnnouncementData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('author_profile_id')) {
      context.handle(
        _authorProfileIdMeta,
        authorProfileId.isAcceptableOrUnknown(
          data['author_profile_id']!,
          _authorProfileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorProfileIdMeta);
    }
    if (data.containsKey('text_ta')) {
      context.handle(
        _textTaMeta,
        textTa.isAcceptableOrUnknown(data['text_ta']!, _textTaMeta),
      );
    } else if (isInserting) {
      context.missing(_textTaMeta);
    }
    if (data.containsKey('text_en')) {
      context.handle(
        _textEnMeta,
        textEn.isAcceptableOrUnknown(data['text_en']!, _textEnMeta),
      );
    } else if (isInserting) {
      context.missing(_textEnMeta);
    }
    if (data.containsKey('audio_ref')) {
      context.handle(
        _audioRefMeta,
        audioRef.isAcceptableOrUnknown(data['audio_ref']!, _audioRefMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnnouncementData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnnouncementData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      authorProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_profile_id'],
      )!,
      textTa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_ta'],
      )!,
      textEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_en'],
      )!,
      audioRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_ref'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $AnnouncementsTable createAlias(String alias) {
    return $AnnouncementsTable(attachedDatabase, alias);
  }
}

class AnnouncementData extends DataClass
    implements Insertable<AnnouncementData> {
  final String id;
  final String groupId;
  final String authorProfileId;
  final String textTa;
  final String textEn;
  final String? audioRef;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const AnnouncementData({
    required this.id,
    required this.groupId,
    required this.authorProfileId,
    required this.textTa,
    required this.textEn,
    this.audioRef,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['author_profile_id'] = Variable<String>(authorProfileId);
    map['text_ta'] = Variable<String>(textTa);
    map['text_en'] = Variable<String>(textEn);
    if (!nullToAbsent || audioRef != null) {
      map['audio_ref'] = Variable<String>(audioRef);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  AnnouncementsCompanion toCompanion(bool nullToAbsent) {
    return AnnouncementsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      authorProfileId: Value(authorProfileId),
      textTa: Value(textTa),
      textEn: Value(textEn),
      audioRef: audioRef == null && nullToAbsent
          ? const Value.absent()
          : Value(audioRef),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory AnnouncementData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnnouncementData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      authorProfileId: serializer.fromJson<String>(json['authorProfileId']),
      textTa: serializer.fromJson<String>(json['textTa']),
      textEn: serializer.fromJson<String>(json['textEn']),
      audioRef: serializer.fromJson<String?>(json['audioRef']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'authorProfileId': serializer.toJson<String>(authorProfileId),
      'textTa': serializer.toJson<String>(textTa),
      'textEn': serializer.toJson<String>(textEn),
      'audioRef': serializer.toJson<String?>(audioRef),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  AnnouncementData copyWith({
    String? id,
    String? groupId,
    String? authorProfileId,
    String? textTa,
    String? textEn,
    Value<String?> audioRef = const Value.absent(),
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => AnnouncementData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    authorProfileId: authorProfileId ?? this.authorProfileId,
    textTa: textTa ?? this.textTa,
    textEn: textEn ?? this.textEn,
    audioRef: audioRef.present ? audioRef.value : this.audioRef,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  AnnouncementData copyWithCompanion(AnnouncementsCompanion data) {
    return AnnouncementData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      authorProfileId: data.authorProfileId.present
          ? data.authorProfileId.value
          : this.authorProfileId,
      textTa: data.textTa.present ? data.textTa.value : this.textTa,
      textEn: data.textEn.present ? data.textEn.value : this.textEn,
      audioRef: data.audioRef.present ? data.audioRef.value : this.audioRef,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnnouncementData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('authorProfileId: $authorProfileId, ')
          ..write('textTa: $textTa, ')
          ..write('textEn: $textEn, ')
          ..write('audioRef: $audioRef, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    authorProfileId,
    textTa,
    textEn,
    audioRef,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnnouncementData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.authorProfileId == this.authorProfileId &&
          other.textTa == this.textTa &&
          other.textEn == this.textEn &&
          other.audioRef == this.audioRef &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class AnnouncementsCompanion extends UpdateCompanion<AnnouncementData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> authorProfileId;
  final Value<String> textTa;
  final Value<String> textEn;
  final Value<String?> audioRef;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const AnnouncementsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.authorProfileId = const Value.absent(),
    this.textTa = const Value.absent(),
    this.textEn = const Value.absent(),
    this.audioRef = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnnouncementsCompanion.insert({
    required String id,
    required String groupId,
    required String authorProfileId,
    required String textTa,
    required String textEn,
    this.audioRef = const Value.absent(),
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       authorProfileId = Value(authorProfileId),
       textTa = Value(textTa),
       textEn = Value(textEn),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<AnnouncementData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? authorProfileId,
    Expression<String>? textTa,
    Expression<String>? textEn,
    Expression<String>? audioRef,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (authorProfileId != null) 'author_profile_id': authorProfileId,
      if (textTa != null) 'text_ta': textTa,
      if (textEn != null) 'text_en': textEn,
      if (audioRef != null) 'audio_ref': audioRef,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnnouncementsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? authorProfileId,
    Value<String>? textTa,
    Value<String>? textEn,
    Value<String?>? audioRef,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return AnnouncementsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      authorProfileId: authorProfileId ?? this.authorProfileId,
      textTa: textTa ?? this.textTa,
      textEn: textEn ?? this.textEn,
      audioRef: audioRef ?? this.audioRef,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (authorProfileId.present) {
      map['author_profile_id'] = Variable<String>(authorProfileId.value);
    }
    if (textTa.present) {
      map['text_ta'] = Variable<String>(textTa.value);
    }
    if (textEn.present) {
      map['text_en'] = Variable<String>(textEn.value);
    }
    if (audioRef.present) {
      map['audio_ref'] = Variable<String>(audioRef.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnnouncementsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('authorProfileId: $authorProfileId, ')
          ..write('textTa: $textTa, ')
          ..write('textEn: $textEn, ')
          ..write('audioRef: $audioRef, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnnouncementReceiptsTable extends AnnouncementReceipts
    with TableInfo<$AnnouncementReceiptsTable, AnnouncementReceiptData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnouncementReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _announcementIdMeta = const VerificationMeta(
    'announcementId',
  );
  @override
  late final GeneratedColumn<String> announcementId = GeneratedColumn<String>(
    'announcement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deliveredAtMeta = const VerificationMeta(
    'deliveredAt',
  );
  @override
  late final GeneratedColumn<int> deliveredAt = GeneratedColumn<int>(
    'delivered_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heardAtMeta = const VerificationMeta(
    'heardAt',
  );
  @override
  late final GeneratedColumn<int> heardAt = GeneratedColumn<int>(
    'heard_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    announcementId,
    memberId,
    deliveredAt,
    heardAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'announcement_receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnnouncementReceiptData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('announcement_id')) {
      context.handle(
        _announcementIdMeta,
        announcementId.isAcceptableOrUnknown(
          data['announcement_id']!,
          _announcementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_announcementIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('delivered_at')) {
      context.handle(
        _deliveredAtMeta,
        deliveredAt.isAcceptableOrUnknown(
          data['delivered_at']!,
          _deliveredAtMeta,
        ),
      );
    }
    if (data.containsKey('heard_at')) {
      context.handle(
        _heardAtMeta,
        heardAt.isAcceptableOrUnknown(data['heard_at']!, _heardAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnnouncementReceiptData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnnouncementReceiptData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      announcementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}announcement_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      deliveredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delivered_at'],
      ),
      heardAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}heard_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
    );
  }

  @override
  $AnnouncementReceiptsTable createAlias(String alias) {
    return $AnnouncementReceiptsTable(attachedDatabase, alias);
  }
}

class AnnouncementReceiptData extends DataClass
    implements Insertable<AnnouncementReceiptData> {
  final String id;
  final String groupId;
  final String announcementId;
  final String memberId;
  final int? deliveredAt;
  final int? heardAt;
  final int version;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String originDeviceId;
  const AnnouncementReceiptData({
    required this.id,
    required this.groupId,
    required this.announcementId,
    required this.memberId,
    this.deliveredAt,
    this.heardAt,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.originDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['announcement_id'] = Variable<String>(announcementId);
    map['member_id'] = Variable<String>(memberId);
    if (!nullToAbsent || deliveredAt != null) {
      map['delivered_at'] = Variable<int>(deliveredAt);
    }
    if (!nullToAbsent || heardAt != null) {
      map['heard_at'] = Variable<int>(heardAt);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['origin_device_id'] = Variable<String>(originDeviceId);
    return map;
  }

  AnnouncementReceiptsCompanion toCompanion(bool nullToAbsent) {
    return AnnouncementReceiptsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      announcementId: Value(announcementId),
      memberId: Value(memberId),
      deliveredAt: deliveredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveredAt),
      heardAt: heardAt == null && nullToAbsent
          ? const Value.absent()
          : Value(heardAt),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      originDeviceId: Value(originDeviceId),
    );
  }

  factory AnnouncementReceiptData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnnouncementReceiptData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      announcementId: serializer.fromJson<String>(json['announcementId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      deliveredAt: serializer.fromJson<int?>(json['deliveredAt']),
      heardAt: serializer.fromJson<int?>(json['heardAt']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'announcementId': serializer.toJson<String>(announcementId),
      'memberId': serializer.toJson<String>(memberId),
      'deliveredAt': serializer.toJson<int?>(deliveredAt),
      'heardAt': serializer.toJson<int?>(heardAt),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
    };
  }

  AnnouncementReceiptData copyWith({
    String? id,
    String? groupId,
    String? announcementId,
    String? memberId,
    Value<int?> deliveredAt = const Value.absent(),
    Value<int?> heardAt = const Value.absent(),
    int? version,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? originDeviceId,
  }) => AnnouncementReceiptData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    announcementId: announcementId ?? this.announcementId,
    memberId: memberId ?? this.memberId,
    deliveredAt: deliveredAt.present ? deliveredAt.value : this.deliveredAt,
    heardAt: heardAt.present ? heardAt.value : this.heardAt,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    originDeviceId: originDeviceId ?? this.originDeviceId,
  );
  AnnouncementReceiptData copyWithCompanion(
    AnnouncementReceiptsCompanion data,
  ) {
    return AnnouncementReceiptData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      announcementId: data.announcementId.present
          ? data.announcementId.value
          : this.announcementId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      deliveredAt: data.deliveredAt.present
          ? data.deliveredAt.value
          : this.deliveredAt,
      heardAt: data.heardAt.present ? data.heardAt.value : this.heardAt,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnnouncementReceiptData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('announcementId: $announcementId, ')
          ..write('memberId: $memberId, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('heardAt: $heardAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    announcementId,
    memberId,
    deliveredAt,
    heardAt,
    version,
    createdAt,
    updatedAt,
    deletedAt,
    originDeviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnnouncementReceiptData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.announcementId == this.announcementId &&
          other.memberId == this.memberId &&
          other.deliveredAt == this.deliveredAt &&
          other.heardAt == this.heardAt &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.originDeviceId == this.originDeviceId);
}

class AnnouncementReceiptsCompanion
    extends UpdateCompanion<AnnouncementReceiptData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> announcementId;
  final Value<String> memberId;
  final Value<int?> deliveredAt;
  final Value<int?> heardAt;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> originDeviceId;
  final Value<int> rowid;
  const AnnouncementReceiptsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.announcementId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.heardAt = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnnouncementReceiptsCompanion.insert({
    required String id,
    required String groupId,
    required String announcementId,
    required String memberId,
    this.deliveredAt = const Value.absent(),
    this.heardAt = const Value.absent(),
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String originDeviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       announcementId = Value(announcementId),
       memberId = Value(memberId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       originDeviceId = Value(originDeviceId);
  static Insertable<AnnouncementReceiptData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? announcementId,
    Expression<String>? memberId,
    Expression<int>? deliveredAt,
    Expression<int>? heardAt,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? originDeviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (announcementId != null) 'announcement_id': announcementId,
      if (memberId != null) 'member_id': memberId,
      if (deliveredAt != null) 'delivered_at': deliveredAt,
      if (heardAt != null) 'heard_at': heardAt,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnnouncementReceiptsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? announcementId,
    Value<String>? memberId,
    Value<int?>? deliveredAt,
    Value<int?>? heardAt,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? originDeviceId,
    Value<int>? rowid,
  }) {
    return AnnouncementReceiptsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      announcementId: announcementId ?? this.announcementId,
      memberId: memberId ?? this.memberId,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      heardAt: heardAt ?? this.heardAt,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (announcementId.present) {
      map['announcement_id'] = Variable<String>(announcementId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (deliveredAt.present) {
      map['delivered_at'] = Variable<int>(deliveredAt.value);
    }
    if (heardAt.present) {
      map['heard_at'] = Variable<int>(heardAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnnouncementReceiptsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('announcementId: $announcementId, ')
          ..write('memberId: $memberId, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('heardAt: $heardAt, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuditLogsTable extends AuditLogs
    with TableInfo<$AuditLogsTable, AuditLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorProfileIdMeta = const VerificationMeta(
    'actorProfileId',
  );
  @override
  late final GeneratedColumn<String> actorProfileId = GeneratedColumn<String>(
    'actor_profile_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actorKindMeta = const VerificationMeta(
    'actorKind',
  );
  @override
  late final GeneratedColumn<String> actorKind = GeneratedColumn<String>(
    'actor_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _beforeJsonMeta = const VerificationMeta(
    'beforeJson',
  );
  @override
  late final GeneratedColumn<String> beforeJson = GeneratedColumn<String>(
    'before_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _afterJsonMeta = const VerificationMeta(
    'afterJson',
  );
  @override
  late final GeneratedColumn<String> afterJson = GeneratedColumn<String>(
    'after_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proposalIdMeta = const VerificationMeta(
    'proposalId',
  );
  @override
  late final GeneratedColumn<String> proposalId = GeneratedColumn<String>(
    'proposal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prevHashMeta = const VerificationMeta(
    'prevHash',
  );
  @override
  late final GeneratedColumn<String> prevHash = GeneratedColumn<String>(
    'prev_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowHashMeta = const VerificationMeta(
    'rowHash',
  );
  @override
  late final GeneratedColumn<String> rowHash = GeneratedColumn<String>(
    'row_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    at,
    actorProfileId,
    actorKind,
    action,
    entity,
    entityId,
    beforeJson,
    afterJson,
    proposalId,
    deviceId,
    prevHash,
    rowHash,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('actor_profile_id')) {
      context.handle(
        _actorProfileIdMeta,
        actorProfileId.isAcceptableOrUnknown(
          data['actor_profile_id']!,
          _actorProfileIdMeta,
        ),
      );
    }
    if (data.containsKey('actor_kind')) {
      context.handle(
        _actorKindMeta,
        actorKind.isAcceptableOrUnknown(data['actor_kind']!, _actorKindMeta),
      );
    } else if (isInserting) {
      context.missing(_actorKindMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('before_json')) {
      context.handle(
        _beforeJsonMeta,
        beforeJson.isAcceptableOrUnknown(data['before_json']!, _beforeJsonMeta),
      );
    }
    if (data.containsKey('after_json')) {
      context.handle(
        _afterJsonMeta,
        afterJson.isAcceptableOrUnknown(data['after_json']!, _afterJsonMeta),
      );
    }
    if (data.containsKey('proposal_id')) {
      context.handle(
        _proposalIdMeta,
        proposalId.isAcceptableOrUnknown(data['proposal_id']!, _proposalIdMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('prev_hash')) {
      context.handle(
        _prevHashMeta,
        prevHash.isAcceptableOrUnknown(data['prev_hash']!, _prevHashMeta),
      );
    } else if (isInserting) {
      context.missing(_prevHashMeta);
    }
    if (data.containsKey('row_hash')) {
      context.handle(
        _rowHashMeta,
        rowHash.isAcceptableOrUnknown(data['row_hash']!, _rowHashMeta),
      );
    } else if (isInserting) {
      context.missing(_rowHashMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      actorProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_profile_id'],
      ),
      actorKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_kind'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      beforeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}before_json'],
      ),
      afterJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}after_json'],
      ),
      proposalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proposal_id'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      prevHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prev_hash'],
      )!,
      rowHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_hash'],
      )!,
    );
  }

  @override
  $AuditLogsTable createAlias(String alias) {
    return $AuditLogsTable(attachedDatabase, alias);
  }
}

class AuditLogData extends DataClass implements Insertable<AuditLogData> {
  final String id;
  final String groupId;
  final int at;
  final String? actorProfileId;
  final String actorKind;
  final String action;
  final String entity;
  final String entityId;
  final String? beforeJson;
  final String? afterJson;
  final String? proposalId;
  final String deviceId;
  final String prevHash;
  final String rowHash;
  const AuditLogData({
    required this.id,
    required this.groupId,
    required this.at,
    this.actorProfileId,
    required this.actorKind,
    required this.action,
    required this.entity,
    required this.entityId,
    this.beforeJson,
    this.afterJson,
    this.proposalId,
    required this.deviceId,
    required this.prevHash,
    required this.rowHash,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['at'] = Variable<int>(at);
    if (!nullToAbsent || actorProfileId != null) {
      map['actor_profile_id'] = Variable<String>(actorProfileId);
    }
    map['actor_kind'] = Variable<String>(actorKind);
    map['action'] = Variable<String>(action);
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<String>(entityId);
    if (!nullToAbsent || beforeJson != null) {
      map['before_json'] = Variable<String>(beforeJson);
    }
    if (!nullToAbsent || afterJson != null) {
      map['after_json'] = Variable<String>(afterJson);
    }
    if (!nullToAbsent || proposalId != null) {
      map['proposal_id'] = Variable<String>(proposalId);
    }
    map['device_id'] = Variable<String>(deviceId);
    map['prev_hash'] = Variable<String>(prevHash);
    map['row_hash'] = Variable<String>(rowHash);
    return map;
  }

  AuditLogsCompanion toCompanion(bool nullToAbsent) {
    return AuditLogsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      at: Value(at),
      actorProfileId: actorProfileId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorProfileId),
      actorKind: Value(actorKind),
      action: Value(action),
      entity: Value(entity),
      entityId: Value(entityId),
      beforeJson: beforeJson == null && nullToAbsent
          ? const Value.absent()
          : Value(beforeJson),
      afterJson: afterJson == null && nullToAbsent
          ? const Value.absent()
          : Value(afterJson),
      proposalId: proposalId == null && nullToAbsent
          ? const Value.absent()
          : Value(proposalId),
      deviceId: Value(deviceId),
      prevHash: Value(prevHash),
      rowHash: Value(rowHash),
    );
  }

  factory AuditLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditLogData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      at: serializer.fromJson<int>(json['at']),
      actorProfileId: serializer.fromJson<String?>(json['actorProfileId']),
      actorKind: serializer.fromJson<String>(json['actorKind']),
      action: serializer.fromJson<String>(json['action']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      beforeJson: serializer.fromJson<String?>(json['beforeJson']),
      afterJson: serializer.fromJson<String?>(json['afterJson']),
      proposalId: serializer.fromJson<String?>(json['proposalId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      prevHash: serializer.fromJson<String>(json['prevHash']),
      rowHash: serializer.fromJson<String>(json['rowHash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'at': serializer.toJson<int>(at),
      'actorProfileId': serializer.toJson<String?>(actorProfileId),
      'actorKind': serializer.toJson<String>(actorKind),
      'action': serializer.toJson<String>(action),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'beforeJson': serializer.toJson<String?>(beforeJson),
      'afterJson': serializer.toJson<String?>(afterJson),
      'proposalId': serializer.toJson<String?>(proposalId),
      'deviceId': serializer.toJson<String>(deviceId),
      'prevHash': serializer.toJson<String>(prevHash),
      'rowHash': serializer.toJson<String>(rowHash),
    };
  }

  AuditLogData copyWith({
    String? id,
    String? groupId,
    int? at,
    Value<String?> actorProfileId = const Value.absent(),
    String? actorKind,
    String? action,
    String? entity,
    String? entityId,
    Value<String?> beforeJson = const Value.absent(),
    Value<String?> afterJson = const Value.absent(),
    Value<String?> proposalId = const Value.absent(),
    String? deviceId,
    String? prevHash,
    String? rowHash,
  }) => AuditLogData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    at: at ?? this.at,
    actorProfileId: actorProfileId.present
        ? actorProfileId.value
        : this.actorProfileId,
    actorKind: actorKind ?? this.actorKind,
    action: action ?? this.action,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    beforeJson: beforeJson.present ? beforeJson.value : this.beforeJson,
    afterJson: afterJson.present ? afterJson.value : this.afterJson,
    proposalId: proposalId.present ? proposalId.value : this.proposalId,
    deviceId: deviceId ?? this.deviceId,
    prevHash: prevHash ?? this.prevHash,
    rowHash: rowHash ?? this.rowHash,
  );
  AuditLogData copyWithCompanion(AuditLogsCompanion data) {
    return AuditLogData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      at: data.at.present ? data.at.value : this.at,
      actorProfileId: data.actorProfileId.present
          ? data.actorProfileId.value
          : this.actorProfileId,
      actorKind: data.actorKind.present ? data.actorKind.value : this.actorKind,
      action: data.action.present ? data.action.value : this.action,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      beforeJson: data.beforeJson.present
          ? data.beforeJson.value
          : this.beforeJson,
      afterJson: data.afterJson.present ? data.afterJson.value : this.afterJson,
      proposalId: data.proposalId.present
          ? data.proposalId.value
          : this.proposalId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      prevHash: data.prevHash.present ? data.prevHash.value : this.prevHash,
      rowHash: data.rowHash.present ? data.rowHash.value : this.rowHash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('at: $at, ')
          ..write('actorProfileId: $actorProfileId, ')
          ..write('actorKind: $actorKind, ')
          ..write('action: $action, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('beforeJson: $beforeJson, ')
          ..write('afterJson: $afterJson, ')
          ..write('proposalId: $proposalId, ')
          ..write('deviceId: $deviceId, ')
          ..write('prevHash: $prevHash, ')
          ..write('rowHash: $rowHash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    at,
    actorProfileId,
    actorKind,
    action,
    entity,
    entityId,
    beforeJson,
    afterJson,
    proposalId,
    deviceId,
    prevHash,
    rowHash,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditLogData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.at == this.at &&
          other.actorProfileId == this.actorProfileId &&
          other.actorKind == this.actorKind &&
          other.action == this.action &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.beforeJson == this.beforeJson &&
          other.afterJson == this.afterJson &&
          other.proposalId == this.proposalId &&
          other.deviceId == this.deviceId &&
          other.prevHash == this.prevHash &&
          other.rowHash == this.rowHash);
}

class AuditLogsCompanion extends UpdateCompanion<AuditLogData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<int> at;
  final Value<String?> actorProfileId;
  final Value<String> actorKind;
  final Value<String> action;
  final Value<String> entity;
  final Value<String> entityId;
  final Value<String?> beforeJson;
  final Value<String?> afterJson;
  final Value<String?> proposalId;
  final Value<String> deviceId;
  final Value<String> prevHash;
  final Value<String> rowHash;
  final Value<int> rowid;
  const AuditLogsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.at = const Value.absent(),
    this.actorProfileId = const Value.absent(),
    this.actorKind = const Value.absent(),
    this.action = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.beforeJson = const Value.absent(),
    this.afterJson = const Value.absent(),
    this.proposalId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.prevHash = const Value.absent(),
    this.rowHash = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuditLogsCompanion.insert({
    required String id,
    required String groupId,
    required int at,
    this.actorProfileId = const Value.absent(),
    required String actorKind,
    required String action,
    required String entity,
    required String entityId,
    this.beforeJson = const Value.absent(),
    this.afterJson = const Value.absent(),
    this.proposalId = const Value.absent(),
    required String deviceId,
    required String prevHash,
    required String rowHash,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       at = Value(at),
       actorKind = Value(actorKind),
       action = Value(action),
       entity = Value(entity),
       entityId = Value(entityId),
       deviceId = Value(deviceId),
       prevHash = Value(prevHash),
       rowHash = Value(rowHash);
  static Insertable<AuditLogData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<int>? at,
    Expression<String>? actorProfileId,
    Expression<String>? actorKind,
    Expression<String>? action,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<String>? beforeJson,
    Expression<String>? afterJson,
    Expression<String>? proposalId,
    Expression<String>? deviceId,
    Expression<String>? prevHash,
    Expression<String>? rowHash,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (at != null) 'at': at,
      if (actorProfileId != null) 'actor_profile_id': actorProfileId,
      if (actorKind != null) 'actor_kind': actorKind,
      if (action != null) 'action': action,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (beforeJson != null) 'before_json': beforeJson,
      if (afterJson != null) 'after_json': afterJson,
      if (proposalId != null) 'proposal_id': proposalId,
      if (deviceId != null) 'device_id': deviceId,
      if (prevHash != null) 'prev_hash': prevHash,
      if (rowHash != null) 'row_hash': rowHash,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuditLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<int>? at,
    Value<String?>? actorProfileId,
    Value<String>? actorKind,
    Value<String>? action,
    Value<String>? entity,
    Value<String>? entityId,
    Value<String?>? beforeJson,
    Value<String?>? afterJson,
    Value<String?>? proposalId,
    Value<String>? deviceId,
    Value<String>? prevHash,
    Value<String>? rowHash,
    Value<int>? rowid,
  }) {
    return AuditLogsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      at: at ?? this.at,
      actorProfileId: actorProfileId ?? this.actorProfileId,
      actorKind: actorKind ?? this.actorKind,
      action: action ?? this.action,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      beforeJson: beforeJson ?? this.beforeJson,
      afterJson: afterJson ?? this.afterJson,
      proposalId: proposalId ?? this.proposalId,
      deviceId: deviceId ?? this.deviceId,
      prevHash: prevHash ?? this.prevHash,
      rowHash: rowHash ?? this.rowHash,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (actorProfileId.present) {
      map['actor_profile_id'] = Variable<String>(actorProfileId.value);
    }
    if (actorKind.present) {
      map['actor_kind'] = Variable<String>(actorKind.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (beforeJson.present) {
      map['before_json'] = Variable<String>(beforeJson.value);
    }
    if (afterJson.present) {
      map['after_json'] = Variable<String>(afterJson.value);
    }
    if (proposalId.present) {
      map['proposal_id'] = Variable<String>(proposalId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (prevHash.present) {
      map['prev_hash'] = Variable<String>(prevHash.value);
    }
    if (rowHash.present) {
      map['row_hash'] = Variable<String>(rowHash.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('at: $at, ')
          ..write('actorProfileId: $actorProfileId, ')
          ..write('actorKind: $actorKind, ')
          ..write('action: $action, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('beforeJson: $beforeJson, ')
          ..write('afterJson: $afterJson, ')
          ..write('proposalId: $proposalId, ')
          ..write('deviceId: $deviceId, ')
          ..write('prevHash: $prevHash, ')
          ..write('rowHash: $rowHash, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CaseMemoriesTable extends CaseMemories
    with TableInfo<$CaseMemoriesTable, CaseMemoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CaseMemoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _turnNoMeta = const VerificationMeta('turnNo');
  @override
  late final GeneratedColumn<int> turnNo = GeneratedColumn<int>(
    'turn_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentJsonMeta = const VerificationMeta(
    'contentJson',
  );
  @override
  late final GeneratedColumn<String> contentJson = GeneratedColumn<String>(
    'content_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    orderId,
    turnNo,
    role,
    contentJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'case_memories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CaseMemoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('turn_no')) {
      context.handle(
        _turnNoMeta,
        turnNo.isAcceptableOrUnknown(data['turn_no']!, _turnNoMeta),
      );
    } else if (isInserting) {
      context.missing(_turnNoMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content_json')) {
      context.handle(
        _contentJsonMeta,
        contentJson.isAcceptableOrUnknown(
          data['content_json']!,
          _contentJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CaseMemoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaseMemoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      turnNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}turn_no'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      contentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CaseMemoriesTable createAlias(String alias) {
    return $CaseMemoriesTable(attachedDatabase, alias);
  }
}

class CaseMemoryData extends DataClass implements Insertable<CaseMemoryData> {
  final String id;
  final String groupId;
  final String orderId;
  final int turnNo;
  final String role;
  final String contentJson;
  final int createdAt;
  const CaseMemoryData({
    required this.id,
    required this.groupId,
    required this.orderId,
    required this.turnNo,
    required this.role,
    required this.contentJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['order_id'] = Variable<String>(orderId);
    map['turn_no'] = Variable<int>(turnNo);
    map['role'] = Variable<String>(role);
    map['content_json'] = Variable<String>(contentJson);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CaseMemoriesCompanion toCompanion(bool nullToAbsent) {
    return CaseMemoriesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      orderId: Value(orderId),
      turnNo: Value(turnNo),
      role: Value(role),
      contentJson: Value(contentJson),
      createdAt: Value(createdAt),
    );
  }

  factory CaseMemoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaseMemoryData(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      turnNo: serializer.fromJson<int>(json['turnNo']),
      role: serializer.fromJson<String>(json['role']),
      contentJson: serializer.fromJson<String>(json['contentJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'orderId': serializer.toJson<String>(orderId),
      'turnNo': serializer.toJson<int>(turnNo),
      'role': serializer.toJson<String>(role),
      'contentJson': serializer.toJson<String>(contentJson),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CaseMemoryData copyWith({
    String? id,
    String? groupId,
    String? orderId,
    int? turnNo,
    String? role,
    String? contentJson,
    int? createdAt,
  }) => CaseMemoryData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    orderId: orderId ?? this.orderId,
    turnNo: turnNo ?? this.turnNo,
    role: role ?? this.role,
    contentJson: contentJson ?? this.contentJson,
    createdAt: createdAt ?? this.createdAt,
  );
  CaseMemoryData copyWithCompanion(CaseMemoriesCompanion data) {
    return CaseMemoryData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      turnNo: data.turnNo.present ? data.turnNo.value : this.turnNo,
      role: data.role.present ? data.role.value : this.role,
      contentJson: data.contentJson.present
          ? data.contentJson.value
          : this.contentJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaseMemoryData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('turnNo: $turnNo, ')
          ..write('role: $role, ')
          ..write('contentJson: $contentJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, groupId, orderId, turnNo, role, contentJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaseMemoryData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.orderId == this.orderId &&
          other.turnNo == this.turnNo &&
          other.role == this.role &&
          other.contentJson == this.contentJson &&
          other.createdAt == this.createdAt);
}

class CaseMemoriesCompanion extends UpdateCompanion<CaseMemoryData> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> orderId;
  final Value<int> turnNo;
  final Value<String> role;
  final Value<String> contentJson;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CaseMemoriesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.turnNo = const Value.absent(),
    this.role = const Value.absent(),
    this.contentJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CaseMemoriesCompanion.insert({
    required String id,
    required String groupId,
    required String orderId,
    required int turnNo,
    required String role,
    required String contentJson,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       orderId = Value(orderId),
       turnNo = Value(turnNo),
       role = Value(role),
       contentJson = Value(contentJson),
       createdAt = Value(createdAt);
  static Insertable<CaseMemoryData> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? orderId,
    Expression<int>? turnNo,
    Expression<String>? role,
    Expression<String>? contentJson,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (orderId != null) 'order_id': orderId,
      if (turnNo != null) 'turn_no': turnNo,
      if (role != null) 'role': role,
      if (contentJson != null) 'content_json': contentJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CaseMemoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? orderId,
    Value<int>? turnNo,
    Value<String>? role,
    Value<String>? contentJson,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CaseMemoriesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      orderId: orderId ?? this.orderId,
      turnNo: turnNo ?? this.turnNo,
      role: role ?? this.role,
      contentJson: contentJson ?? this.contentJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (turnNo.present) {
      map['turn_no'] = Variable<int>(turnNo.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (contentJson.present) {
      map['content_json'] = Variable<String>(contentJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CaseMemoriesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('orderId: $orderId, ')
          ..write('turnNo: $turnNo, ')
          ..write('role: $role, ')
          ..write('contentJson: $contentJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OpLogsTable extends OpLogs with TableInfo<$OpLogsTable, OpLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OpLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
    'base_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opTypeMeta = const VerificationMeta('opType');
  @override
  late final GeneratedColumn<String> opType = GeneratedColumn<String>(
    'op_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    opId,
    deviceId,
    profileId,
    entity,
    entityId,
    baseVersion,
    opType,
    payloadJson,
    createdAt,
    state,
    attempts,
    lastError,
    serverSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'op_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<OpLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baseVersionMeta);
    }
    if (data.containsKey('op_type')) {
      context.handle(
        _opTypeMeta,
        opType.isAcceptableOrUnknown(data['op_type']!, _opTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_opTypeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {opId};
  @override
  OpLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OpLogData(
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_version'],
      )!,
      opType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_type'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
    );
  }

  @override
  $OpLogsTable createAlias(String alias) {
    return $OpLogsTable(attachedDatabase, alias);
  }
}

class OpLogData extends DataClass implements Insertable<OpLogData> {
  final String opId;
  final String deviceId;
  final String profileId;
  final String entity;
  final String entityId;
  final int baseVersion;
  final String opType;
  final String payloadJson;
  final int createdAt;
  final String state;
  final int attempts;
  final String? lastError;
  final int? serverSeq;
  const OpLogData({
    required this.opId,
    required this.deviceId,
    required this.profileId,
    required this.entity,
    required this.entityId,
    required this.baseVersion,
    required this.opType,
    required this.payloadJson,
    required this.createdAt,
    required this.state,
    required this.attempts,
    this.lastError,
    this.serverSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['op_id'] = Variable<String>(opId);
    map['device_id'] = Variable<String>(deviceId);
    map['profile_id'] = Variable<String>(profileId);
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<String>(entityId);
    map['base_version'] = Variable<int>(baseVersion);
    map['op_type'] = Variable<String>(opType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<int>(createdAt);
    map['state'] = Variable<String>(state);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    return map;
  }

  OpLogsCompanion toCompanion(bool nullToAbsent) {
    return OpLogsCompanion(
      opId: Value(opId),
      deviceId: Value(deviceId),
      profileId: Value(profileId),
      entity: Value(entity),
      entityId: Value(entityId),
      baseVersion: Value(baseVersion),
      opType: Value(opType),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      state: Value(state),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
    );
  }

  factory OpLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OpLogData(
      opId: serializer.fromJson<String>(json['opId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      profileId: serializer.fromJson<String>(json['profileId']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      baseVersion: serializer.fromJson<int>(json['baseVersion']),
      opType: serializer.fromJson<String>(json['opType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      state: serializer.fromJson<String>(json['state']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'opId': serializer.toJson<String>(opId),
      'deviceId': serializer.toJson<String>(deviceId),
      'profileId': serializer.toJson<String>(profileId),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'baseVersion': serializer.toJson<int>(baseVersion),
      'opType': serializer.toJson<String>(opType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<int>(createdAt),
      'state': serializer.toJson<String>(state),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'serverSeq': serializer.toJson<int?>(serverSeq),
    };
  }

  OpLogData copyWith({
    String? opId,
    String? deviceId,
    String? profileId,
    String? entity,
    String? entityId,
    int? baseVersion,
    String? opType,
    String? payloadJson,
    int? createdAt,
    String? state,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    Value<int?> serverSeq = const Value.absent(),
  }) => OpLogData(
    opId: opId ?? this.opId,
    deviceId: deviceId ?? this.deviceId,
    profileId: profileId ?? this.profileId,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    baseVersion: baseVersion ?? this.baseVersion,
    opType: opType ?? this.opType,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
    state: state ?? this.state,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
  );
  OpLogData copyWithCompanion(OpLogsCompanion data) {
    return OpLogData(
      opId: data.opId.present ? data.opId.value : this.opId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
      opType: data.opType.present ? data.opType.value : this.opType,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      state: data.state.present ? data.state.value : this.state,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OpLogData(')
          ..write('opId: $opId, ')
          ..write('deviceId: $deviceId, ')
          ..write('profileId: $profileId, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('opType: $opType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('serverSeq: $serverSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    opId,
    deviceId,
    profileId,
    entity,
    entityId,
    baseVersion,
    opType,
    payloadJson,
    createdAt,
    state,
    attempts,
    lastError,
    serverSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OpLogData &&
          other.opId == this.opId &&
          other.deviceId == this.deviceId &&
          other.profileId == this.profileId &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.baseVersion == this.baseVersion &&
          other.opType == this.opType &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.state == this.state &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.serverSeq == this.serverSeq);
}

class OpLogsCompanion extends UpdateCompanion<OpLogData> {
  final Value<String> opId;
  final Value<String> deviceId;
  final Value<String> profileId;
  final Value<String> entity;
  final Value<String> entityId;
  final Value<int> baseVersion;
  final Value<String> opType;
  final Value<String> payloadJson;
  final Value<int> createdAt;
  final Value<String> state;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<int?> serverSeq;
  final Value<int> rowid;
  const OpLogsCompanion({
    this.opId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.profileId = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.opType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OpLogsCompanion.insert({
    required String opId,
    required String deviceId,
    required String profileId,
    required String entity,
    required String entityId,
    required int baseVersion,
    required String opType,
    required String payloadJson,
    required int createdAt,
    required String state,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : opId = Value(opId),
       deviceId = Value(deviceId),
       profileId = Value(profileId),
       entity = Value(entity),
       entityId = Value(entityId),
       baseVersion = Value(baseVersion),
       opType = Value(opType),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt),
       state = Value(state);
  static Insertable<OpLogData> custom({
    Expression<String>? opId,
    Expression<String>? deviceId,
    Expression<String>? profileId,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<int>? baseVersion,
    Expression<String>? opType,
    Expression<String>? payloadJson,
    Expression<int>? createdAt,
    Expression<String>? state,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<int>? serverSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (opId != null) 'op_id': opId,
      if (deviceId != null) 'device_id': deviceId,
      if (profileId != null) 'profile_id': profileId,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (baseVersion != null) 'base_version': baseVersion,
      if (opType != null) 'op_type': opType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (state != null) 'state': state,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OpLogsCompanion copyWith({
    Value<String>? opId,
    Value<String>? deviceId,
    Value<String>? profileId,
    Value<String>? entity,
    Value<String>? entityId,
    Value<int>? baseVersion,
    Value<String>? opType,
    Value<String>? payloadJson,
    Value<int>? createdAt,
    Value<String>? state,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<int?>? serverSeq,
    Value<int>? rowid,
  }) {
    return OpLogsCompanion(
      opId: opId ?? this.opId,
      deviceId: deviceId ?? this.deviceId,
      profileId: profileId ?? this.profileId,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      baseVersion: baseVersion ?? this.baseVersion,
      opType: opType ?? this.opType,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      state: state ?? this.state,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      serverSeq: serverSeq ?? this.serverSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (opType.present) {
      map['op_type'] = Variable<String>(opType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OpLogsCompanion(')
          ..write('opId: $opId, ')
          ..write('deviceId: $deviceId, ')
          ..write('profileId: $profileId, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('opType: $opType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncCursorsTable extends SyncCursors
    with TableInfo<$SyncCursorsTable, SyncCursorData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCursorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPullSeqMeta = const VerificationMeta(
    'lastPullSeq',
  );
  @override
  late final GeneratedColumn<int> lastPullSeq = GeneratedColumn<int>(
    'last_pull_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPushAtMeta = const VerificationMeta(
    'lastPushAt',
  );
  @override
  late final GeneratedColumn<int> lastPushAt = GeneratedColumn<int>(
    'last_push_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPullAtMeta = const VerificationMeta(
    'lastPullAt',
  );
  @override
  late final GeneratedColumn<int> lastPullAt = GeneratedColumn<int>(
    'last_pull_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lastPullSeq,
    lastPushAt,
    lastPullAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_cursors';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCursorData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_pull_seq')) {
      context.handle(
        _lastPullSeqMeta,
        lastPullSeq.isAcceptableOrUnknown(
          data['last_pull_seq']!,
          _lastPullSeqMeta,
        ),
      );
    }
    if (data.containsKey('last_push_at')) {
      context.handle(
        _lastPushAtMeta,
        lastPushAt.isAcceptableOrUnknown(
          data['last_push_at']!,
          _lastPushAtMeta,
        ),
      );
    }
    if (data.containsKey('last_pull_at')) {
      context.handle(
        _lastPullAtMeta,
        lastPullAt.isAcceptableOrUnknown(
          data['last_pull_at']!,
          _lastPullAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncCursorData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCursorData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastPullSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_pull_seq'],
      )!,
      lastPushAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_push_at'],
      ),
      lastPullAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_pull_at'],
      ),
    );
  }

  @override
  $SyncCursorsTable createAlias(String alias) {
    return $SyncCursorsTable(attachedDatabase, alias);
  }
}

class SyncCursorData extends DataClass implements Insertable<SyncCursorData> {
  final int id;
  final int lastPullSeq;
  final int? lastPushAt;
  final int? lastPullAt;
  const SyncCursorData({
    required this.id,
    required this.lastPullSeq,
    this.lastPushAt,
    this.lastPullAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['last_pull_seq'] = Variable<int>(lastPullSeq);
    if (!nullToAbsent || lastPushAt != null) {
      map['last_push_at'] = Variable<int>(lastPushAt);
    }
    if (!nullToAbsent || lastPullAt != null) {
      map['last_pull_at'] = Variable<int>(lastPullAt);
    }
    return map;
  }

  SyncCursorsCompanion toCompanion(bool nullToAbsent) {
    return SyncCursorsCompanion(
      id: Value(id),
      lastPullSeq: Value(lastPullSeq),
      lastPushAt: lastPushAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushAt),
      lastPullAt: lastPullAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullAt),
    );
  }

  factory SyncCursorData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCursorData(
      id: serializer.fromJson<int>(json['id']),
      lastPullSeq: serializer.fromJson<int>(json['lastPullSeq']),
      lastPushAt: serializer.fromJson<int?>(json['lastPushAt']),
      lastPullAt: serializer.fromJson<int?>(json['lastPullAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastPullSeq': serializer.toJson<int>(lastPullSeq),
      'lastPushAt': serializer.toJson<int?>(lastPushAt),
      'lastPullAt': serializer.toJson<int?>(lastPullAt),
    };
  }

  SyncCursorData copyWith({
    int? id,
    int? lastPullSeq,
    Value<int?> lastPushAt = const Value.absent(),
    Value<int?> lastPullAt = const Value.absent(),
  }) => SyncCursorData(
    id: id ?? this.id,
    lastPullSeq: lastPullSeq ?? this.lastPullSeq,
    lastPushAt: lastPushAt.present ? lastPushAt.value : this.lastPushAt,
    lastPullAt: lastPullAt.present ? lastPullAt.value : this.lastPullAt,
  );
  SyncCursorData copyWithCompanion(SyncCursorsCompanion data) {
    return SyncCursorData(
      id: data.id.present ? data.id.value : this.id,
      lastPullSeq: data.lastPullSeq.present
          ? data.lastPullSeq.value
          : this.lastPullSeq,
      lastPushAt: data.lastPushAt.present
          ? data.lastPushAt.value
          : this.lastPushAt,
      lastPullAt: data.lastPullAt.present
          ? data.lastPullAt.value
          : this.lastPullAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorData(')
          ..write('id: $id, ')
          ..write('lastPullSeq: $lastPullSeq, ')
          ..write('lastPushAt: $lastPushAt, ')
          ..write('lastPullAt: $lastPullAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lastPullSeq, lastPushAt, lastPullAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCursorData &&
          other.id == this.id &&
          other.lastPullSeq == this.lastPullSeq &&
          other.lastPushAt == this.lastPushAt &&
          other.lastPullAt == this.lastPullAt);
}

class SyncCursorsCompanion extends UpdateCompanion<SyncCursorData> {
  final Value<int> id;
  final Value<int> lastPullSeq;
  final Value<int?> lastPushAt;
  final Value<int?> lastPullAt;
  const SyncCursorsCompanion({
    this.id = const Value.absent(),
    this.lastPullSeq = const Value.absent(),
    this.lastPushAt = const Value.absent(),
    this.lastPullAt = const Value.absent(),
  });
  SyncCursorsCompanion.insert({
    this.id = const Value.absent(),
    this.lastPullSeq = const Value.absent(),
    this.lastPushAt = const Value.absent(),
    this.lastPullAt = const Value.absent(),
  });
  static Insertable<SyncCursorData> custom({
    Expression<int>? id,
    Expression<int>? lastPullSeq,
    Expression<int>? lastPushAt,
    Expression<int>? lastPullAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastPullSeq != null) 'last_pull_seq': lastPullSeq,
      if (lastPushAt != null) 'last_push_at': lastPushAt,
      if (lastPullAt != null) 'last_pull_at': lastPullAt,
    });
  }

  SyncCursorsCompanion copyWith({
    Value<int>? id,
    Value<int>? lastPullSeq,
    Value<int?>? lastPushAt,
    Value<int?>? lastPullAt,
  }) {
    return SyncCursorsCompanion(
      id: id ?? this.id,
      lastPullSeq: lastPullSeq ?? this.lastPullSeq,
      lastPushAt: lastPushAt ?? this.lastPushAt,
      lastPullAt: lastPullAt ?? this.lastPullAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastPullSeq.present) {
      map['last_pull_seq'] = Variable<int>(lastPullSeq.value);
    }
    if (lastPushAt.present) {
      map['last_push_at'] = Variable<int>(lastPushAt.value);
    }
    if (lastPullAt.present) {
      map['last_pull_at'] = Variable<int>(lastPullAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorsCompanion(')
          ..write('id: $id, ')
          ..write('lastPullSeq: $lastPullSeq, ')
          ..write('lastPushAt: $lastPushAt, ')
          ..write('lastPullAt: $lastPullAt')
          ..write(')'))
        .toString();
  }
}

class $ModelRegistriesTable extends ModelRegistries
    with TableInfo<$ModelRegistriesTable, ModelRegistryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelRegistriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    name,
    kind,
    version,
    sha256,
    path,
    sizeBytes,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_registries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ModelRegistryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  ModelRegistryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelRegistryData(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $ModelRegistriesTable createAlias(String alias) {
    return $ModelRegistriesTable(attachedDatabase, alias);
  }
}

class ModelRegistryData extends DataClass
    implements Insertable<ModelRegistryData> {
  final String name;
  final String kind;
  final String version;
  final String sha256;
  final String path;
  final int sizeBytes;
  final String status;
  const ModelRegistryData({
    required this.name,
    required this.kind,
    required this.version,
    required this.sha256,
    required this.path,
    required this.sizeBytes,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['version'] = Variable<String>(version);
    map['sha256'] = Variable<String>(sha256);
    map['path'] = Variable<String>(path);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['status'] = Variable<String>(status);
    return map;
  }

  ModelRegistriesCompanion toCompanion(bool nullToAbsent) {
    return ModelRegistriesCompanion(
      name: Value(name),
      kind: Value(kind),
      version: Value(version),
      sha256: Value(sha256),
      path: Value(path),
      sizeBytes: Value(sizeBytes),
      status: Value(status),
    );
  }

  factory ModelRegistryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelRegistryData(
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      version: serializer.fromJson<String>(json['version']),
      sha256: serializer.fromJson<String>(json['sha256']),
      path: serializer.fromJson<String>(json['path']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'version': serializer.toJson<String>(version),
      'sha256': serializer.toJson<String>(sha256),
      'path': serializer.toJson<String>(path),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'status': serializer.toJson<String>(status),
    };
  }

  ModelRegistryData copyWith({
    String? name,
    String? kind,
    String? version,
    String? sha256,
    String? path,
    int? sizeBytes,
    String? status,
  }) => ModelRegistryData(
    name: name ?? this.name,
    kind: kind ?? this.kind,
    version: version ?? this.version,
    sha256: sha256 ?? this.sha256,
    path: path ?? this.path,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    status: status ?? this.status,
  );
  ModelRegistryData copyWithCompanion(ModelRegistriesCompanion data) {
    return ModelRegistryData(
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      version: data.version.present ? data.version.value : this.version,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      path: data.path.present ? data.path.value : this.path,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelRegistryData(')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('version: $version, ')
          ..write('sha256: $sha256, ')
          ..write('path: $path, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(name, kind, version, sha256, path, sizeBytes, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelRegistryData &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.version == this.version &&
          other.sha256 == this.sha256 &&
          other.path == this.path &&
          other.sizeBytes == this.sizeBytes &&
          other.status == this.status);
}

class ModelRegistriesCompanion extends UpdateCompanion<ModelRegistryData> {
  final Value<String> name;
  final Value<String> kind;
  final Value<String> version;
  final Value<String> sha256;
  final Value<String> path;
  final Value<int> sizeBytes;
  final Value<String> status;
  final Value<int> rowid;
  const ModelRegistriesCompanion({
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.version = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.path = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ModelRegistriesCompanion.insert({
    required String name,
    required String kind,
    required String version,
    required String sha256,
    required String path,
    required int sizeBytes,
    required String status,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind),
       version = Value(version),
       sha256 = Value(sha256),
       path = Value(path),
       sizeBytes = Value(sizeBytes),
       status = Value(status);
  static Insertable<ModelRegistryData> custom({
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? version,
    Expression<String>? sha256,
    Expression<String>? path,
    Expression<int>? sizeBytes,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (version != null) 'version': version,
      if (sha256 != null) 'sha256': sha256,
      if (path != null) 'path': path,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ModelRegistriesCompanion copyWith({
    Value<String>? name,
    Value<String>? kind,
    Value<String>? version,
    Value<String>? sha256,
    Value<String>? path,
    Value<int>? sizeBytes,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return ModelRegistriesCompanion(
      name: name ?? this.name,
      kind: kind ?? this.kind,
      version: version ?? this.version,
      sha256: sha256 ?? this.sha256,
      path: path ?? this.path,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelRegistriesCompanion(')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('version: $version, ')
          ..write('sha256: $sha256, ')
          ..write('path: $path, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMetricsTable extends LocalMetrics
    with TableInfo<$LocalMetricsTable, LocalMetricData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMetricsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tsMeta = const VerificationMeta('ts');
  @override
  late final GeneratedColumn<int> ts = GeneratedColumn<int>(
    'ts',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _valueMilliMeta = const VerificationMeta(
    'valueMilli',
  );
  @override
  late final GeneratedColumn<int> valueMilli = GeneratedColumn<int>(
    'value_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, ts, name, valueMilli, tagsJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_metrics';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMetricData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ts')) {
      context.handle(_tsMeta, ts.isAcceptableOrUnknown(data['ts']!, _tsMeta));
    } else if (isInserting) {
      context.missing(_tsMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value_milli')) {
      context.handle(
        _valueMilliMeta,
        valueMilli.isAcceptableOrUnknown(data['value_milli']!, _valueMilliMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMilliMeta);
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_tagsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalMetricData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMetricData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ts'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      valueMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_milli'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
    );
  }

  @override
  $LocalMetricsTable createAlias(String alias) {
    return $LocalMetricsTable(attachedDatabase, alias);
  }
}

class LocalMetricData extends DataClass implements Insertable<LocalMetricData> {
  final String id;
  final int ts;
  final String name;
  final int valueMilli;
  final String tagsJson;
  const LocalMetricData({
    required this.id,
    required this.ts,
    required this.name,
    required this.valueMilli,
    required this.tagsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ts'] = Variable<int>(ts);
    map['name'] = Variable<String>(name);
    map['value_milli'] = Variable<int>(valueMilli);
    map['tags_json'] = Variable<String>(tagsJson);
    return map;
  }

  LocalMetricsCompanion toCompanion(bool nullToAbsent) {
    return LocalMetricsCompanion(
      id: Value(id),
      ts: Value(ts),
      name: Value(name),
      valueMilli: Value(valueMilli),
      tagsJson: Value(tagsJson),
    );
  }

  factory LocalMetricData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMetricData(
      id: serializer.fromJson<String>(json['id']),
      ts: serializer.fromJson<int>(json['ts']),
      name: serializer.fromJson<String>(json['name']),
      valueMilli: serializer.fromJson<int>(json['valueMilli']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ts': serializer.toJson<int>(ts),
      'name': serializer.toJson<String>(name),
      'valueMilli': serializer.toJson<int>(valueMilli),
      'tagsJson': serializer.toJson<String>(tagsJson),
    };
  }

  LocalMetricData copyWith({
    String? id,
    int? ts,
    String? name,
    int? valueMilli,
    String? tagsJson,
  }) => LocalMetricData(
    id: id ?? this.id,
    ts: ts ?? this.ts,
    name: name ?? this.name,
    valueMilli: valueMilli ?? this.valueMilli,
    tagsJson: tagsJson ?? this.tagsJson,
  );
  LocalMetricData copyWithCompanion(LocalMetricsCompanion data) {
    return LocalMetricData(
      id: data.id.present ? data.id.value : this.id,
      ts: data.ts.present ? data.ts.value : this.ts,
      name: data.name.present ? data.name.value : this.name,
      valueMilli: data.valueMilli.present
          ? data.valueMilli.value
          : this.valueMilli,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMetricData(')
          ..write('id: $id, ')
          ..write('ts: $ts, ')
          ..write('name: $name, ')
          ..write('valueMilli: $valueMilli, ')
          ..write('tagsJson: $tagsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ts, name, valueMilli, tagsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMetricData &&
          other.id == this.id &&
          other.ts == this.ts &&
          other.name == this.name &&
          other.valueMilli == this.valueMilli &&
          other.tagsJson == this.tagsJson);
}

class LocalMetricsCompanion extends UpdateCompanion<LocalMetricData> {
  final Value<String> id;
  final Value<int> ts;
  final Value<String> name;
  final Value<int> valueMilli;
  final Value<String> tagsJson;
  final Value<int> rowid;
  const LocalMetricsCompanion({
    this.id = const Value.absent(),
    this.ts = const Value.absent(),
    this.name = const Value.absent(),
    this.valueMilli = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMetricsCompanion.insert({
    required String id,
    required int ts,
    required String name,
    required int valueMilli,
    required String tagsJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ts = Value(ts),
       name = Value(name),
       valueMilli = Value(valueMilli),
       tagsJson = Value(tagsJson);
  static Insertable<LocalMetricData> custom({
    Expression<String>? id,
    Expression<int>? ts,
    Expression<String>? name,
    Expression<int>? valueMilli,
    Expression<String>? tagsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ts != null) 'ts': ts,
      if (name != null) 'name': name,
      if (valueMilli != null) 'value_milli': valueMilli,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMetricsCompanion copyWith({
    Value<String>? id,
    Value<int>? ts,
    Value<String>? name,
    Value<int>? valueMilli,
    Value<String>? tagsJson,
    Value<int>? rowid,
  }) {
    return LocalMetricsCompanion(
      id: id ?? this.id,
      ts: ts ?? this.ts,
      name: name ?? this.name,
      valueMilli: valueMilli ?? this.valueMilli,
      tagsJson: tagsJson ?? this.tagsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ts.present) {
      map['ts'] = Variable<int>(ts.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (valueMilli.present) {
      map['value_milli'] = Variable<int>(valueMilli.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMetricsCompanion(')
          ..write('id: $id, ')
          ..write('ts: $ts, ')
          ..write('name: $name, ')
          ..write('valueMilli: $valueMilli, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$KuralviDatabase extends GeneratedDatabase {
  _$KuralviDatabase(QueryExecutor e) : super(e);
  $KuralviDatabaseManager get managers => $KuralviDatabaseManager(this);
  late final $GroupsTable groups = $GroupsTable(this);
  late final $MembersTable members = $MembersTable(this);
  late final $AvailabilitiesTable availabilities = $AvailabilitiesTable(this);
  late final $ConsentsTable consents = $ConsentsTable(this);
  late final $OrdersTable orders = $OrdersTable(this);
  late final $BomLinesTable bomLines = $BomLinesTable(this);
  late final $PayoutRulesTable payoutRules = $PayoutRulesTable(this);
  late final $AllocationLinesTable allocationLines = $AllocationLinesTable(
    this,
  );
  late final $ProgressEntriesTable progressEntries = $ProgressEntriesTable(
    this,
  );
  late final $DelayAlertsTable delayAlerts = $DelayAlertsTable(this);
  late final $ProposalsTable proposals = $ProposalsTable(this);
  late final $LedgersTable ledgers = $LedgersTable(this);
  late final $LedgerLinesTable ledgerLines = $LedgerLinesTable(this);
  late final $DisputesTable disputes = $DisputesTable(this);
  late final $ApprovalsTable approvals = $ApprovalsTable(this);
  late final $PayoutBatchesTable payoutBatches = $PayoutBatchesTable(this);
  late final $PayoutTxnsTable payoutTxns = $PayoutTxnsTable(this);
  late final $AnnouncementsTable announcements = $AnnouncementsTable(this);
  late final $AnnouncementReceiptsTable announcementReceipts =
      $AnnouncementReceiptsTable(this);
  late final $AuditLogsTable auditLogs = $AuditLogsTable(this);
  late final $CaseMemoriesTable caseMemories = $CaseMemoriesTable(this);
  late final $OpLogsTable opLogs = $OpLogsTable(this);
  late final $SyncCursorsTable syncCursors = $SyncCursorsTable(this);
  late final $ModelRegistriesTable modelRegistries = $ModelRegistriesTable(
    this,
  );
  late final $LocalMetricsTable localMetrics = $LocalMetricsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    groups,
    members,
    availabilities,
    consents,
    orders,
    bomLines,
    payoutRules,
    allocationLines,
    progressEntries,
    delayAlerts,
    proposals,
    ledgers,
    ledgerLines,
    disputes,
    approvals,
    payoutBatches,
    payoutTxns,
    announcements,
    announcementReceipts,
    auditLogs,
    caseMemories,
    opLogs,
    syncCursors,
    modelRegistries,
    localMetrics,
  ];
}

typedef $$GroupsTableCreateCompanionBuilder =
    GroupsCompanion Function({
      required String id,
      required String name,
      required String village,
      required String district,
      required String state,
      Value<String> language,
      Value<String> timezone,
      required String settingsJson,
      Value<String?> upiVpaMasked,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$GroupsTableUpdateCompanionBuilder =
    GroupsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> village,
      Value<String> district,
      Value<String> state,
      Value<String> language,
      Value<String> timezone,
      Value<String> settingsJson,
      Value<String?> upiVpaMasked,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$GroupsTableFilterComposer
    extends Composer<_$KuralviDatabase, $GroupsTable> {
  $$GroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get village => $composableBuilder(
    column: $table.village,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get upiVpaMasked => $composableBuilder(
    column: $table.upiVpaMasked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GroupsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $GroupsTable> {
  $$GroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get village => $composableBuilder(
    column: $table.village,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get upiVpaMasked => $composableBuilder(
    column: $table.upiVpaMasked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GroupsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $GroupsTable> {
  $$GroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get village =>
      $composableBuilder(column: $table.village, builder: (column) => column);

  GeneratedColumn<String> get district =>
      $composableBuilder(column: $table.district, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get upiVpaMasked => $composableBuilder(
    column: $table.upiVpaMasked,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$GroupsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $GroupsTable,
          GroupData,
          $$GroupsTableFilterComposer,
          $$GroupsTableOrderingComposer,
          $$GroupsTableAnnotationComposer,
          $$GroupsTableCreateCompanionBuilder,
          $$GroupsTableUpdateCompanionBuilder,
          (
            GroupData,
            BaseReferences<_$KuralviDatabase, $GroupsTable, GroupData>,
          ),
          GroupData,
          PrefetchHooks Function()
        > {
  $$GroupsTableTableManager(_$KuralviDatabase db, $GroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> village = const Value.absent(),
                Value<String> district = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<String?> upiVpaMasked = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GroupsCompanion(
                id: id,
                name: name,
                village: village,
                district: district,
                state: state,
                language: language,
                timezone: timezone,
                settingsJson: settingsJson,
                upiVpaMasked: upiVpaMasked,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String village,
                required String district,
                required String state,
                Value<String> language = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                required String settingsJson,
                Value<String?> upiVpaMasked = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => GroupsCompanion.insert(
                id: id,
                name: name,
                village: village,
                district: district,
                state: state,
                language: language,
                timezone: timezone,
                settingsJson: settingsJson,
                upiVpaMasked: upiVpaMasked,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $GroupsTable,
      GroupData,
      $$GroupsTableFilterComposer,
      $$GroupsTableOrderingComposer,
      $$GroupsTableAnnotationComposer,
      $$GroupsTableCreateCompanionBuilder,
      $$GroupsTableUpdateCompanionBuilder,
      (GroupData, BaseReferences<_$KuralviDatabase, $GroupsTable, GroupData>),
      GroupData,
      PrefetchHooks Function()
    >;
typedef $$MembersTableCreateCompanionBuilder =
    MembersCompanion Function({
      required String id,
      required String groupId,
      required String displayName,
      required String displayNameTa,
      required String phoneE164,
      required String role,
      required String skillsJson,
      required int dailyRateUnits,
      required String pinHash,
      Value<int> failedPinAttempts,
      Value<int?> lockedUntilMs,
      Value<String?> voiceNameAudioRef,
      Value<bool> active,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$MembersTableUpdateCompanionBuilder =
    MembersCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> displayName,
      Value<String> displayNameTa,
      Value<String> phoneE164,
      Value<String> role,
      Value<String> skillsJson,
      Value<int> dailyRateUnits,
      Value<String> pinHash,
      Value<int> failedPinAttempts,
      Value<int?> lockedUntilMs,
      Value<String?> voiceNameAudioRef,
      Value<bool> active,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$MembersTableFilterComposer
    extends Composer<_$KuralviDatabase, $MembersTable> {
  $$MembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayNameTa => $composableBuilder(
    column: $table.displayNameTa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneE164 => $composableBuilder(
    column: $table.phoneE164,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skillsJson => $composableBuilder(
    column: $table.skillsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyRateUnits => $composableBuilder(
    column: $table.dailyRateUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failedPinAttempts => $composableBuilder(
    column: $table.failedPinAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lockedUntilMs => $composableBuilder(
    column: $table.lockedUntilMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voiceNameAudioRef => $composableBuilder(
    column: $table.voiceNameAudioRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MembersTableOrderingComposer
    extends Composer<_$KuralviDatabase, $MembersTable> {
  $$MembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayNameTa => $composableBuilder(
    column: $table.displayNameTa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneE164 => $composableBuilder(
    column: $table.phoneE164,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillsJson => $composableBuilder(
    column: $table.skillsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyRateUnits => $composableBuilder(
    column: $table.dailyRateUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failedPinAttempts => $composableBuilder(
    column: $table.failedPinAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lockedUntilMs => $composableBuilder(
    column: $table.lockedUntilMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceNameAudioRef => $composableBuilder(
    column: $table.voiceNameAudioRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MembersTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $MembersTable> {
  $$MembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayNameTa => $composableBuilder(
    column: $table.displayNameTa,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phoneE164 =>
      $composableBuilder(column: $table.phoneE164, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get skillsJson => $composableBuilder(
    column: $table.skillsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyRateUnits => $composableBuilder(
    column: $table.dailyRateUnits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<int> get failedPinAttempts => $composableBuilder(
    column: $table.failedPinAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lockedUntilMs => $composableBuilder(
    column: $table.lockedUntilMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voiceNameAudioRef => $composableBuilder(
    column: $table.voiceNameAudioRef,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$MembersTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $MembersTable,
          MemberData,
          $$MembersTableFilterComposer,
          $$MembersTableOrderingComposer,
          $$MembersTableAnnotationComposer,
          $$MembersTableCreateCompanionBuilder,
          $$MembersTableUpdateCompanionBuilder,
          (
            MemberData,
            BaseReferences<_$KuralviDatabase, $MembersTable, MemberData>,
          ),
          MemberData,
          PrefetchHooks Function()
        > {
  $$MembersTableTableManager(_$KuralviDatabase db, $MembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> displayNameTa = const Value.absent(),
                Value<String> phoneE164 = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> skillsJson = const Value.absent(),
                Value<int> dailyRateUnits = const Value.absent(),
                Value<String> pinHash = const Value.absent(),
                Value<int> failedPinAttempts = const Value.absent(),
                Value<int?> lockedUntilMs = const Value.absent(),
                Value<String?> voiceNameAudioRef = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembersCompanion(
                id: id,
                groupId: groupId,
                displayName: displayName,
                displayNameTa: displayNameTa,
                phoneE164: phoneE164,
                role: role,
                skillsJson: skillsJson,
                dailyRateUnits: dailyRateUnits,
                pinHash: pinHash,
                failedPinAttempts: failedPinAttempts,
                lockedUntilMs: lockedUntilMs,
                voiceNameAudioRef: voiceNameAudioRef,
                active: active,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String displayName,
                required String displayNameTa,
                required String phoneE164,
                required String role,
                required String skillsJson,
                required int dailyRateUnits,
                required String pinHash,
                Value<int> failedPinAttempts = const Value.absent(),
                Value<int?> lockedUntilMs = const Value.absent(),
                Value<String?> voiceNameAudioRef = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => MembersCompanion.insert(
                id: id,
                groupId: groupId,
                displayName: displayName,
                displayNameTa: displayNameTa,
                phoneE164: phoneE164,
                role: role,
                skillsJson: skillsJson,
                dailyRateUnits: dailyRateUnits,
                pinHash: pinHash,
                failedPinAttempts: failedPinAttempts,
                lockedUntilMs: lockedUntilMs,
                voiceNameAudioRef: voiceNameAudioRef,
                active: active,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MembersTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $MembersTable,
      MemberData,
      $$MembersTableFilterComposer,
      $$MembersTableOrderingComposer,
      $$MembersTableAnnotationComposer,
      $$MembersTableCreateCompanionBuilder,
      $$MembersTableUpdateCompanionBuilder,
      (
        MemberData,
        BaseReferences<_$KuralviDatabase, $MembersTable, MemberData>,
      ),
      MemberData,
      PrefetchHooks Function()
    >;
typedef $$AvailabilitiesTableCreateCompanionBuilder =
    AvailabilitiesCompanion Function({
      required String id,
      required String groupId,
      required String memberId,
      required String dateFrom,
      required String dateTo,
      required String reasonCode,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$AvailabilitiesTableUpdateCompanionBuilder =
    AvailabilitiesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> memberId,
      Value<String> dateFrom,
      Value<String> dateTo,
      Value<String> reasonCode,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$AvailabilitiesTableFilterComposer
    extends Composer<_$KuralviDatabase, $AvailabilitiesTable> {
  $$AvailabilitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateFrom => $composableBuilder(
    column: $table.dateFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateTo => $composableBuilder(
    column: $table.dateTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AvailabilitiesTableOrderingComposer
    extends Composer<_$KuralviDatabase, $AvailabilitiesTable> {
  $$AvailabilitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateFrom => $composableBuilder(
    column: $table.dateFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateTo => $composableBuilder(
    column: $table.dateTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AvailabilitiesTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $AvailabilitiesTable> {
  $$AvailabilitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get dateFrom =>
      $composableBuilder(column: $table.dateFrom, builder: (column) => column);

  GeneratedColumn<String> get dateTo =>
      $composableBuilder(column: $table.dateTo, builder: (column) => column);

  GeneratedColumn<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$AvailabilitiesTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $AvailabilitiesTable,
          AvailabilityData,
          $$AvailabilitiesTableFilterComposer,
          $$AvailabilitiesTableOrderingComposer,
          $$AvailabilitiesTableAnnotationComposer,
          $$AvailabilitiesTableCreateCompanionBuilder,
          $$AvailabilitiesTableUpdateCompanionBuilder,
          (
            AvailabilityData,
            BaseReferences<
              _$KuralviDatabase,
              $AvailabilitiesTable,
              AvailabilityData
            >,
          ),
          AvailabilityData,
          PrefetchHooks Function()
        > {
  $$AvailabilitiesTableTableManager(
    _$KuralviDatabase db,
    $AvailabilitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AvailabilitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AvailabilitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AvailabilitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String> dateFrom = const Value.absent(),
                Value<String> dateTo = const Value.absent(),
                Value<String> reasonCode = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AvailabilitiesCompanion(
                id: id,
                groupId: groupId,
                memberId: memberId,
                dateFrom: dateFrom,
                dateTo: dateTo,
                reasonCode: reasonCode,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String memberId,
                required String dateFrom,
                required String dateTo,
                required String reasonCode,
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => AvailabilitiesCompanion.insert(
                id: id,
                groupId: groupId,
                memberId: memberId,
                dateFrom: dateFrom,
                dateTo: dateTo,
                reasonCode: reasonCode,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AvailabilitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $AvailabilitiesTable,
      AvailabilityData,
      $$AvailabilitiesTableFilterComposer,
      $$AvailabilitiesTableOrderingComposer,
      $$AvailabilitiesTableAnnotationComposer,
      $$AvailabilitiesTableCreateCompanionBuilder,
      $$AvailabilitiesTableUpdateCompanionBuilder,
      (
        AvailabilityData,
        BaseReferences<
          _$KuralviDatabase,
          $AvailabilitiesTable,
          AvailabilityData
        >,
      ),
      AvailabilityData,
      PrefetchHooks Function()
    >;
typedef $$ConsentsTableCreateCompanionBuilder =
    ConsentsCompanion Function({
      required String id,
      required String groupId,
      required String memberId,
      required String purpose,
      required bool granted,
      required String method,
      Value<String?> witnessProfileId,
      required String transcriptHash,
      required int grantedAt,
      Value<int?> revokedAt,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$ConsentsTableUpdateCompanionBuilder =
    ConsentsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> memberId,
      Value<String> purpose,
      Value<bool> granted,
      Value<String> method,
      Value<String?> witnessProfileId,
      Value<String> transcriptHash,
      Value<int> grantedAt,
      Value<int?> revokedAt,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$ConsentsTableFilterComposer
    extends Composer<_$KuralviDatabase, $ConsentsTable> {
  $$ConsentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get granted => $composableBuilder(
    column: $table.granted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get witnessProfileId => $composableBuilder(
    column: $table.witnessProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcriptHash => $composableBuilder(
    column: $table.transcriptHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConsentsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $ConsentsTable> {
  $$ConsentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get granted => $composableBuilder(
    column: $table.granted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get witnessProfileId => $composableBuilder(
    column: $table.witnessProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcriptHash => $composableBuilder(
    column: $table.transcriptHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsentsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $ConsentsTable> {
  $$ConsentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<bool> get granted =>
      $composableBuilder(column: $table.granted, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get witnessProfileId => $composableBuilder(
    column: $table.witnessProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transcriptHash => $composableBuilder(
    column: $table.transcriptHash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get grantedAt =>
      $composableBuilder(column: $table.grantedAt, builder: (column) => column);

  GeneratedColumn<int> get revokedAt =>
      $composableBuilder(column: $table.revokedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$ConsentsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $ConsentsTable,
          ConsentData,
          $$ConsentsTableFilterComposer,
          $$ConsentsTableOrderingComposer,
          $$ConsentsTableAnnotationComposer,
          $$ConsentsTableCreateCompanionBuilder,
          $$ConsentsTableUpdateCompanionBuilder,
          (
            ConsentData,
            BaseReferences<_$KuralviDatabase, $ConsentsTable, ConsentData>,
          ),
          ConsentData,
          PrefetchHooks Function()
        > {
  $$ConsentsTableTableManager(_$KuralviDatabase db, $ConsentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String> purpose = const Value.absent(),
                Value<bool> granted = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String?> witnessProfileId = const Value.absent(),
                Value<String> transcriptHash = const Value.absent(),
                Value<int> grantedAt = const Value.absent(),
                Value<int?> revokedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentsCompanion(
                id: id,
                groupId: groupId,
                memberId: memberId,
                purpose: purpose,
                granted: granted,
                method: method,
                witnessProfileId: witnessProfileId,
                transcriptHash: transcriptHash,
                grantedAt: grantedAt,
                revokedAt: revokedAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String memberId,
                required String purpose,
                required bool granted,
                required String method,
                Value<String?> witnessProfileId = const Value.absent(),
                required String transcriptHash,
                required int grantedAt,
                Value<int?> revokedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => ConsentsCompanion.insert(
                id: id,
                groupId: groupId,
                memberId: memberId,
                purpose: purpose,
                granted: granted,
                method: method,
                witnessProfileId: witnessProfileId,
                transcriptHash: transcriptHash,
                grantedAt: grantedAt,
                revokedAt: revokedAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConsentsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $ConsentsTable,
      ConsentData,
      $$ConsentsTableFilterComposer,
      $$ConsentsTableOrderingComposer,
      $$ConsentsTableAnnotationComposer,
      $$ConsentsTableCreateCompanionBuilder,
      $$ConsentsTableUpdateCompanionBuilder,
      (
        ConsentData,
        BaseReferences<_$KuralviDatabase, $ConsentsTable, ConsentData>,
      ),
      ConsentData,
      PrefetchHooks Function()
    >;
typedef $$OrdersTableCreateCompanionBuilder =
    OrdersCompanion Function({
      required String id,
      required String groupId,
      required String productName,
      required String productNameTa,
      required int quantity,
      required int orderValuePaise,
      Value<int?> ratePaisePerUnit,
      Value<String?> buyerName,
      Value<String?> buyerPhone,
      required String deadline,
      required String status,
      required String intakeChannel,
      Value<String?> intakeTranscript,
      Value<int?> intakeConfidenceBps,
      Value<String?> costingSnapshotJson,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$OrdersTableUpdateCompanionBuilder =
    OrdersCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> productName,
      Value<String> productNameTa,
      Value<int> quantity,
      Value<int> orderValuePaise,
      Value<int?> ratePaisePerUnit,
      Value<String?> buyerName,
      Value<String?> buyerPhone,
      Value<String> deadline,
      Value<String> status,
      Value<String> intakeChannel,
      Value<String?> intakeTranscript,
      Value<int?> intakeConfidenceBps,
      Value<String?> costingSnapshotJson,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$OrdersTableFilterComposer
    extends Composer<_$KuralviDatabase, $OrdersTable> {
  $$OrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productNameTa => $composableBuilder(
    column: $table.productNameTa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderValuePaise => $composableBuilder(
    column: $table.orderValuePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratePaisePerUnit => $composableBuilder(
    column: $table.ratePaisePerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buyerName => $composableBuilder(
    column: $table.buyerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buyerPhone => $composableBuilder(
    column: $table.buyerPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intakeChannel => $composableBuilder(
    column: $table.intakeChannel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intakeTranscript => $composableBuilder(
    column: $table.intakeTranscript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intakeConfidenceBps => $composableBuilder(
    column: $table.intakeConfidenceBps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get costingSnapshotJson => $composableBuilder(
    column: $table.costingSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrdersTableOrderingComposer
    extends Composer<_$KuralviDatabase, $OrdersTable> {
  $$OrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productNameTa => $composableBuilder(
    column: $table.productNameTa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderValuePaise => $composableBuilder(
    column: $table.orderValuePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratePaisePerUnit => $composableBuilder(
    column: $table.ratePaisePerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buyerName => $composableBuilder(
    column: $table.buyerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buyerPhone => $composableBuilder(
    column: $table.buyerPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intakeChannel => $composableBuilder(
    column: $table.intakeChannel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intakeTranscript => $composableBuilder(
    column: $table.intakeTranscript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intakeConfidenceBps => $composableBuilder(
    column: $table.intakeConfidenceBps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get costingSnapshotJson => $composableBuilder(
    column: $table.costingSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrdersTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $OrdersTable> {
  $$OrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productNameTa => $composableBuilder(
    column: $table.productNameTa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get orderValuePaise => $composableBuilder(
    column: $table.orderValuePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ratePaisePerUnit => $composableBuilder(
    column: $table.ratePaisePerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buyerName =>
      $composableBuilder(column: $table.buyerName, builder: (column) => column);

  GeneratedColumn<String> get buyerPhone => $composableBuilder(
    column: $table.buyerPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deadline =>
      $composableBuilder(column: $table.deadline, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get intakeChannel => $composableBuilder(
    column: $table.intakeChannel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intakeTranscript => $composableBuilder(
    column: $table.intakeTranscript,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intakeConfidenceBps => $composableBuilder(
    column: $table.intakeConfidenceBps,
    builder: (column) => column,
  );

  GeneratedColumn<String> get costingSnapshotJson => $composableBuilder(
    column: $table.costingSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$OrdersTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $OrdersTable,
          OrderData,
          $$OrdersTableFilterComposer,
          $$OrdersTableOrderingComposer,
          $$OrdersTableAnnotationComposer,
          $$OrdersTableCreateCompanionBuilder,
          $$OrdersTableUpdateCompanionBuilder,
          (
            OrderData,
            BaseReferences<_$KuralviDatabase, $OrdersTable, OrderData>,
          ),
          OrderData,
          PrefetchHooks Function()
        > {
  $$OrdersTableTableManager(_$KuralviDatabase db, $OrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String> productNameTa = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int> orderValuePaise = const Value.absent(),
                Value<int?> ratePaisePerUnit = const Value.absent(),
                Value<String?> buyerName = const Value.absent(),
                Value<String?> buyerPhone = const Value.absent(),
                Value<String> deadline = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> intakeChannel = const Value.absent(),
                Value<String?> intakeTranscript = const Value.absent(),
                Value<int?> intakeConfidenceBps = const Value.absent(),
                Value<String?> costingSnapshotJson = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrdersCompanion(
                id: id,
                groupId: groupId,
                productName: productName,
                productNameTa: productNameTa,
                quantity: quantity,
                orderValuePaise: orderValuePaise,
                ratePaisePerUnit: ratePaisePerUnit,
                buyerName: buyerName,
                buyerPhone: buyerPhone,
                deadline: deadline,
                status: status,
                intakeChannel: intakeChannel,
                intakeTranscript: intakeTranscript,
                intakeConfidenceBps: intakeConfidenceBps,
                costingSnapshotJson: costingSnapshotJson,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String productName,
                required String productNameTa,
                required int quantity,
                required int orderValuePaise,
                Value<int?> ratePaisePerUnit = const Value.absent(),
                Value<String?> buyerName = const Value.absent(),
                Value<String?> buyerPhone = const Value.absent(),
                required String deadline,
                required String status,
                required String intakeChannel,
                Value<String?> intakeTranscript = const Value.absent(),
                Value<int?> intakeConfidenceBps = const Value.absent(),
                Value<String?> costingSnapshotJson = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => OrdersCompanion.insert(
                id: id,
                groupId: groupId,
                productName: productName,
                productNameTa: productNameTa,
                quantity: quantity,
                orderValuePaise: orderValuePaise,
                ratePaisePerUnit: ratePaisePerUnit,
                buyerName: buyerName,
                buyerPhone: buyerPhone,
                deadline: deadline,
                status: status,
                intakeChannel: intakeChannel,
                intakeTranscript: intakeTranscript,
                intakeConfidenceBps: intakeConfidenceBps,
                costingSnapshotJson: costingSnapshotJson,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $OrdersTable,
      OrderData,
      $$OrdersTableFilterComposer,
      $$OrdersTableOrderingComposer,
      $$OrdersTableAnnotationComposer,
      $$OrdersTableCreateCompanionBuilder,
      $$OrdersTableUpdateCompanionBuilder,
      (OrderData, BaseReferences<_$KuralviDatabase, $OrdersTable, OrderData>),
      OrderData,
      PrefetchHooks Function()
    >;
typedef $$BomLinesTableCreateCompanionBuilder =
    BomLinesCompanion Function({
      required String id,
      required String groupId,
      required String orderId,
      required String item,
      required int qtyPerUnitMilli,
      required int unitPricePaise,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$BomLinesTableUpdateCompanionBuilder =
    BomLinesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> orderId,
      Value<String> item,
      Value<int> qtyPerUnitMilli,
      Value<int> unitPricePaise,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$BomLinesTableFilterComposer
    extends Composer<_$KuralviDatabase, $BomLinesTable> {
  $$BomLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qtyPerUnitMilli => $composableBuilder(
    column: $table.qtyPerUnitMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPricePaise => $composableBuilder(
    column: $table.unitPricePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BomLinesTableOrderingComposer
    extends Composer<_$KuralviDatabase, $BomLinesTable> {
  $$BomLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qtyPerUnitMilli => $composableBuilder(
    column: $table.qtyPerUnitMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPricePaise => $composableBuilder(
    column: $table.unitPricePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BomLinesTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $BomLinesTable> {
  $$BomLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<int> get qtyPerUnitMilli => $composableBuilder(
    column: $table.qtyPerUnitMilli,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitPricePaise => $composableBuilder(
    column: $table.unitPricePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$BomLinesTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $BomLinesTable,
          BomLineData,
          $$BomLinesTableFilterComposer,
          $$BomLinesTableOrderingComposer,
          $$BomLinesTableAnnotationComposer,
          $$BomLinesTableCreateCompanionBuilder,
          $$BomLinesTableUpdateCompanionBuilder,
          (
            BomLineData,
            BaseReferences<_$KuralviDatabase, $BomLinesTable, BomLineData>,
          ),
          BomLineData,
          PrefetchHooks Function()
        > {
  $$BomLinesTableTableManager(_$KuralviDatabase db, $BomLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BomLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BomLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BomLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<int> qtyPerUnitMilli = const Value.absent(),
                Value<int> unitPricePaise = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BomLinesCompanion(
                id: id,
                groupId: groupId,
                orderId: orderId,
                item: item,
                qtyPerUnitMilli: qtyPerUnitMilli,
                unitPricePaise: unitPricePaise,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String orderId,
                required String item,
                required int qtyPerUnitMilli,
                required int unitPricePaise,
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => BomLinesCompanion.insert(
                id: id,
                groupId: groupId,
                orderId: orderId,
                item: item,
                qtyPerUnitMilli: qtyPerUnitMilli,
                unitPricePaise: unitPricePaise,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BomLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $BomLinesTable,
      BomLineData,
      $$BomLinesTableFilterComposer,
      $$BomLinesTableOrderingComposer,
      $$BomLinesTableAnnotationComposer,
      $$BomLinesTableCreateCompanionBuilder,
      $$BomLinesTableUpdateCompanionBuilder,
      (
        BomLineData,
        BaseReferences<_$KuralviDatabase, $BomLinesTable, BomLineData>,
      ),
      BomLineData,
      PrefetchHooks Function()
    >;
typedef $$PayoutRulesTableCreateCompanionBuilder =
    PayoutRulesCompanion Function({
      required String id,
      required String groupId,
      required String orderId,
      required String ruleJson,
      required int ruleVersion,
      required int agreedAt,
      required String agreedByProfileId,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$PayoutRulesTableUpdateCompanionBuilder =
    PayoutRulesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> orderId,
      Value<String> ruleJson,
      Value<int> ruleVersion,
      Value<int> agreedAt,
      Value<String> agreedByProfileId,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$PayoutRulesTableFilterComposer
    extends Composer<_$KuralviDatabase, $PayoutRulesTable> {
  $$PayoutRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleJson => $composableBuilder(
    column: $table.ruleJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get agreedAt => $composableBuilder(
    column: $table.agreedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get agreedByProfileId => $composableBuilder(
    column: $table.agreedByProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PayoutRulesTableOrderingComposer
    extends Composer<_$KuralviDatabase, $PayoutRulesTable> {
  $$PayoutRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleJson => $composableBuilder(
    column: $table.ruleJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get agreedAt => $composableBuilder(
    column: $table.agreedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get agreedByProfileId => $composableBuilder(
    column: $table.agreedByProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PayoutRulesTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $PayoutRulesTable> {
  $$PayoutRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get ruleJson =>
      $composableBuilder(column: $table.ruleJson, builder: (column) => column);

  GeneratedColumn<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get agreedAt =>
      $composableBuilder(column: $table.agreedAt, builder: (column) => column);

  GeneratedColumn<String> get agreedByProfileId => $composableBuilder(
    column: $table.agreedByProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$PayoutRulesTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $PayoutRulesTable,
          PayoutRuleData,
          $$PayoutRulesTableFilterComposer,
          $$PayoutRulesTableOrderingComposer,
          $$PayoutRulesTableAnnotationComposer,
          $$PayoutRulesTableCreateCompanionBuilder,
          $$PayoutRulesTableUpdateCompanionBuilder,
          (
            PayoutRuleData,
            BaseReferences<
              _$KuralviDatabase,
              $PayoutRulesTable,
              PayoutRuleData
            >,
          ),
          PayoutRuleData,
          PrefetchHooks Function()
        > {
  $$PayoutRulesTableTableManager(_$KuralviDatabase db, $PayoutRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayoutRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayoutRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayoutRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String> ruleJson = const Value.absent(),
                Value<int> ruleVersion = const Value.absent(),
                Value<int> agreedAt = const Value.absent(),
                Value<String> agreedByProfileId = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PayoutRulesCompanion(
                id: id,
                groupId: groupId,
                orderId: orderId,
                ruleJson: ruleJson,
                ruleVersion: ruleVersion,
                agreedAt: agreedAt,
                agreedByProfileId: agreedByProfileId,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String orderId,
                required String ruleJson,
                required int ruleVersion,
                required int agreedAt,
                required String agreedByProfileId,
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => PayoutRulesCompanion.insert(
                id: id,
                groupId: groupId,
                orderId: orderId,
                ruleJson: ruleJson,
                ruleVersion: ruleVersion,
                agreedAt: agreedAt,
                agreedByProfileId: agreedByProfileId,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PayoutRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $PayoutRulesTable,
      PayoutRuleData,
      $$PayoutRulesTableFilterComposer,
      $$PayoutRulesTableOrderingComposer,
      $$PayoutRulesTableAnnotationComposer,
      $$PayoutRulesTableCreateCompanionBuilder,
      $$PayoutRulesTableUpdateCompanionBuilder,
      (
        PayoutRuleData,
        BaseReferences<_$KuralviDatabase, $PayoutRulesTable, PayoutRuleData>,
      ),
      PayoutRuleData,
      PrefetchHooks Function()
    >;
typedef $$AllocationLinesTableCreateCompanionBuilder =
    AllocationLinesCompanion Function({
      required String id,
      required String groupId,
      required String orderId,
      required String memberId,
      required int units,
      required String reasonTa,
      required String reasonEn,
      required int allocationVersion,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$AllocationLinesTableUpdateCompanionBuilder =
    AllocationLinesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> orderId,
      Value<String> memberId,
      Value<int> units,
      Value<String> reasonTa,
      Value<String> reasonEn,
      Value<int> allocationVersion,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$AllocationLinesTableFilterComposer
    extends Composer<_$KuralviDatabase, $AllocationLinesTable> {
  $$AllocationLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonTa => $composableBuilder(
    column: $table.reasonTa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonEn => $composableBuilder(
    column: $table.reasonEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get allocationVersion => $composableBuilder(
    column: $table.allocationVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AllocationLinesTableOrderingComposer
    extends Composer<_$KuralviDatabase, $AllocationLinesTable> {
  $$AllocationLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonTa => $composableBuilder(
    column: $table.reasonTa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonEn => $composableBuilder(
    column: $table.reasonEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get allocationVersion => $composableBuilder(
    column: $table.allocationVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AllocationLinesTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $AllocationLinesTable> {
  $$AllocationLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<int> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<String> get reasonTa =>
      $composableBuilder(column: $table.reasonTa, builder: (column) => column);

  GeneratedColumn<String> get reasonEn =>
      $composableBuilder(column: $table.reasonEn, builder: (column) => column);

  GeneratedColumn<int> get allocationVersion => $composableBuilder(
    column: $table.allocationVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$AllocationLinesTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $AllocationLinesTable,
          AllocationLineData,
          $$AllocationLinesTableFilterComposer,
          $$AllocationLinesTableOrderingComposer,
          $$AllocationLinesTableAnnotationComposer,
          $$AllocationLinesTableCreateCompanionBuilder,
          $$AllocationLinesTableUpdateCompanionBuilder,
          (
            AllocationLineData,
            BaseReferences<
              _$KuralviDatabase,
              $AllocationLinesTable,
              AllocationLineData
            >,
          ),
          AllocationLineData,
          PrefetchHooks Function()
        > {
  $$AllocationLinesTableTableManager(
    _$KuralviDatabase db,
    $AllocationLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AllocationLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AllocationLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AllocationLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<int> units = const Value.absent(),
                Value<String> reasonTa = const Value.absent(),
                Value<String> reasonEn = const Value.absent(),
                Value<int> allocationVersion = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllocationLinesCompanion(
                id: id,
                groupId: groupId,
                orderId: orderId,
                memberId: memberId,
                units: units,
                reasonTa: reasonTa,
                reasonEn: reasonEn,
                allocationVersion: allocationVersion,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String orderId,
                required String memberId,
                required int units,
                required String reasonTa,
                required String reasonEn,
                required int allocationVersion,
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => AllocationLinesCompanion.insert(
                id: id,
                groupId: groupId,
                orderId: orderId,
                memberId: memberId,
                units: units,
                reasonTa: reasonTa,
                reasonEn: reasonEn,
                allocationVersion: allocationVersion,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AllocationLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $AllocationLinesTable,
      AllocationLineData,
      $$AllocationLinesTableFilterComposer,
      $$AllocationLinesTableOrderingComposer,
      $$AllocationLinesTableAnnotationComposer,
      $$AllocationLinesTableCreateCompanionBuilder,
      $$AllocationLinesTableUpdateCompanionBuilder,
      (
        AllocationLineData,
        BaseReferences<
          _$KuralviDatabase,
          $AllocationLinesTable,
          AllocationLineData
        >,
      ),
      AllocationLineData,
      PrefetchHooks Function()
    >;
typedef $$ProgressEntriesTableCreateCompanionBuilder =
    ProgressEntriesCompanion Function({
      required String id,
      required String groupId,
      required String orderId,
      required String memberId,
      required String workDate,
      required int units,
      Value<int?> acceptedUnits,
      required String channel,
      Value<String?> transcript,
      Value<int?> sttConfidenceBps,
      required String reportedByProfileId,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$ProgressEntriesTableUpdateCompanionBuilder =
    ProgressEntriesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> orderId,
      Value<String> memberId,
      Value<String> workDate,
      Value<int> units,
      Value<int?> acceptedUnits,
      Value<String> channel,
      Value<String?> transcript,
      Value<int?> sttConfidenceBps,
      Value<String> reportedByProfileId,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$ProgressEntriesTableFilterComposer
    extends Composer<_$KuralviDatabase, $ProgressEntriesTable> {
  $$ProgressEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workDate => $composableBuilder(
    column: $table.workDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get acceptedUnits => $composableBuilder(
    column: $table.acceptedUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sttConfidenceBps => $composableBuilder(
    column: $table.sttConfidenceBps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportedByProfileId => $composableBuilder(
    column: $table.reportedByProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProgressEntriesTableOrderingComposer
    extends Composer<_$KuralviDatabase, $ProgressEntriesTable> {
  $$ProgressEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workDate => $composableBuilder(
    column: $table.workDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get acceptedUnits => $composableBuilder(
    column: $table.acceptedUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sttConfidenceBps => $composableBuilder(
    column: $table.sttConfidenceBps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportedByProfileId => $composableBuilder(
    column: $table.reportedByProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProgressEntriesTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $ProgressEntriesTable> {
  $$ProgressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get workDate =>
      $composableBuilder(column: $table.workDate, builder: (column) => column);

  GeneratedColumn<int> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<int> get acceptedUnits => $composableBuilder(
    column: $table.acceptedUnits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sttConfidenceBps => $composableBuilder(
    column: $table.sttConfidenceBps,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reportedByProfileId => $composableBuilder(
    column: $table.reportedByProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$ProgressEntriesTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $ProgressEntriesTable,
          ProgressEntryData,
          $$ProgressEntriesTableFilterComposer,
          $$ProgressEntriesTableOrderingComposer,
          $$ProgressEntriesTableAnnotationComposer,
          $$ProgressEntriesTableCreateCompanionBuilder,
          $$ProgressEntriesTableUpdateCompanionBuilder,
          (
            ProgressEntryData,
            BaseReferences<
              _$KuralviDatabase,
              $ProgressEntriesTable,
              ProgressEntryData
            >,
          ),
          ProgressEntryData,
          PrefetchHooks Function()
        > {
  $$ProgressEntriesTableTableManager(
    _$KuralviDatabase db,
    $ProgressEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String> workDate = const Value.absent(),
                Value<int> units = const Value.absent(),
                Value<int?> acceptedUnits = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<String?> transcript = const Value.absent(),
                Value<int?> sttConfidenceBps = const Value.absent(),
                Value<String> reportedByProfileId = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressEntriesCompanion(
                id: id,
                groupId: groupId,
                orderId: orderId,
                memberId: memberId,
                workDate: workDate,
                units: units,
                acceptedUnits: acceptedUnits,
                channel: channel,
                transcript: transcript,
                sttConfidenceBps: sttConfidenceBps,
                reportedByProfileId: reportedByProfileId,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String orderId,
                required String memberId,
                required String workDate,
                required int units,
                Value<int?> acceptedUnits = const Value.absent(),
                required String channel,
                Value<String?> transcript = const Value.absent(),
                Value<int?> sttConfidenceBps = const Value.absent(),
                required String reportedByProfileId,
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => ProgressEntriesCompanion.insert(
                id: id,
                groupId: groupId,
                orderId: orderId,
                memberId: memberId,
                workDate: workDate,
                units: units,
                acceptedUnits: acceptedUnits,
                channel: channel,
                transcript: transcript,
                sttConfidenceBps: sttConfidenceBps,
                reportedByProfileId: reportedByProfileId,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProgressEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $ProgressEntriesTable,
      ProgressEntryData,
      $$ProgressEntriesTableFilterComposer,
      $$ProgressEntriesTableOrderingComposer,
      $$ProgressEntriesTableAnnotationComposer,
      $$ProgressEntriesTableCreateCompanionBuilder,
      $$ProgressEntriesTableUpdateCompanionBuilder,
      (
        ProgressEntryData,
        BaseReferences<
          _$KuralviDatabase,
          $ProgressEntriesTable,
          ProgressEntryData
        >,
      ),
      ProgressEntryData,
      PrefetchHooks Function()
    >;
typedef $$DelayAlertsTableCreateCompanionBuilder =
    DelayAlertsCompanion Function({
      required String id,
      required String groupId,
      required String orderId,
      Value<String?> memberId,
      required String forecastFinish,
      required int daysLate,
      required String severity,
      required String status,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$DelayAlertsTableUpdateCompanionBuilder =
    DelayAlertsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> orderId,
      Value<String?> memberId,
      Value<String> forecastFinish,
      Value<int> daysLate,
      Value<String> severity,
      Value<String> status,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$DelayAlertsTableFilterComposer
    extends Composer<_$KuralviDatabase, $DelayAlertsTable> {
  $$DelayAlertsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get forecastFinish => $composableBuilder(
    column: $table.forecastFinish,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get daysLate => $composableBuilder(
    column: $table.daysLate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DelayAlertsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $DelayAlertsTable> {
  $$DelayAlertsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forecastFinish => $composableBuilder(
    column: $table.forecastFinish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get daysLate => $composableBuilder(
    column: $table.daysLate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DelayAlertsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $DelayAlertsTable> {
  $$DelayAlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get forecastFinish => $composableBuilder(
    column: $table.forecastFinish,
    builder: (column) => column,
  );

  GeneratedColumn<int> get daysLate =>
      $composableBuilder(column: $table.daysLate, builder: (column) => column);

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$DelayAlertsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $DelayAlertsTable,
          DelayAlertData,
          $$DelayAlertsTableFilterComposer,
          $$DelayAlertsTableOrderingComposer,
          $$DelayAlertsTableAnnotationComposer,
          $$DelayAlertsTableCreateCompanionBuilder,
          $$DelayAlertsTableUpdateCompanionBuilder,
          (
            DelayAlertData,
            BaseReferences<
              _$KuralviDatabase,
              $DelayAlertsTable,
              DelayAlertData
            >,
          ),
          DelayAlertData,
          PrefetchHooks Function()
        > {
  $$DelayAlertsTableTableManager(_$KuralviDatabase db, $DelayAlertsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DelayAlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DelayAlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DelayAlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String?> memberId = const Value.absent(),
                Value<String> forecastFinish = const Value.absent(),
                Value<int> daysLate = const Value.absent(),
                Value<String> severity = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DelayAlertsCompanion(
                id: id,
                groupId: groupId,
                orderId: orderId,
                memberId: memberId,
                forecastFinish: forecastFinish,
                daysLate: daysLate,
                severity: severity,
                status: status,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String orderId,
                Value<String?> memberId = const Value.absent(),
                required String forecastFinish,
                required int daysLate,
                required String severity,
                required String status,
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => DelayAlertsCompanion.insert(
                id: id,
                groupId: groupId,
                orderId: orderId,
                memberId: memberId,
                forecastFinish: forecastFinish,
                daysLate: daysLate,
                severity: severity,
                status: status,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DelayAlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $DelayAlertsTable,
      DelayAlertData,
      $$DelayAlertsTableFilterComposer,
      $$DelayAlertsTableOrderingComposer,
      $$DelayAlertsTableAnnotationComposer,
      $$DelayAlertsTableCreateCompanionBuilder,
      $$DelayAlertsTableUpdateCompanionBuilder,
      (
        DelayAlertData,
        BaseReferences<_$KuralviDatabase, $DelayAlertsTable, DelayAlertData>,
      ),
      DelayAlertData,
      PrefetchHooks Function()
    >;
typedef $$ProposalsTableCreateCompanionBuilder =
    ProposalsCompanion Function({
      required String id,
      required String groupId,
      required String orderId,
      required String kind,
      required String payloadJson,
      required String reasonsJson,
      required String status,
      required String createdBy,
      Value<String?> decidedByProfileId,
      Value<int?> decidedAt,
      required int expiresAt,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$ProposalsTableUpdateCompanionBuilder =
    ProposalsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> orderId,
      Value<String> kind,
      Value<String> payloadJson,
      Value<String> reasonsJson,
      Value<String> status,
      Value<String> createdBy,
      Value<String?> decidedByProfileId,
      Value<int?> decidedAt,
      Value<int> expiresAt,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$ProposalsTableFilterComposer
    extends Composer<_$KuralviDatabase, $ProposalsTable> {
  $$ProposalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonsJson => $composableBuilder(
    column: $table.reasonsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decidedByProfileId => $composableBuilder(
    column: $table.decidedByProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProposalsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $ProposalsTable> {
  $$ProposalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonsJson => $composableBuilder(
    column: $table.reasonsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decidedByProfileId => $composableBuilder(
    column: $table.decidedByProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProposalsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $ProposalsTable> {
  $$ProposalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reasonsJson => $composableBuilder(
    column: $table.reasonsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get decidedByProfileId => $composableBuilder(
    column: $table.decidedByProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get decidedAt =>
      $composableBuilder(column: $table.decidedAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$ProposalsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $ProposalsTable,
          ProposalData,
          $$ProposalsTableFilterComposer,
          $$ProposalsTableOrderingComposer,
          $$ProposalsTableAnnotationComposer,
          $$ProposalsTableCreateCompanionBuilder,
          $$ProposalsTableUpdateCompanionBuilder,
          (
            ProposalData,
            BaseReferences<_$KuralviDatabase, $ProposalsTable, ProposalData>,
          ),
          ProposalData,
          PrefetchHooks Function()
        > {
  $$ProposalsTableTableManager(_$KuralviDatabase db, $ProposalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProposalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProposalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProposalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> reasonsJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<String?> decidedByProfileId = const Value.absent(),
                Value<int?> decidedAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProposalsCompanion(
                id: id,
                groupId: groupId,
                orderId: orderId,
                kind: kind,
                payloadJson: payloadJson,
                reasonsJson: reasonsJson,
                status: status,
                createdBy: createdBy,
                decidedByProfileId: decidedByProfileId,
                decidedAt: decidedAt,
                expiresAt: expiresAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String orderId,
                required String kind,
                required String payloadJson,
                required String reasonsJson,
                required String status,
                required String createdBy,
                Value<String?> decidedByProfileId = const Value.absent(),
                Value<int?> decidedAt = const Value.absent(),
                required int expiresAt,
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => ProposalsCompanion.insert(
                id: id,
                groupId: groupId,
                orderId: orderId,
                kind: kind,
                payloadJson: payloadJson,
                reasonsJson: reasonsJson,
                status: status,
                createdBy: createdBy,
                decidedByProfileId: decidedByProfileId,
                decidedAt: decidedAt,
                expiresAt: expiresAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProposalsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $ProposalsTable,
      ProposalData,
      $$ProposalsTableFilterComposer,
      $$ProposalsTableOrderingComposer,
      $$ProposalsTableAnnotationComposer,
      $$ProposalsTableCreateCompanionBuilder,
      $$ProposalsTableUpdateCompanionBuilder,
      (
        ProposalData,
        BaseReferences<_$KuralviDatabase, $ProposalsTable, ProposalData>,
      ),
      ProposalData,
      PrefetchHooks Function()
    >;
typedef $$LedgersTableCreateCompanionBuilder =
    LedgersCompanion Function({
      required String id,
      required String groupId,
      required String orderId,
      required int ruleVersion,
      required int poolPaise,
      required int totalGrossPaise,
      required int totalNetPaise,
      required int residualToFundPaise,
      required String inputHash,
      required String deviceResultHash,
      Value<String?> serverResultHash,
      Value<bool> verified,
      required String status,
      Value<int?> publishedAt,
      Value<int?> disputeWindowEndsAt,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$LedgersTableUpdateCompanionBuilder =
    LedgersCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> orderId,
      Value<int> ruleVersion,
      Value<int> poolPaise,
      Value<int> totalGrossPaise,
      Value<int> totalNetPaise,
      Value<int> residualToFundPaise,
      Value<String> inputHash,
      Value<String> deviceResultHash,
      Value<String?> serverResultHash,
      Value<bool> verified,
      Value<String> status,
      Value<int?> publishedAt,
      Value<int?> disputeWindowEndsAt,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$LedgersTableFilterComposer
    extends Composer<_$KuralviDatabase, $LedgersTable> {
  $$LedgersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get poolPaise => $composableBuilder(
    column: $table.poolPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalGrossPaise => $composableBuilder(
    column: $table.totalGrossPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalNetPaise => $composableBuilder(
    column: $table.totalNetPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get residualToFundPaise => $composableBuilder(
    column: $table.residualToFundPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputHash => $composableBuilder(
    column: $table.inputHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceResultHash => $composableBuilder(
    column: $table.deviceResultHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverResultHash => $composableBuilder(
    column: $table.serverResultHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get disputeWindowEndsAt => $composableBuilder(
    column: $table.disputeWindowEndsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LedgersTableOrderingComposer
    extends Composer<_$KuralviDatabase, $LedgersTable> {
  $$LedgersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get poolPaise => $composableBuilder(
    column: $table.poolPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalGrossPaise => $composableBuilder(
    column: $table.totalGrossPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalNetPaise => $composableBuilder(
    column: $table.totalNetPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get residualToFundPaise => $composableBuilder(
    column: $table.residualToFundPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputHash => $composableBuilder(
    column: $table.inputHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceResultHash => $composableBuilder(
    column: $table.deviceResultHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverResultHash => $composableBuilder(
    column: $table.serverResultHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get disputeWindowEndsAt => $composableBuilder(
    column: $table.disputeWindowEndsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LedgersTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $LedgersTable> {
  $$LedgersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get poolPaise =>
      $composableBuilder(column: $table.poolPaise, builder: (column) => column);

  GeneratedColumn<int> get totalGrossPaise => $composableBuilder(
    column: $table.totalGrossPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalNetPaise => $composableBuilder(
    column: $table.totalNetPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get residualToFundPaise => $composableBuilder(
    column: $table.residualToFundPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inputHash =>
      $composableBuilder(column: $table.inputHash, builder: (column) => column);

  GeneratedColumn<String> get deviceResultHash => $composableBuilder(
    column: $table.deviceResultHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverResultHash => $composableBuilder(
    column: $table.serverResultHash,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get disputeWindowEndsAt => $composableBuilder(
    column: $table.disputeWindowEndsAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$LedgersTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $LedgersTable,
          LedgerData,
          $$LedgersTableFilterComposer,
          $$LedgersTableOrderingComposer,
          $$LedgersTableAnnotationComposer,
          $$LedgersTableCreateCompanionBuilder,
          $$LedgersTableUpdateCompanionBuilder,
          (
            LedgerData,
            BaseReferences<_$KuralviDatabase, $LedgersTable, LedgerData>,
          ),
          LedgerData,
          PrefetchHooks Function()
        > {
  $$LedgersTableTableManager(_$KuralviDatabase db, $LedgersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<int> ruleVersion = const Value.absent(),
                Value<int> poolPaise = const Value.absent(),
                Value<int> totalGrossPaise = const Value.absent(),
                Value<int> totalNetPaise = const Value.absent(),
                Value<int> residualToFundPaise = const Value.absent(),
                Value<String> inputHash = const Value.absent(),
                Value<String> deviceResultHash = const Value.absent(),
                Value<String?> serverResultHash = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> publishedAt = const Value.absent(),
                Value<int?> disputeWindowEndsAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgersCompanion(
                id: id,
                groupId: groupId,
                orderId: orderId,
                ruleVersion: ruleVersion,
                poolPaise: poolPaise,
                totalGrossPaise: totalGrossPaise,
                totalNetPaise: totalNetPaise,
                residualToFundPaise: residualToFundPaise,
                inputHash: inputHash,
                deviceResultHash: deviceResultHash,
                serverResultHash: serverResultHash,
                verified: verified,
                status: status,
                publishedAt: publishedAt,
                disputeWindowEndsAt: disputeWindowEndsAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String orderId,
                required int ruleVersion,
                required int poolPaise,
                required int totalGrossPaise,
                required int totalNetPaise,
                required int residualToFundPaise,
                required String inputHash,
                required String deviceResultHash,
                Value<String?> serverResultHash = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                required String status,
                Value<int?> publishedAt = const Value.absent(),
                Value<int?> disputeWindowEndsAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => LedgersCompanion.insert(
                id: id,
                groupId: groupId,
                orderId: orderId,
                ruleVersion: ruleVersion,
                poolPaise: poolPaise,
                totalGrossPaise: totalGrossPaise,
                totalNetPaise: totalNetPaise,
                residualToFundPaise: residualToFundPaise,
                inputHash: inputHash,
                deviceResultHash: deviceResultHash,
                serverResultHash: serverResultHash,
                verified: verified,
                status: status,
                publishedAt: publishedAt,
                disputeWindowEndsAt: disputeWindowEndsAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgersTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $LedgersTable,
      LedgerData,
      $$LedgersTableFilterComposer,
      $$LedgersTableOrderingComposer,
      $$LedgersTableAnnotationComposer,
      $$LedgersTableCreateCompanionBuilder,
      $$LedgersTableUpdateCompanionBuilder,
      (
        LedgerData,
        BaseReferences<_$KuralviDatabase, $LedgersTable, LedgerData>,
      ),
      LedgerData,
      PrefetchHooks Function()
    >;
typedef $$LedgerLinesTableCreateCompanionBuilder =
    LedgerLinesCompanion Function({
      required String id,
      required String groupId,
      required String ledgerId,
      Value<String?> memberId,
      required String kind,
      Value<int?> units,
      Value<int?> ratePaise,
      required int amountPaise,
      required String explanationTa,
      required String explanationEn,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$LedgerLinesTableUpdateCompanionBuilder =
    LedgerLinesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> ledgerId,
      Value<String?> memberId,
      Value<String> kind,
      Value<int?> units,
      Value<int?> ratePaise,
      Value<int> amountPaise,
      Value<String> explanationTa,
      Value<String> explanationEn,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$LedgerLinesTableFilterComposer
    extends Composer<_$KuralviDatabase, $LedgerLinesTable> {
  $$LedgerLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratePaise => $composableBuilder(
    column: $table.ratePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanationTa => $composableBuilder(
    column: $table.explanationTa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanationEn => $composableBuilder(
    column: $table.explanationEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LedgerLinesTableOrderingComposer
    extends Composer<_$KuralviDatabase, $LedgerLinesTable> {
  $$LedgerLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratePaise => $composableBuilder(
    column: $table.ratePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanationTa => $composableBuilder(
    column: $table.explanationTa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanationEn => $composableBuilder(
    column: $table.explanationEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LedgerLinesTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $LedgerLinesTable> {
  $$LedgerLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<int> get ratePaise =>
      $composableBuilder(column: $table.ratePaise, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanationTa => $composableBuilder(
    column: $table.explanationTa,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanationEn => $composableBuilder(
    column: $table.explanationEn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$LedgerLinesTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $LedgerLinesTable,
          LedgerLineData,
          $$LedgerLinesTableFilterComposer,
          $$LedgerLinesTableOrderingComposer,
          $$LedgerLinesTableAnnotationComposer,
          $$LedgerLinesTableCreateCompanionBuilder,
          $$LedgerLinesTableUpdateCompanionBuilder,
          (
            LedgerLineData,
            BaseReferences<
              _$KuralviDatabase,
              $LedgerLinesTable,
              LedgerLineData
            >,
          ),
          LedgerLineData,
          PrefetchHooks Function()
        > {
  $$LedgerLinesTableTableManager(_$KuralviDatabase db, $LedgerLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> ledgerId = const Value.absent(),
                Value<String?> memberId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> units = const Value.absent(),
                Value<int?> ratePaise = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> explanationTa = const Value.absent(),
                Value<String> explanationEn = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerLinesCompanion(
                id: id,
                groupId: groupId,
                ledgerId: ledgerId,
                memberId: memberId,
                kind: kind,
                units: units,
                ratePaise: ratePaise,
                amountPaise: amountPaise,
                explanationTa: explanationTa,
                explanationEn: explanationEn,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String ledgerId,
                Value<String?> memberId = const Value.absent(),
                required String kind,
                Value<int?> units = const Value.absent(),
                Value<int?> ratePaise = const Value.absent(),
                required int amountPaise,
                required String explanationTa,
                required String explanationEn,
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => LedgerLinesCompanion.insert(
                id: id,
                groupId: groupId,
                ledgerId: ledgerId,
                memberId: memberId,
                kind: kind,
                units: units,
                ratePaise: ratePaise,
                amountPaise: amountPaise,
                explanationTa: explanationTa,
                explanationEn: explanationEn,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgerLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $LedgerLinesTable,
      LedgerLineData,
      $$LedgerLinesTableFilterComposer,
      $$LedgerLinesTableOrderingComposer,
      $$LedgerLinesTableAnnotationComposer,
      $$LedgerLinesTableCreateCompanionBuilder,
      $$LedgerLinesTableUpdateCompanionBuilder,
      (
        LedgerLineData,
        BaseReferences<_$KuralviDatabase, $LedgerLinesTable, LedgerLineData>,
      ),
      LedgerLineData,
      PrefetchHooks Function()
    >;
typedef $$DisputesTableCreateCompanionBuilder =
    DisputesCompanion Function({
      required String id,
      required String groupId,
      required String ledgerLineId,
      required String raisedByMemberId,
      required String reasonCode,
      Value<String?> voiceTranscript,
      Value<int?> claimedUnits,
      required String status,
      Value<String?> resolutionNote,
      Value<String?> resolvedBy,
      Value<int?> resolvedAt,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$DisputesTableUpdateCompanionBuilder =
    DisputesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> ledgerLineId,
      Value<String> raisedByMemberId,
      Value<String> reasonCode,
      Value<String?> voiceTranscript,
      Value<int?> claimedUnits,
      Value<String> status,
      Value<String?> resolutionNote,
      Value<String?> resolvedBy,
      Value<int?> resolvedAt,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$DisputesTableFilterComposer
    extends Composer<_$KuralviDatabase, $DisputesTable> {
  $$DisputesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ledgerLineId => $composableBuilder(
    column: $table.ledgerLineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get raisedByMemberId => $composableBuilder(
    column: $table.raisedByMemberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voiceTranscript => $composableBuilder(
    column: $table.voiceTranscript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get claimedUnits => $composableBuilder(
    column: $table.claimedUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resolutionNote => $composableBuilder(
    column: $table.resolutionNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resolvedBy => $composableBuilder(
    column: $table.resolvedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DisputesTableOrderingComposer
    extends Composer<_$KuralviDatabase, $DisputesTable> {
  $$DisputesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ledgerLineId => $composableBuilder(
    column: $table.ledgerLineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get raisedByMemberId => $composableBuilder(
    column: $table.raisedByMemberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceTranscript => $composableBuilder(
    column: $table.voiceTranscript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get claimedUnits => $composableBuilder(
    column: $table.claimedUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolutionNote => $composableBuilder(
    column: $table.resolutionNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolvedBy => $composableBuilder(
    column: $table.resolvedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DisputesTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $DisputesTable> {
  $$DisputesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get ledgerLineId => $composableBuilder(
    column: $table.ledgerLineId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get raisedByMemberId => $composableBuilder(
    column: $table.raisedByMemberId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voiceTranscript => $composableBuilder(
    column: $table.voiceTranscript,
    builder: (column) => column,
  );

  GeneratedColumn<int> get claimedUnits => $composableBuilder(
    column: $table.claimedUnits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get resolutionNote => $composableBuilder(
    column: $table.resolutionNote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resolvedBy => $composableBuilder(
    column: $table.resolvedBy,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$DisputesTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $DisputesTable,
          DisputeData,
          $$DisputesTableFilterComposer,
          $$DisputesTableOrderingComposer,
          $$DisputesTableAnnotationComposer,
          $$DisputesTableCreateCompanionBuilder,
          $$DisputesTableUpdateCompanionBuilder,
          (
            DisputeData,
            BaseReferences<_$KuralviDatabase, $DisputesTable, DisputeData>,
          ),
          DisputeData,
          PrefetchHooks Function()
        > {
  $$DisputesTableTableManager(_$KuralviDatabase db, $DisputesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DisputesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DisputesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DisputesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> ledgerLineId = const Value.absent(),
                Value<String> raisedByMemberId = const Value.absent(),
                Value<String> reasonCode = const Value.absent(),
                Value<String?> voiceTranscript = const Value.absent(),
                Value<int?> claimedUnits = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> resolutionNote = const Value.absent(),
                Value<String?> resolvedBy = const Value.absent(),
                Value<int?> resolvedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DisputesCompanion(
                id: id,
                groupId: groupId,
                ledgerLineId: ledgerLineId,
                raisedByMemberId: raisedByMemberId,
                reasonCode: reasonCode,
                voiceTranscript: voiceTranscript,
                claimedUnits: claimedUnits,
                status: status,
                resolutionNote: resolutionNote,
                resolvedBy: resolvedBy,
                resolvedAt: resolvedAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String ledgerLineId,
                required String raisedByMemberId,
                required String reasonCode,
                Value<String?> voiceTranscript = const Value.absent(),
                Value<int?> claimedUnits = const Value.absent(),
                required String status,
                Value<String?> resolutionNote = const Value.absent(),
                Value<String?> resolvedBy = const Value.absent(),
                Value<int?> resolvedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => DisputesCompanion.insert(
                id: id,
                groupId: groupId,
                ledgerLineId: ledgerLineId,
                raisedByMemberId: raisedByMemberId,
                reasonCode: reasonCode,
                voiceTranscript: voiceTranscript,
                claimedUnits: claimedUnits,
                status: status,
                resolutionNote: resolutionNote,
                resolvedBy: resolvedBy,
                resolvedAt: resolvedAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DisputesTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $DisputesTable,
      DisputeData,
      $$DisputesTableFilterComposer,
      $$DisputesTableOrderingComposer,
      $$DisputesTableAnnotationComposer,
      $$DisputesTableCreateCompanionBuilder,
      $$DisputesTableUpdateCompanionBuilder,
      (
        DisputeData,
        BaseReferences<_$KuralviDatabase, $DisputesTable, DisputeData>,
      ),
      DisputeData,
      PrefetchHooks Function()
    >;
typedef $$ApprovalsTableCreateCompanionBuilder =
    ApprovalsCompanion Function({
      required String id,
      required String groupId,
      required String ledgerId,
      required String profileId,
      required String roleAtApproval,
      required String decision,
      required bool pinVerified,
      required int decidedAt,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$ApprovalsTableUpdateCompanionBuilder =
    ApprovalsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> ledgerId,
      Value<String> profileId,
      Value<String> roleAtApproval,
      Value<String> decision,
      Value<bool> pinVerified,
      Value<int> decidedAt,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$ApprovalsTableFilterComposer
    extends Composer<_$KuralviDatabase, $ApprovalsTable> {
  $$ApprovalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roleAtApproval => $composableBuilder(
    column: $table.roleAtApproval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decision => $composableBuilder(
    column: $table.decision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinVerified => $composableBuilder(
    column: $table.pinVerified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ApprovalsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $ApprovalsTable> {
  $$ApprovalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roleAtApproval => $composableBuilder(
    column: $table.roleAtApproval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decision => $composableBuilder(
    column: $table.decision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinVerified => $composableBuilder(
    column: $table.pinVerified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ApprovalsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $ApprovalsTable> {
  $$ApprovalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get roleAtApproval => $composableBuilder(
    column: $table.roleAtApproval,
    builder: (column) => column,
  );

  GeneratedColumn<String> get decision =>
      $composableBuilder(column: $table.decision, builder: (column) => column);

  GeneratedColumn<bool> get pinVerified => $composableBuilder(
    column: $table.pinVerified,
    builder: (column) => column,
  );

  GeneratedColumn<int> get decidedAt =>
      $composableBuilder(column: $table.decidedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$ApprovalsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $ApprovalsTable,
          ApprovalData,
          $$ApprovalsTableFilterComposer,
          $$ApprovalsTableOrderingComposer,
          $$ApprovalsTableAnnotationComposer,
          $$ApprovalsTableCreateCompanionBuilder,
          $$ApprovalsTableUpdateCompanionBuilder,
          (
            ApprovalData,
            BaseReferences<_$KuralviDatabase, $ApprovalsTable, ApprovalData>,
          ),
          ApprovalData,
          PrefetchHooks Function()
        > {
  $$ApprovalsTableTableManager(_$KuralviDatabase db, $ApprovalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ApprovalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ApprovalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ApprovalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> ledgerId = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> roleAtApproval = const Value.absent(),
                Value<String> decision = const Value.absent(),
                Value<bool> pinVerified = const Value.absent(),
                Value<int> decidedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ApprovalsCompanion(
                id: id,
                groupId: groupId,
                ledgerId: ledgerId,
                profileId: profileId,
                roleAtApproval: roleAtApproval,
                decision: decision,
                pinVerified: pinVerified,
                decidedAt: decidedAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String ledgerId,
                required String profileId,
                required String roleAtApproval,
                required String decision,
                required bool pinVerified,
                required int decidedAt,
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => ApprovalsCompanion.insert(
                id: id,
                groupId: groupId,
                ledgerId: ledgerId,
                profileId: profileId,
                roleAtApproval: roleAtApproval,
                decision: decision,
                pinVerified: pinVerified,
                decidedAt: decidedAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ApprovalsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $ApprovalsTable,
      ApprovalData,
      $$ApprovalsTableFilterComposer,
      $$ApprovalsTableOrderingComposer,
      $$ApprovalsTableAnnotationComposer,
      $$ApprovalsTableCreateCompanionBuilder,
      $$ApprovalsTableUpdateCompanionBuilder,
      (
        ApprovalData,
        BaseReferences<_$KuralviDatabase, $ApprovalsTable, ApprovalData>,
      ),
      ApprovalData,
      PrefetchHooks Function()
    >;
typedef $$PayoutBatchesTableCreateCompanionBuilder =
    PayoutBatchesCompanion Function({
      required String id,
      required String groupId,
      required String ledgerId,
      required String status,
      required String provider,
      required String idempotencyKey,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$PayoutBatchesTableUpdateCompanionBuilder =
    PayoutBatchesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> ledgerId,
      Value<String> status,
      Value<String> provider,
      Value<String> idempotencyKey,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$PayoutBatchesTableFilterComposer
    extends Composer<_$KuralviDatabase, $PayoutBatchesTable> {
  $$PayoutBatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PayoutBatchesTableOrderingComposer
    extends Composer<_$KuralviDatabase, $PayoutBatchesTable> {
  $$PayoutBatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PayoutBatchesTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $PayoutBatchesTable> {
  $$PayoutBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$PayoutBatchesTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $PayoutBatchesTable,
          PayoutBatchData,
          $$PayoutBatchesTableFilterComposer,
          $$PayoutBatchesTableOrderingComposer,
          $$PayoutBatchesTableAnnotationComposer,
          $$PayoutBatchesTableCreateCompanionBuilder,
          $$PayoutBatchesTableUpdateCompanionBuilder,
          (
            PayoutBatchData,
            BaseReferences<
              _$KuralviDatabase,
              $PayoutBatchesTable,
              PayoutBatchData
            >,
          ),
          PayoutBatchData,
          PrefetchHooks Function()
        > {
  $$PayoutBatchesTableTableManager(
    _$KuralviDatabase db,
    $PayoutBatchesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayoutBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayoutBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayoutBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> ledgerId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PayoutBatchesCompanion(
                id: id,
                groupId: groupId,
                ledgerId: ledgerId,
                status: status,
                provider: provider,
                idempotencyKey: idempotencyKey,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String ledgerId,
                required String status,
                required String provider,
                required String idempotencyKey,
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => PayoutBatchesCompanion.insert(
                id: id,
                groupId: groupId,
                ledgerId: ledgerId,
                status: status,
                provider: provider,
                idempotencyKey: idempotencyKey,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PayoutBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $PayoutBatchesTable,
      PayoutBatchData,
      $$PayoutBatchesTableFilterComposer,
      $$PayoutBatchesTableOrderingComposer,
      $$PayoutBatchesTableAnnotationComposer,
      $$PayoutBatchesTableCreateCompanionBuilder,
      $$PayoutBatchesTableUpdateCompanionBuilder,
      (
        PayoutBatchData,
        BaseReferences<_$KuralviDatabase, $PayoutBatchesTable, PayoutBatchData>,
      ),
      PayoutBatchData,
      PrefetchHooks Function()
    >;
typedef $$PayoutTxnsTableCreateCompanionBuilder =
    PayoutTxnsCompanion Function({
      required String id,
      required String groupId,
      required String batchId,
      required String memberId,
      required int amountPaise,
      required String status,
      Value<String?> providerRef,
      Value<int> attempts,
      Value<String?> lastError,
      Value<int?> receiptSpokenAt,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$PayoutTxnsTableUpdateCompanionBuilder =
    PayoutTxnsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> batchId,
      Value<String> memberId,
      Value<int> amountPaise,
      Value<String> status,
      Value<String?> providerRef,
      Value<int> attempts,
      Value<String?> lastError,
      Value<int?> receiptSpokenAt,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$PayoutTxnsTableFilterComposer
    extends Composer<_$KuralviDatabase, $PayoutTxnsTable> {
  $$PayoutTxnsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerRef => $composableBuilder(
    column: $table.providerRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receiptSpokenAt => $composableBuilder(
    column: $table.receiptSpokenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PayoutTxnsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $PayoutTxnsTable> {
  $$PayoutTxnsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerRef => $composableBuilder(
    column: $table.providerRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receiptSpokenAt => $composableBuilder(
    column: $table.receiptSpokenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PayoutTxnsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $PayoutTxnsTable> {
  $$PayoutTxnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get providerRef => $composableBuilder(
    column: $table.providerRef,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get receiptSpokenAt => $composableBuilder(
    column: $table.receiptSpokenAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$PayoutTxnsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $PayoutTxnsTable,
          PayoutTxnData,
          $$PayoutTxnsTableFilterComposer,
          $$PayoutTxnsTableOrderingComposer,
          $$PayoutTxnsTableAnnotationComposer,
          $$PayoutTxnsTableCreateCompanionBuilder,
          $$PayoutTxnsTableUpdateCompanionBuilder,
          (
            PayoutTxnData,
            BaseReferences<_$KuralviDatabase, $PayoutTxnsTable, PayoutTxnData>,
          ),
          PayoutTxnData,
          PrefetchHooks Function()
        > {
  $$PayoutTxnsTableTableManager(_$KuralviDatabase db, $PayoutTxnsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayoutTxnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayoutTxnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayoutTxnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> batchId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> providerRef = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> receiptSpokenAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PayoutTxnsCompanion(
                id: id,
                groupId: groupId,
                batchId: batchId,
                memberId: memberId,
                amountPaise: amountPaise,
                status: status,
                providerRef: providerRef,
                attempts: attempts,
                lastError: lastError,
                receiptSpokenAt: receiptSpokenAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String batchId,
                required String memberId,
                required int amountPaise,
                required String status,
                Value<String?> providerRef = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> receiptSpokenAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => PayoutTxnsCompanion.insert(
                id: id,
                groupId: groupId,
                batchId: batchId,
                memberId: memberId,
                amountPaise: amountPaise,
                status: status,
                providerRef: providerRef,
                attempts: attempts,
                lastError: lastError,
                receiptSpokenAt: receiptSpokenAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PayoutTxnsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $PayoutTxnsTable,
      PayoutTxnData,
      $$PayoutTxnsTableFilterComposer,
      $$PayoutTxnsTableOrderingComposer,
      $$PayoutTxnsTableAnnotationComposer,
      $$PayoutTxnsTableCreateCompanionBuilder,
      $$PayoutTxnsTableUpdateCompanionBuilder,
      (
        PayoutTxnData,
        BaseReferences<_$KuralviDatabase, $PayoutTxnsTable, PayoutTxnData>,
      ),
      PayoutTxnData,
      PrefetchHooks Function()
    >;
typedef $$AnnouncementsTableCreateCompanionBuilder =
    AnnouncementsCompanion Function({
      required String id,
      required String groupId,
      required String authorProfileId,
      required String textTa,
      required String textEn,
      Value<String?> audioRef,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$AnnouncementsTableUpdateCompanionBuilder =
    AnnouncementsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> authorProfileId,
      Value<String> textTa,
      Value<String> textEn,
      Value<String?> audioRef,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$AnnouncementsTableFilterComposer
    extends Composer<_$KuralviDatabase, $AnnouncementsTable> {
  $$AnnouncementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorProfileId => $composableBuilder(
    column: $table.authorProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textTa => $composableBuilder(
    column: $table.textTa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textEn => $composableBuilder(
    column: $table.textEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioRef => $composableBuilder(
    column: $table.audioRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnnouncementsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $AnnouncementsTable> {
  $$AnnouncementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorProfileId => $composableBuilder(
    column: $table.authorProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textTa => $composableBuilder(
    column: $table.textTa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textEn => $composableBuilder(
    column: $table.textEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioRef => $composableBuilder(
    column: $table.audioRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnnouncementsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $AnnouncementsTable> {
  $$AnnouncementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get authorProfileId => $composableBuilder(
    column: $table.authorProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textTa =>
      $composableBuilder(column: $table.textTa, builder: (column) => column);

  GeneratedColumn<String> get textEn =>
      $composableBuilder(column: $table.textEn, builder: (column) => column);

  GeneratedColumn<String> get audioRef =>
      $composableBuilder(column: $table.audioRef, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$AnnouncementsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $AnnouncementsTable,
          AnnouncementData,
          $$AnnouncementsTableFilterComposer,
          $$AnnouncementsTableOrderingComposer,
          $$AnnouncementsTableAnnotationComposer,
          $$AnnouncementsTableCreateCompanionBuilder,
          $$AnnouncementsTableUpdateCompanionBuilder,
          (
            AnnouncementData,
            BaseReferences<
              _$KuralviDatabase,
              $AnnouncementsTable,
              AnnouncementData
            >,
          ),
          AnnouncementData,
          PrefetchHooks Function()
        > {
  $$AnnouncementsTableTableManager(
    _$KuralviDatabase db,
    $AnnouncementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnnouncementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnnouncementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnnouncementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> authorProfileId = const Value.absent(),
                Value<String> textTa = const Value.absent(),
                Value<String> textEn = const Value.absent(),
                Value<String?> audioRef = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnnouncementsCompanion(
                id: id,
                groupId: groupId,
                authorProfileId: authorProfileId,
                textTa: textTa,
                textEn: textEn,
                audioRef: audioRef,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String authorProfileId,
                required String textTa,
                required String textEn,
                Value<String?> audioRef = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => AnnouncementsCompanion.insert(
                id: id,
                groupId: groupId,
                authorProfileId: authorProfileId,
                textTa: textTa,
                textEn: textEn,
                audioRef: audioRef,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnnouncementsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $AnnouncementsTable,
      AnnouncementData,
      $$AnnouncementsTableFilterComposer,
      $$AnnouncementsTableOrderingComposer,
      $$AnnouncementsTableAnnotationComposer,
      $$AnnouncementsTableCreateCompanionBuilder,
      $$AnnouncementsTableUpdateCompanionBuilder,
      (
        AnnouncementData,
        BaseReferences<
          _$KuralviDatabase,
          $AnnouncementsTable,
          AnnouncementData
        >,
      ),
      AnnouncementData,
      PrefetchHooks Function()
    >;
typedef $$AnnouncementReceiptsTableCreateCompanionBuilder =
    AnnouncementReceiptsCompanion Function({
      required String id,
      required String groupId,
      required String announcementId,
      required String memberId,
      Value<int?> deliveredAt,
      Value<int?> heardAt,
      Value<int> version,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String originDeviceId,
      Value<int> rowid,
    });
typedef $$AnnouncementReceiptsTableUpdateCompanionBuilder =
    AnnouncementReceiptsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> announcementId,
      Value<String> memberId,
      Value<int?> deliveredAt,
      Value<int?> heardAt,
      Value<int> version,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> originDeviceId,
      Value<int> rowid,
    });

class $$AnnouncementReceiptsTableFilterComposer
    extends Composer<_$KuralviDatabase, $AnnouncementReceiptsTable> {
  $$AnnouncementReceiptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get announcementId => $composableBuilder(
    column: $table.announcementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heardAt => $composableBuilder(
    column: $table.heardAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnnouncementReceiptsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $AnnouncementReceiptsTable> {
  $$AnnouncementReceiptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get announcementId => $composableBuilder(
    column: $table.announcementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heardAt => $composableBuilder(
    column: $table.heardAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnnouncementReceiptsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $AnnouncementReceiptsTable> {
  $$AnnouncementReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get announcementId => $composableBuilder(
    column: $table.announcementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<int> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get heardAt =>
      $composableBuilder(column: $table.heardAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );
}

class $$AnnouncementReceiptsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $AnnouncementReceiptsTable,
          AnnouncementReceiptData,
          $$AnnouncementReceiptsTableFilterComposer,
          $$AnnouncementReceiptsTableOrderingComposer,
          $$AnnouncementReceiptsTableAnnotationComposer,
          $$AnnouncementReceiptsTableCreateCompanionBuilder,
          $$AnnouncementReceiptsTableUpdateCompanionBuilder,
          (
            AnnouncementReceiptData,
            BaseReferences<
              _$KuralviDatabase,
              $AnnouncementReceiptsTable,
              AnnouncementReceiptData
            >,
          ),
          AnnouncementReceiptData,
          PrefetchHooks Function()
        > {
  $$AnnouncementReceiptsTableTableManager(
    _$KuralviDatabase db,
    $AnnouncementReceiptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnnouncementReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnnouncementReceiptsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AnnouncementReceiptsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> announcementId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<int?> deliveredAt = const Value.absent(),
                Value<int?> heardAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnnouncementReceiptsCompanion(
                id: id,
                groupId: groupId,
                announcementId: announcementId,
                memberId: memberId,
                deliveredAt: deliveredAt,
                heardAt: heardAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String announcementId,
                required String memberId,
                Value<int?> deliveredAt = const Value.absent(),
                Value<int?> heardAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String originDeviceId,
                Value<int> rowid = const Value.absent(),
              }) => AnnouncementReceiptsCompanion.insert(
                id: id,
                groupId: groupId,
                announcementId: announcementId,
                memberId: memberId,
                deliveredAt: deliveredAt,
                heardAt: heardAt,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                originDeviceId: originDeviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnnouncementReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $AnnouncementReceiptsTable,
      AnnouncementReceiptData,
      $$AnnouncementReceiptsTableFilterComposer,
      $$AnnouncementReceiptsTableOrderingComposer,
      $$AnnouncementReceiptsTableAnnotationComposer,
      $$AnnouncementReceiptsTableCreateCompanionBuilder,
      $$AnnouncementReceiptsTableUpdateCompanionBuilder,
      (
        AnnouncementReceiptData,
        BaseReferences<
          _$KuralviDatabase,
          $AnnouncementReceiptsTable,
          AnnouncementReceiptData
        >,
      ),
      AnnouncementReceiptData,
      PrefetchHooks Function()
    >;
typedef $$AuditLogsTableCreateCompanionBuilder =
    AuditLogsCompanion Function({
      required String id,
      required String groupId,
      required int at,
      Value<String?> actorProfileId,
      required String actorKind,
      required String action,
      required String entity,
      required String entityId,
      Value<String?> beforeJson,
      Value<String?> afterJson,
      Value<String?> proposalId,
      required String deviceId,
      required String prevHash,
      required String rowHash,
      Value<int> rowid,
    });
typedef $$AuditLogsTableUpdateCompanionBuilder =
    AuditLogsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<int> at,
      Value<String?> actorProfileId,
      Value<String> actorKind,
      Value<String> action,
      Value<String> entity,
      Value<String> entityId,
      Value<String?> beforeJson,
      Value<String?> afterJson,
      Value<String?> proposalId,
      Value<String> deviceId,
      Value<String> prevHash,
      Value<String> rowHash,
      Value<int> rowid,
    });

class $$AuditLogsTableFilterComposer
    extends Composer<_$KuralviDatabase, $AuditLogsTable> {
  $$AuditLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorProfileId => $composableBuilder(
    column: $table.actorProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorKind => $composableBuilder(
    column: $table.actorKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afterJson => $composableBuilder(
    column: $table.afterJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proposalId => $composableBuilder(
    column: $table.proposalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prevHash => $composableBuilder(
    column: $table.prevHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowHash => $composableBuilder(
    column: $table.rowHash,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditLogsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $AuditLogsTable> {
  $$AuditLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorProfileId => $composableBuilder(
    column: $table.actorProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorKind => $composableBuilder(
    column: $table.actorKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afterJson => $composableBuilder(
    column: $table.afterJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proposalId => $composableBuilder(
    column: $table.proposalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prevHash => $composableBuilder(
    column: $table.prevHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowHash => $composableBuilder(
    column: $table.rowHash,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditLogsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $AuditLogsTable> {
  $$AuditLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get actorProfileId => $composableBuilder(
    column: $table.actorProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actorKind =>
      $composableBuilder(column: $table.actorKind, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get afterJson =>
      $composableBuilder(column: $table.afterJson, builder: (column) => column);

  GeneratedColumn<String> get proposalId => $composableBuilder(
    column: $table.proposalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get prevHash =>
      $composableBuilder(column: $table.prevHash, builder: (column) => column);

  GeneratedColumn<String> get rowHash =>
      $composableBuilder(column: $table.rowHash, builder: (column) => column);
}

class $$AuditLogsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $AuditLogsTable,
          AuditLogData,
          $$AuditLogsTableFilterComposer,
          $$AuditLogsTableOrderingComposer,
          $$AuditLogsTableAnnotationComposer,
          $$AuditLogsTableCreateCompanionBuilder,
          $$AuditLogsTableUpdateCompanionBuilder,
          (
            AuditLogData,
            BaseReferences<_$KuralviDatabase, $AuditLogsTable, AuditLogData>,
          ),
          AuditLogData,
          PrefetchHooks Function()
        > {
  $$AuditLogsTableTableManager(_$KuralviDatabase db, $AuditLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String?> actorProfileId = const Value.absent(),
                Value<String> actorKind = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String?> beforeJson = const Value.absent(),
                Value<String?> afterJson = const Value.absent(),
                Value<String?> proposalId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> prevHash = const Value.absent(),
                Value<String> rowHash = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditLogsCompanion(
                id: id,
                groupId: groupId,
                at: at,
                actorProfileId: actorProfileId,
                actorKind: actorKind,
                action: action,
                entity: entity,
                entityId: entityId,
                beforeJson: beforeJson,
                afterJson: afterJson,
                proposalId: proposalId,
                deviceId: deviceId,
                prevHash: prevHash,
                rowHash: rowHash,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required int at,
                Value<String?> actorProfileId = const Value.absent(),
                required String actorKind,
                required String action,
                required String entity,
                required String entityId,
                Value<String?> beforeJson = const Value.absent(),
                Value<String?> afterJson = const Value.absent(),
                Value<String?> proposalId = const Value.absent(),
                required String deviceId,
                required String prevHash,
                required String rowHash,
                Value<int> rowid = const Value.absent(),
              }) => AuditLogsCompanion.insert(
                id: id,
                groupId: groupId,
                at: at,
                actorProfileId: actorProfileId,
                actorKind: actorKind,
                action: action,
                entity: entity,
                entityId: entityId,
                beforeJson: beforeJson,
                afterJson: afterJson,
                proposalId: proposalId,
                deviceId: deviceId,
                prevHash: prevHash,
                rowHash: rowHash,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $AuditLogsTable,
      AuditLogData,
      $$AuditLogsTableFilterComposer,
      $$AuditLogsTableOrderingComposer,
      $$AuditLogsTableAnnotationComposer,
      $$AuditLogsTableCreateCompanionBuilder,
      $$AuditLogsTableUpdateCompanionBuilder,
      (
        AuditLogData,
        BaseReferences<_$KuralviDatabase, $AuditLogsTable, AuditLogData>,
      ),
      AuditLogData,
      PrefetchHooks Function()
    >;
typedef $$CaseMemoriesTableCreateCompanionBuilder =
    CaseMemoriesCompanion Function({
      required String id,
      required String groupId,
      required String orderId,
      required int turnNo,
      required String role,
      required String contentJson,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$CaseMemoriesTableUpdateCompanionBuilder =
    CaseMemoriesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> orderId,
      Value<int> turnNo,
      Value<String> role,
      Value<String> contentJson,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$CaseMemoriesTableFilterComposer
    extends Composer<_$KuralviDatabase, $CaseMemoriesTable> {
  $$CaseMemoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get turnNo => $composableBuilder(
    column: $table.turnNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CaseMemoriesTableOrderingComposer
    extends Composer<_$KuralviDatabase, $CaseMemoriesTable> {
  $$CaseMemoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get turnNo => $composableBuilder(
    column: $table.turnNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CaseMemoriesTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $CaseMemoriesTable> {
  $$CaseMemoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<int> get turnNo =>
      $composableBuilder(column: $table.turnNo, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CaseMemoriesTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $CaseMemoriesTable,
          CaseMemoryData,
          $$CaseMemoriesTableFilterComposer,
          $$CaseMemoriesTableOrderingComposer,
          $$CaseMemoriesTableAnnotationComposer,
          $$CaseMemoriesTableCreateCompanionBuilder,
          $$CaseMemoriesTableUpdateCompanionBuilder,
          (
            CaseMemoryData,
            BaseReferences<
              _$KuralviDatabase,
              $CaseMemoriesTable,
              CaseMemoryData
            >,
          ),
          CaseMemoryData,
          PrefetchHooks Function()
        > {
  $$CaseMemoriesTableTableManager(
    _$KuralviDatabase db,
    $CaseMemoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CaseMemoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CaseMemoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CaseMemoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<int> turnNo = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> contentJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CaseMemoriesCompanion(
                id: id,
                groupId: groupId,
                orderId: orderId,
                turnNo: turnNo,
                role: role,
                contentJson: contentJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String orderId,
                required int turnNo,
                required String role,
                required String contentJson,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CaseMemoriesCompanion.insert(
                id: id,
                groupId: groupId,
                orderId: orderId,
                turnNo: turnNo,
                role: role,
                contentJson: contentJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CaseMemoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $CaseMemoriesTable,
      CaseMemoryData,
      $$CaseMemoriesTableFilterComposer,
      $$CaseMemoriesTableOrderingComposer,
      $$CaseMemoriesTableAnnotationComposer,
      $$CaseMemoriesTableCreateCompanionBuilder,
      $$CaseMemoriesTableUpdateCompanionBuilder,
      (
        CaseMemoryData,
        BaseReferences<_$KuralviDatabase, $CaseMemoriesTable, CaseMemoryData>,
      ),
      CaseMemoryData,
      PrefetchHooks Function()
    >;
typedef $$OpLogsTableCreateCompanionBuilder =
    OpLogsCompanion Function({
      required String opId,
      required String deviceId,
      required String profileId,
      required String entity,
      required String entityId,
      required int baseVersion,
      required String opType,
      required String payloadJson,
      required int createdAt,
      required String state,
      Value<int> attempts,
      Value<String?> lastError,
      Value<int?> serverSeq,
      Value<int> rowid,
    });
typedef $$OpLogsTableUpdateCompanionBuilder =
    OpLogsCompanion Function({
      Value<String> opId,
      Value<String> deviceId,
      Value<String> profileId,
      Value<String> entity,
      Value<String> entityId,
      Value<int> baseVersion,
      Value<String> opType,
      Value<String> payloadJson,
      Value<int> createdAt,
      Value<String> state,
      Value<int> attempts,
      Value<String?> lastError,
      Value<int?> serverSeq,
      Value<int> rowid,
    });

class $$OpLogsTableFilterComposer
    extends Composer<_$KuralviDatabase, $OpLogsTable> {
  $$OpLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OpLogsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $OpLogsTable> {
  $$OpLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OpLogsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $OpLogsTable> {
  $$OpLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get opType =>
      $composableBuilder(column: $table.opType, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);
}

class $$OpLogsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $OpLogsTable,
          OpLogData,
          $$OpLogsTableFilterComposer,
          $$OpLogsTableOrderingComposer,
          $$OpLogsTableAnnotationComposer,
          $$OpLogsTableCreateCompanionBuilder,
          $$OpLogsTableUpdateCompanionBuilder,
          (
            OpLogData,
            BaseReferences<_$KuralviDatabase, $OpLogsTable, OpLogData>,
          ),
          OpLogData,
          PrefetchHooks Function()
        > {
  $$OpLogsTableTableManager(_$KuralviDatabase db, $OpLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OpLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OpLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OpLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> opId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<int> baseVersion = const Value.absent(),
                Value<String> opType = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OpLogsCompanion(
                opId: opId,
                deviceId: deviceId,
                profileId: profileId,
                entity: entity,
                entityId: entityId,
                baseVersion: baseVersion,
                opType: opType,
                payloadJson: payloadJson,
                createdAt: createdAt,
                state: state,
                attempts: attempts,
                lastError: lastError,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String opId,
                required String deviceId,
                required String profileId,
                required String entity,
                required String entityId,
                required int baseVersion,
                required String opType,
                required String payloadJson,
                required int createdAt,
                required String state,
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OpLogsCompanion.insert(
                opId: opId,
                deviceId: deviceId,
                profileId: profileId,
                entity: entity,
                entityId: entityId,
                baseVersion: baseVersion,
                opType: opType,
                payloadJson: payloadJson,
                createdAt: createdAt,
                state: state,
                attempts: attempts,
                lastError: lastError,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OpLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $OpLogsTable,
      OpLogData,
      $$OpLogsTableFilterComposer,
      $$OpLogsTableOrderingComposer,
      $$OpLogsTableAnnotationComposer,
      $$OpLogsTableCreateCompanionBuilder,
      $$OpLogsTableUpdateCompanionBuilder,
      (OpLogData, BaseReferences<_$KuralviDatabase, $OpLogsTable, OpLogData>),
      OpLogData,
      PrefetchHooks Function()
    >;
typedef $$SyncCursorsTableCreateCompanionBuilder =
    SyncCursorsCompanion Function({
      Value<int> id,
      Value<int> lastPullSeq,
      Value<int?> lastPushAt,
      Value<int?> lastPullAt,
    });
typedef $$SyncCursorsTableUpdateCompanionBuilder =
    SyncCursorsCompanion Function({
      Value<int> id,
      Value<int> lastPullSeq,
      Value<int?> lastPushAt,
      Value<int?> lastPullAt,
    });

class $$SyncCursorsTableFilterComposer
    extends Composer<_$KuralviDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableFilterComposer({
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

  ColumnFilters<int> get lastPullSeq => $composableBuilder(
    column: $table.lastPullSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPushAt => $composableBuilder(
    column: $table.lastPushAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCursorsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableOrderingComposer({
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

  ColumnOrderings<int> get lastPullSeq => $composableBuilder(
    column: $table.lastPullSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPushAt => $composableBuilder(
    column: $table.lastPushAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCursorsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lastPullSeq => $composableBuilder(
    column: $table.lastPullSeq,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPushAt => $composableBuilder(
    column: $table.lastPushAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => column,
  );
}

class $$SyncCursorsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $SyncCursorsTable,
          SyncCursorData,
          $$SyncCursorsTableFilterComposer,
          $$SyncCursorsTableOrderingComposer,
          $$SyncCursorsTableAnnotationComposer,
          $$SyncCursorsTableCreateCompanionBuilder,
          $$SyncCursorsTableUpdateCompanionBuilder,
          (
            SyncCursorData,
            BaseReferences<
              _$KuralviDatabase,
              $SyncCursorsTable,
              SyncCursorData
            >,
          ),
          SyncCursorData,
          PrefetchHooks Function()
        > {
  $$SyncCursorsTableTableManager(_$KuralviDatabase db, $SyncCursorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCursorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCursorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCursorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lastPullSeq = const Value.absent(),
                Value<int?> lastPushAt = const Value.absent(),
                Value<int?> lastPullAt = const Value.absent(),
              }) => SyncCursorsCompanion(
                id: id,
                lastPullSeq: lastPullSeq,
                lastPushAt: lastPushAt,
                lastPullAt: lastPullAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lastPullSeq = const Value.absent(),
                Value<int?> lastPushAt = const Value.absent(),
                Value<int?> lastPullAt = const Value.absent(),
              }) => SyncCursorsCompanion.insert(
                id: id,
                lastPullSeq: lastPullSeq,
                lastPushAt: lastPushAt,
                lastPullAt: lastPullAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCursorsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $SyncCursorsTable,
      SyncCursorData,
      $$SyncCursorsTableFilterComposer,
      $$SyncCursorsTableOrderingComposer,
      $$SyncCursorsTableAnnotationComposer,
      $$SyncCursorsTableCreateCompanionBuilder,
      $$SyncCursorsTableUpdateCompanionBuilder,
      (
        SyncCursorData,
        BaseReferences<_$KuralviDatabase, $SyncCursorsTable, SyncCursorData>,
      ),
      SyncCursorData,
      PrefetchHooks Function()
    >;
typedef $$ModelRegistriesTableCreateCompanionBuilder =
    ModelRegistriesCompanion Function({
      required String name,
      required String kind,
      required String version,
      required String sha256,
      required String path,
      required int sizeBytes,
      required String status,
      Value<int> rowid,
    });
typedef $$ModelRegistriesTableUpdateCompanionBuilder =
    ModelRegistriesCompanion Function({
      Value<String> name,
      Value<String> kind,
      Value<String> version,
      Value<String> sha256,
      Value<String> path,
      Value<int> sizeBytes,
      Value<String> status,
      Value<int> rowid,
    });

class $$ModelRegistriesTableFilterComposer
    extends Composer<_$KuralviDatabase, $ModelRegistriesTable> {
  $$ModelRegistriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ModelRegistriesTableOrderingComposer
    extends Composer<_$KuralviDatabase, $ModelRegistriesTable> {
  $$ModelRegistriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModelRegistriesTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $ModelRegistriesTable> {
  $$ModelRegistriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$ModelRegistriesTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $ModelRegistriesTable,
          ModelRegistryData,
          $$ModelRegistriesTableFilterComposer,
          $$ModelRegistriesTableOrderingComposer,
          $$ModelRegistriesTableAnnotationComposer,
          $$ModelRegistriesTableCreateCompanionBuilder,
          $$ModelRegistriesTableUpdateCompanionBuilder,
          (
            ModelRegistryData,
            BaseReferences<
              _$KuralviDatabase,
              $ModelRegistriesTable,
              ModelRegistryData
            >,
          ),
          ModelRegistryData,
          PrefetchHooks Function()
        > {
  $$ModelRegistriesTableTableManager(
    _$KuralviDatabase db,
    $ModelRegistriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelRegistriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelRegistriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelRegistriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModelRegistriesCompanion(
                name: name,
                kind: kind,
                version: version,
                sha256: sha256,
                path: path,
                sizeBytes: sizeBytes,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                required String kind,
                required String version,
                required String sha256,
                required String path,
                required int sizeBytes,
                required String status,
                Value<int> rowid = const Value.absent(),
              }) => ModelRegistriesCompanion.insert(
                name: name,
                kind: kind,
                version: version,
                sha256: sha256,
                path: path,
                sizeBytes: sizeBytes,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ModelRegistriesTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $ModelRegistriesTable,
      ModelRegistryData,
      $$ModelRegistriesTableFilterComposer,
      $$ModelRegistriesTableOrderingComposer,
      $$ModelRegistriesTableAnnotationComposer,
      $$ModelRegistriesTableCreateCompanionBuilder,
      $$ModelRegistriesTableUpdateCompanionBuilder,
      (
        ModelRegistryData,
        BaseReferences<
          _$KuralviDatabase,
          $ModelRegistriesTable,
          ModelRegistryData
        >,
      ),
      ModelRegistryData,
      PrefetchHooks Function()
    >;
typedef $$LocalMetricsTableCreateCompanionBuilder =
    LocalMetricsCompanion Function({
      required String id,
      required int ts,
      required String name,
      required int valueMilli,
      required String tagsJson,
      Value<int> rowid,
    });
typedef $$LocalMetricsTableUpdateCompanionBuilder =
    LocalMetricsCompanion Function({
      Value<String> id,
      Value<int> ts,
      Value<String> name,
      Value<int> valueMilli,
      Value<String> tagsJson,
      Value<int> rowid,
    });

class $$LocalMetricsTableFilterComposer
    extends Composer<_$KuralviDatabase, $LocalMetricsTable> {
  $$LocalMetricsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ts => $composableBuilder(
    column: $table.ts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueMilli => $composableBuilder(
    column: $table.valueMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMetricsTableOrderingComposer
    extends Composer<_$KuralviDatabase, $LocalMetricsTable> {
  $$LocalMetricsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ts => $composableBuilder(
    column: $table.ts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueMilli => $composableBuilder(
    column: $table.valueMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMetricsTableAnnotationComposer
    extends Composer<_$KuralviDatabase, $LocalMetricsTable> {
  $$LocalMetricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ts =>
      $composableBuilder(column: $table.ts, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get valueMilli => $composableBuilder(
    column: $table.valueMilli,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);
}

class $$LocalMetricsTableTableManager
    extends
        RootTableManager<
          _$KuralviDatabase,
          $LocalMetricsTable,
          LocalMetricData,
          $$LocalMetricsTableFilterComposer,
          $$LocalMetricsTableOrderingComposer,
          $$LocalMetricsTableAnnotationComposer,
          $$LocalMetricsTableCreateCompanionBuilder,
          $$LocalMetricsTableUpdateCompanionBuilder,
          (
            LocalMetricData,
            BaseReferences<
              _$KuralviDatabase,
              $LocalMetricsTable,
              LocalMetricData
            >,
          ),
          LocalMetricData,
          PrefetchHooks Function()
        > {
  $$LocalMetricsTableTableManager(
    _$KuralviDatabase db,
    $LocalMetricsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMetricsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMetricsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMetricsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> ts = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> valueMilli = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMetricsCompanion(
                id: id,
                ts: ts,
                name: name,
                valueMilli: valueMilli,
                tagsJson: tagsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int ts,
                required String name,
                required int valueMilli,
                required String tagsJson,
                Value<int> rowid = const Value.absent(),
              }) => LocalMetricsCompanion.insert(
                id: id,
                ts: ts,
                name: name,
                valueMilli: valueMilli,
                tagsJson: tagsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMetricsTableProcessedTableManager =
    ProcessedTableManager<
      _$KuralviDatabase,
      $LocalMetricsTable,
      LocalMetricData,
      $$LocalMetricsTableFilterComposer,
      $$LocalMetricsTableOrderingComposer,
      $$LocalMetricsTableAnnotationComposer,
      $$LocalMetricsTableCreateCompanionBuilder,
      $$LocalMetricsTableUpdateCompanionBuilder,
      (
        LocalMetricData,
        BaseReferences<_$KuralviDatabase, $LocalMetricsTable, LocalMetricData>,
      ),
      LocalMetricData,
      PrefetchHooks Function()
    >;

class $KuralviDatabaseManager {
  final _$KuralviDatabase _db;
  $KuralviDatabaseManager(this._db);
  $$GroupsTableTableManager get groups =>
      $$GroupsTableTableManager(_db, _db.groups);
  $$MembersTableTableManager get members =>
      $$MembersTableTableManager(_db, _db.members);
  $$AvailabilitiesTableTableManager get availabilities =>
      $$AvailabilitiesTableTableManager(_db, _db.availabilities);
  $$ConsentsTableTableManager get consents =>
      $$ConsentsTableTableManager(_db, _db.consents);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db, _db.orders);
  $$BomLinesTableTableManager get bomLines =>
      $$BomLinesTableTableManager(_db, _db.bomLines);
  $$PayoutRulesTableTableManager get payoutRules =>
      $$PayoutRulesTableTableManager(_db, _db.payoutRules);
  $$AllocationLinesTableTableManager get allocationLines =>
      $$AllocationLinesTableTableManager(_db, _db.allocationLines);
  $$ProgressEntriesTableTableManager get progressEntries =>
      $$ProgressEntriesTableTableManager(_db, _db.progressEntries);
  $$DelayAlertsTableTableManager get delayAlerts =>
      $$DelayAlertsTableTableManager(_db, _db.delayAlerts);
  $$ProposalsTableTableManager get proposals =>
      $$ProposalsTableTableManager(_db, _db.proposals);
  $$LedgersTableTableManager get ledgers =>
      $$LedgersTableTableManager(_db, _db.ledgers);
  $$LedgerLinesTableTableManager get ledgerLines =>
      $$LedgerLinesTableTableManager(_db, _db.ledgerLines);
  $$DisputesTableTableManager get disputes =>
      $$DisputesTableTableManager(_db, _db.disputes);
  $$ApprovalsTableTableManager get approvals =>
      $$ApprovalsTableTableManager(_db, _db.approvals);
  $$PayoutBatchesTableTableManager get payoutBatches =>
      $$PayoutBatchesTableTableManager(_db, _db.payoutBatches);
  $$PayoutTxnsTableTableManager get payoutTxns =>
      $$PayoutTxnsTableTableManager(_db, _db.payoutTxns);
  $$AnnouncementsTableTableManager get announcements =>
      $$AnnouncementsTableTableManager(_db, _db.announcements);
  $$AnnouncementReceiptsTableTableManager get announcementReceipts =>
      $$AnnouncementReceiptsTableTableManager(_db, _db.announcementReceipts);
  $$AuditLogsTableTableManager get auditLogs =>
      $$AuditLogsTableTableManager(_db, _db.auditLogs);
  $$CaseMemoriesTableTableManager get caseMemories =>
      $$CaseMemoriesTableTableManager(_db, _db.caseMemories);
  $$OpLogsTableTableManager get opLogs =>
      $$OpLogsTableTableManager(_db, _db.opLogs);
  $$SyncCursorsTableTableManager get syncCursors =>
      $$SyncCursorsTableTableManager(_db, _db.syncCursors);
  $$ModelRegistriesTableTableManager get modelRegistries =>
      $$ModelRegistriesTableTableManager(_db, _db.modelRegistries);
  $$LocalMetricsTableTableManager get localMetrics =>
      $$LocalMetricsTableTableManager(_db, _db.localMetrics);
}
