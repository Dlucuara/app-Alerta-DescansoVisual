// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => _isSingleRow,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeEnabledMeta = const VerificationMeta(
    'activeEnabled',
  );
  @override
  late final GeneratedColumn<bool> activeEnabled = GeneratedColumn<bool>(
    'active_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _activeIntervalSecondsMeta =
      const VerificationMeta('activeIntervalSeconds');
  @override
  late final GeneratedColumn<int> activeIntervalSeconds = GeneratedColumn<int>(
    'active_interval_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeDurationSecondsMeta =
      const VerificationMeta('activeDurationSeconds');
  @override
  late final GeneratedColumn<int> activeDurationSeconds = GeneratedColumn<int>(
    'active_duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _microEnabledMeta = const VerificationMeta(
    'microEnabled',
  );
  @override
  late final GeneratedColumn<bool> microEnabled = GeneratedColumn<bool>(
    'micro_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("micro_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _microIntervalSecondsMeta =
      const VerificationMeta('microIntervalSeconds');
  @override
  late final GeneratedColumn<int> microIntervalSeconds = GeneratedColumn<int>(
    'micro_interval_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _microDurationSecondsMeta =
      const VerificationMeta('microDurationSeconds');
  @override
  late final GeneratedColumn<int> microDurationSeconds = GeneratedColumn<int>(
    'micro_duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeHoursStartMinutesMeta =
      const VerificationMeta('activeHoursStartMinutes');
  @override
  late final GeneratedColumn<int> activeHoursStartMinutes =
      GeneratedColumn<int>(
        'active_hours_start_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _activeHoursEndMinutesMeta =
      const VerificationMeta('activeHoursEndMinutes');
  @override
  late final GeneratedColumn<int> activeHoursEndMinutes = GeneratedColumn<int>(
    'active_hours_end_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeHoursEnabledMeta =
      const VerificationMeta('activeHoursEnabled');
  @override
  late final GeneratedColumn<bool> activeHoursEnabled = GeneratedColumn<bool>(
    'active_hours_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active_hours_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _snoozeSecondsMeta = const VerificationMeta(
    'snoozeSeconds',
  );
  @override
  late final GeneratedColumn<int> snoozeSeconds = GeneratedColumn<int>(
    'snooze_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxConsecutiveSnoozesMeta =
      const VerificationMeta('maxConsecutiveSnoozes');
  @override
  late final GeneratedColumn<int> maxConsecutiveSnoozes = GeneratedColumn<int>(
    'max_consecutive_snoozes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _microSkipMarginSecondsMeta =
      const VerificationMeta('microSkipMarginSeconds');
  @override
  late final GeneratedColumn<int> microSkipMarginSeconds = GeneratedColumn<int>(
    'micro_skip_margin_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guidedBlinkMeta = const VerificationMeta(
    'guidedBlink',
  );
  @override
  late final GeneratedColumn<bool> guidedBlink = GeneratedColumn<bool>(
    'guided_blink',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("guided_blink" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _blinkCuesMeta = const VerificationMeta(
    'blinkCues',
  );
  @override
  late final GeneratedColumn<bool> blinkCues = GeneratedColumn<bool>(
    'blink_cues',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("blink_cues" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _changedAtMsMeta = const VerificationMeta(
    'changedAtMs',
  );
  @override
  late final GeneratedColumn<int> changedAtMs = GeneratedColumn<int>(
    'changed_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activeEnabled,
    activeIntervalSeconds,
    activeDurationSeconds,
    microEnabled,
    microIntervalSeconds,
    microDurationSeconds,
    activeHoursStartMinutes,
    activeHoursEndMinutes,
    activeHoursEnabled,
    snoozeSeconds,
    maxConsecutiveSnoozes,
    microSkipMarginSeconds,
    guidedBlink,
    blinkCues,
    changedAtMs,
    pendingSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('active_enabled')) {
      context.handle(
        _activeEnabledMeta,
        activeEnabled.isAcceptableOrUnknown(
          data['active_enabled']!,
          _activeEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activeEnabledMeta);
    }
    if (data.containsKey('active_interval_seconds')) {
      context.handle(
        _activeIntervalSecondsMeta,
        activeIntervalSeconds.isAcceptableOrUnknown(
          data['active_interval_seconds']!,
          _activeIntervalSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activeIntervalSecondsMeta);
    }
    if (data.containsKey('active_duration_seconds')) {
      context.handle(
        _activeDurationSecondsMeta,
        activeDurationSeconds.isAcceptableOrUnknown(
          data['active_duration_seconds']!,
          _activeDurationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activeDurationSecondsMeta);
    }
    if (data.containsKey('micro_enabled')) {
      context.handle(
        _microEnabledMeta,
        microEnabled.isAcceptableOrUnknown(
          data['micro_enabled']!,
          _microEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_microEnabledMeta);
    }
    if (data.containsKey('micro_interval_seconds')) {
      context.handle(
        _microIntervalSecondsMeta,
        microIntervalSeconds.isAcceptableOrUnknown(
          data['micro_interval_seconds']!,
          _microIntervalSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_microIntervalSecondsMeta);
    }
    if (data.containsKey('micro_duration_seconds')) {
      context.handle(
        _microDurationSecondsMeta,
        microDurationSeconds.isAcceptableOrUnknown(
          data['micro_duration_seconds']!,
          _microDurationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_microDurationSecondsMeta);
    }
    if (data.containsKey('active_hours_start_minutes')) {
      context.handle(
        _activeHoursStartMinutesMeta,
        activeHoursStartMinutes.isAcceptableOrUnknown(
          data['active_hours_start_minutes']!,
          _activeHoursStartMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activeHoursStartMinutesMeta);
    }
    if (data.containsKey('active_hours_end_minutes')) {
      context.handle(
        _activeHoursEndMinutesMeta,
        activeHoursEndMinutes.isAcceptableOrUnknown(
          data['active_hours_end_minutes']!,
          _activeHoursEndMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activeHoursEndMinutesMeta);
    }
    if (data.containsKey('active_hours_enabled')) {
      context.handle(
        _activeHoursEnabledMeta,
        activeHoursEnabled.isAcceptableOrUnknown(
          data['active_hours_enabled']!,
          _activeHoursEnabledMeta,
        ),
      );
    }
    if (data.containsKey('snooze_seconds')) {
      context.handle(
        _snoozeSecondsMeta,
        snoozeSeconds.isAcceptableOrUnknown(
          data['snooze_seconds']!,
          _snoozeSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snoozeSecondsMeta);
    }
    if (data.containsKey('max_consecutive_snoozes')) {
      context.handle(
        _maxConsecutiveSnoozesMeta,
        maxConsecutiveSnoozes.isAcceptableOrUnknown(
          data['max_consecutive_snoozes']!,
          _maxConsecutiveSnoozesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_maxConsecutiveSnoozesMeta);
    }
    if (data.containsKey('micro_skip_margin_seconds')) {
      context.handle(
        _microSkipMarginSecondsMeta,
        microSkipMarginSeconds.isAcceptableOrUnknown(
          data['micro_skip_margin_seconds']!,
          _microSkipMarginSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_microSkipMarginSecondsMeta);
    }
    if (data.containsKey('guided_blink')) {
      context.handle(
        _guidedBlinkMeta,
        guidedBlink.isAcceptableOrUnknown(
          data['guided_blink']!,
          _guidedBlinkMeta,
        ),
      );
    }
    if (data.containsKey('blink_cues')) {
      context.handle(
        _blinkCuesMeta,
        blinkCues.isAcceptableOrUnknown(data['blink_cues']!, _blinkCuesMeta),
      );
    }
    if (data.containsKey('changed_at_ms')) {
      context.handle(
        _changedAtMsMeta,
        changedAtMs.isAcceptableOrUnknown(
          data['changed_at_ms']!,
          _changedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activeEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active_enabled'],
      )!,
      activeIntervalSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_interval_seconds'],
      )!,
      activeDurationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_duration_seconds'],
      )!,
      microEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}micro_enabled'],
      )!,
      microIntervalSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}micro_interval_seconds'],
      )!,
      microDurationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}micro_duration_seconds'],
      )!,
      activeHoursStartMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_hours_start_minutes'],
      )!,
      activeHoursEndMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_hours_end_minutes'],
      )!,
      activeHoursEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active_hours_enabled'],
      )!,
      snoozeSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snooze_seconds'],
      )!,
      maxConsecutiveSnoozes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_consecutive_snoozes'],
      )!,
      microSkipMarginSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}micro_skip_margin_seconds'],
      )!,
      guidedBlink: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}guided_blink'],
      )!,
      blinkCues: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}blink_cues'],
      )!,
      changedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}changed_at_ms'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
    );
  }

  @override
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final bool activeEnabled;
  final int activeIntervalSeconds;
  final int activeDurationSeconds;
  final bool microEnabled;
  final int microIntervalSeconds;
  final int microDurationSeconds;
  final int activeHoursStartMinutes;
  final int activeHoursEndMinutes;

  /// Added in schema 2; off (remind at any time) for existing installs.
  final bool activeHoursEnabled;
  final int snoozeSeconds;
  final int maxConsecutiveSnoozes;
  final int microSkipMarginSeconds;

  /// Added in schema 15 (FR-19).
  final bool guidedBlink;
  final bool blinkCues;

  /// Added in schema 8 for sync (ADR 0007): when this row last changed on
  /// this device (milliseconds since epoch, 0 = never), and whether that
  /// change still has to be uploaded.
  final int changedAtMs;
  final bool pendingSync;
  const SettingsRow({
    required this.id,
    required this.activeEnabled,
    required this.activeIntervalSeconds,
    required this.activeDurationSeconds,
    required this.microEnabled,
    required this.microIntervalSeconds,
    required this.microDurationSeconds,
    required this.activeHoursStartMinutes,
    required this.activeHoursEndMinutes,
    required this.activeHoursEnabled,
    required this.snoozeSeconds,
    required this.maxConsecutiveSnoozes,
    required this.microSkipMarginSeconds,
    required this.guidedBlink,
    required this.blinkCues,
    required this.changedAtMs,
    required this.pendingSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['active_enabled'] = Variable<bool>(activeEnabled);
    map['active_interval_seconds'] = Variable<int>(activeIntervalSeconds);
    map['active_duration_seconds'] = Variable<int>(activeDurationSeconds);
    map['micro_enabled'] = Variable<bool>(microEnabled);
    map['micro_interval_seconds'] = Variable<int>(microIntervalSeconds);
    map['micro_duration_seconds'] = Variable<int>(microDurationSeconds);
    map['active_hours_start_minutes'] = Variable<int>(activeHoursStartMinutes);
    map['active_hours_end_minutes'] = Variable<int>(activeHoursEndMinutes);
    map['active_hours_enabled'] = Variable<bool>(activeHoursEnabled);
    map['snooze_seconds'] = Variable<int>(snoozeSeconds);
    map['max_consecutive_snoozes'] = Variable<int>(maxConsecutiveSnoozes);
    map['micro_skip_margin_seconds'] = Variable<int>(microSkipMarginSeconds);
    map['guided_blink'] = Variable<bool>(guidedBlink);
    map['blink_cues'] = Variable<bool>(blinkCues);
    map['changed_at_ms'] = Variable<int>(changedAtMs);
    map['pending_sync'] = Variable<bool>(pendingSync);
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(
      id: Value(id),
      activeEnabled: Value(activeEnabled),
      activeIntervalSeconds: Value(activeIntervalSeconds),
      activeDurationSeconds: Value(activeDurationSeconds),
      microEnabled: Value(microEnabled),
      microIntervalSeconds: Value(microIntervalSeconds),
      microDurationSeconds: Value(microDurationSeconds),
      activeHoursStartMinutes: Value(activeHoursStartMinutes),
      activeHoursEndMinutes: Value(activeHoursEndMinutes),
      activeHoursEnabled: Value(activeHoursEnabled),
      snoozeSeconds: Value(snoozeSeconds),
      maxConsecutiveSnoozes: Value(maxConsecutiveSnoozes),
      microSkipMarginSeconds: Value(microSkipMarginSeconds),
      guidedBlink: Value(guidedBlink),
      blinkCues: Value(blinkCues),
      changedAtMs: Value(changedAtMs),
      pendingSync: Value(pendingSync),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      activeEnabled: serializer.fromJson<bool>(json['activeEnabled']),
      activeIntervalSeconds: serializer.fromJson<int>(
        json['activeIntervalSeconds'],
      ),
      activeDurationSeconds: serializer.fromJson<int>(
        json['activeDurationSeconds'],
      ),
      microEnabled: serializer.fromJson<bool>(json['microEnabled']),
      microIntervalSeconds: serializer.fromJson<int>(
        json['microIntervalSeconds'],
      ),
      microDurationSeconds: serializer.fromJson<int>(
        json['microDurationSeconds'],
      ),
      activeHoursStartMinutes: serializer.fromJson<int>(
        json['activeHoursStartMinutes'],
      ),
      activeHoursEndMinutes: serializer.fromJson<int>(
        json['activeHoursEndMinutes'],
      ),
      activeHoursEnabled: serializer.fromJson<bool>(json['activeHoursEnabled']),
      snoozeSeconds: serializer.fromJson<int>(json['snoozeSeconds']),
      maxConsecutiveSnoozes: serializer.fromJson<int>(
        json['maxConsecutiveSnoozes'],
      ),
      microSkipMarginSeconds: serializer.fromJson<int>(
        json['microSkipMarginSeconds'],
      ),
      guidedBlink: serializer.fromJson<bool>(json['guidedBlink']),
      blinkCues: serializer.fromJson<bool>(json['blinkCues']),
      changedAtMs: serializer.fromJson<int>(json['changedAtMs']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activeEnabled': serializer.toJson<bool>(activeEnabled),
      'activeIntervalSeconds': serializer.toJson<int>(activeIntervalSeconds),
      'activeDurationSeconds': serializer.toJson<int>(activeDurationSeconds),
      'microEnabled': serializer.toJson<bool>(microEnabled),
      'microIntervalSeconds': serializer.toJson<int>(microIntervalSeconds),
      'microDurationSeconds': serializer.toJson<int>(microDurationSeconds),
      'activeHoursStartMinutes': serializer.toJson<int>(
        activeHoursStartMinutes,
      ),
      'activeHoursEndMinutes': serializer.toJson<int>(activeHoursEndMinutes),
      'activeHoursEnabled': serializer.toJson<bool>(activeHoursEnabled),
      'snoozeSeconds': serializer.toJson<int>(snoozeSeconds),
      'maxConsecutiveSnoozes': serializer.toJson<int>(maxConsecutiveSnoozes),
      'microSkipMarginSeconds': serializer.toJson<int>(microSkipMarginSeconds),
      'guidedBlink': serializer.toJson<bool>(guidedBlink),
      'blinkCues': serializer.toJson<bool>(blinkCues),
      'changedAtMs': serializer.toJson<int>(changedAtMs),
      'pendingSync': serializer.toJson<bool>(pendingSync),
    };
  }

  SettingsRow copyWith({
    int? id,
    bool? activeEnabled,
    int? activeIntervalSeconds,
    int? activeDurationSeconds,
    bool? microEnabled,
    int? microIntervalSeconds,
    int? microDurationSeconds,
    int? activeHoursStartMinutes,
    int? activeHoursEndMinutes,
    bool? activeHoursEnabled,
    int? snoozeSeconds,
    int? maxConsecutiveSnoozes,
    int? microSkipMarginSeconds,
    bool? guidedBlink,
    bool? blinkCues,
    int? changedAtMs,
    bool? pendingSync,
  }) => SettingsRow(
    id: id ?? this.id,
    activeEnabled: activeEnabled ?? this.activeEnabled,
    activeIntervalSeconds: activeIntervalSeconds ?? this.activeIntervalSeconds,
    activeDurationSeconds: activeDurationSeconds ?? this.activeDurationSeconds,
    microEnabled: microEnabled ?? this.microEnabled,
    microIntervalSeconds: microIntervalSeconds ?? this.microIntervalSeconds,
    microDurationSeconds: microDurationSeconds ?? this.microDurationSeconds,
    activeHoursStartMinutes:
        activeHoursStartMinutes ?? this.activeHoursStartMinutes,
    activeHoursEndMinutes: activeHoursEndMinutes ?? this.activeHoursEndMinutes,
    activeHoursEnabled: activeHoursEnabled ?? this.activeHoursEnabled,
    snoozeSeconds: snoozeSeconds ?? this.snoozeSeconds,
    maxConsecutiveSnoozes: maxConsecutiveSnoozes ?? this.maxConsecutiveSnoozes,
    microSkipMarginSeconds:
        microSkipMarginSeconds ?? this.microSkipMarginSeconds,
    guidedBlink: guidedBlink ?? this.guidedBlink,
    blinkCues: blinkCues ?? this.blinkCues,
    changedAtMs: changedAtMs ?? this.changedAtMs,
    pendingSync: pendingSync ?? this.pendingSync,
  );
  SettingsRow copyWithCompanion(SettingsTableCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      activeEnabled: data.activeEnabled.present
          ? data.activeEnabled.value
          : this.activeEnabled,
      activeIntervalSeconds: data.activeIntervalSeconds.present
          ? data.activeIntervalSeconds.value
          : this.activeIntervalSeconds,
      activeDurationSeconds: data.activeDurationSeconds.present
          ? data.activeDurationSeconds.value
          : this.activeDurationSeconds,
      microEnabled: data.microEnabled.present
          ? data.microEnabled.value
          : this.microEnabled,
      microIntervalSeconds: data.microIntervalSeconds.present
          ? data.microIntervalSeconds.value
          : this.microIntervalSeconds,
      microDurationSeconds: data.microDurationSeconds.present
          ? data.microDurationSeconds.value
          : this.microDurationSeconds,
      activeHoursStartMinutes: data.activeHoursStartMinutes.present
          ? data.activeHoursStartMinutes.value
          : this.activeHoursStartMinutes,
      activeHoursEndMinutes: data.activeHoursEndMinutes.present
          ? data.activeHoursEndMinutes.value
          : this.activeHoursEndMinutes,
      activeHoursEnabled: data.activeHoursEnabled.present
          ? data.activeHoursEnabled.value
          : this.activeHoursEnabled,
      snoozeSeconds: data.snoozeSeconds.present
          ? data.snoozeSeconds.value
          : this.snoozeSeconds,
      maxConsecutiveSnoozes: data.maxConsecutiveSnoozes.present
          ? data.maxConsecutiveSnoozes.value
          : this.maxConsecutiveSnoozes,
      microSkipMarginSeconds: data.microSkipMarginSeconds.present
          ? data.microSkipMarginSeconds.value
          : this.microSkipMarginSeconds,
      guidedBlink: data.guidedBlink.present
          ? data.guidedBlink.value
          : this.guidedBlink,
      blinkCues: data.blinkCues.present ? data.blinkCues.value : this.blinkCues,
      changedAtMs: data.changedAtMs.present
          ? data.changedAtMs.value
          : this.changedAtMs,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('activeEnabled: $activeEnabled, ')
          ..write('activeIntervalSeconds: $activeIntervalSeconds, ')
          ..write('activeDurationSeconds: $activeDurationSeconds, ')
          ..write('microEnabled: $microEnabled, ')
          ..write('microIntervalSeconds: $microIntervalSeconds, ')
          ..write('microDurationSeconds: $microDurationSeconds, ')
          ..write('activeHoursStartMinutes: $activeHoursStartMinutes, ')
          ..write('activeHoursEndMinutes: $activeHoursEndMinutes, ')
          ..write('activeHoursEnabled: $activeHoursEnabled, ')
          ..write('snoozeSeconds: $snoozeSeconds, ')
          ..write('maxConsecutiveSnoozes: $maxConsecutiveSnoozes, ')
          ..write('microSkipMarginSeconds: $microSkipMarginSeconds, ')
          ..write('guidedBlink: $guidedBlink, ')
          ..write('blinkCues: $blinkCues, ')
          ..write('changedAtMs: $changedAtMs, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activeEnabled,
    activeIntervalSeconds,
    activeDurationSeconds,
    microEnabled,
    microIntervalSeconds,
    microDurationSeconds,
    activeHoursStartMinutes,
    activeHoursEndMinutes,
    activeHoursEnabled,
    snoozeSeconds,
    maxConsecutiveSnoozes,
    microSkipMarginSeconds,
    guidedBlink,
    blinkCues,
    changedAtMs,
    pendingSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.id == this.id &&
          other.activeEnabled == this.activeEnabled &&
          other.activeIntervalSeconds == this.activeIntervalSeconds &&
          other.activeDurationSeconds == this.activeDurationSeconds &&
          other.microEnabled == this.microEnabled &&
          other.microIntervalSeconds == this.microIntervalSeconds &&
          other.microDurationSeconds == this.microDurationSeconds &&
          other.activeHoursStartMinutes == this.activeHoursStartMinutes &&
          other.activeHoursEndMinutes == this.activeHoursEndMinutes &&
          other.activeHoursEnabled == this.activeHoursEnabled &&
          other.snoozeSeconds == this.snoozeSeconds &&
          other.maxConsecutiveSnoozes == this.maxConsecutiveSnoozes &&
          other.microSkipMarginSeconds == this.microSkipMarginSeconds &&
          other.guidedBlink == this.guidedBlink &&
          other.blinkCues == this.blinkCues &&
          other.changedAtMs == this.changedAtMs &&
          other.pendingSync == this.pendingSync);
}

class SettingsTableCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<bool> activeEnabled;
  final Value<int> activeIntervalSeconds;
  final Value<int> activeDurationSeconds;
  final Value<bool> microEnabled;
  final Value<int> microIntervalSeconds;
  final Value<int> microDurationSeconds;
  final Value<int> activeHoursStartMinutes;
  final Value<int> activeHoursEndMinutes;
  final Value<bool> activeHoursEnabled;
  final Value<int> snoozeSeconds;
  final Value<int> maxConsecutiveSnoozes;
  final Value<int> microSkipMarginSeconds;
  final Value<bool> guidedBlink;
  final Value<bool> blinkCues;
  final Value<int> changedAtMs;
  final Value<bool> pendingSync;
  const SettingsTableCompanion({
    this.id = const Value.absent(),
    this.activeEnabled = const Value.absent(),
    this.activeIntervalSeconds = const Value.absent(),
    this.activeDurationSeconds = const Value.absent(),
    this.microEnabled = const Value.absent(),
    this.microIntervalSeconds = const Value.absent(),
    this.microDurationSeconds = const Value.absent(),
    this.activeHoursStartMinutes = const Value.absent(),
    this.activeHoursEndMinutes = const Value.absent(),
    this.activeHoursEnabled = const Value.absent(),
    this.snoozeSeconds = const Value.absent(),
    this.maxConsecutiveSnoozes = const Value.absent(),
    this.microSkipMarginSeconds = const Value.absent(),
    this.guidedBlink = const Value.absent(),
    this.blinkCues = const Value.absent(),
    this.changedAtMs = const Value.absent(),
    this.pendingSync = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    this.id = const Value.absent(),
    required bool activeEnabled,
    required int activeIntervalSeconds,
    required int activeDurationSeconds,
    required bool microEnabled,
    required int microIntervalSeconds,
    required int microDurationSeconds,
    required int activeHoursStartMinutes,
    required int activeHoursEndMinutes,
    this.activeHoursEnabled = const Value.absent(),
    required int snoozeSeconds,
    required int maxConsecutiveSnoozes,
    required int microSkipMarginSeconds,
    this.guidedBlink = const Value.absent(),
    this.blinkCues = const Value.absent(),
    this.changedAtMs = const Value.absent(),
    this.pendingSync = const Value.absent(),
  }) : activeEnabled = Value(activeEnabled),
       activeIntervalSeconds = Value(activeIntervalSeconds),
       activeDurationSeconds = Value(activeDurationSeconds),
       microEnabled = Value(microEnabled),
       microIntervalSeconds = Value(microIntervalSeconds),
       microDurationSeconds = Value(microDurationSeconds),
       activeHoursStartMinutes = Value(activeHoursStartMinutes),
       activeHoursEndMinutes = Value(activeHoursEndMinutes),
       snoozeSeconds = Value(snoozeSeconds),
       maxConsecutiveSnoozes = Value(maxConsecutiveSnoozes),
       microSkipMarginSeconds = Value(microSkipMarginSeconds);
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<bool>? activeEnabled,
    Expression<int>? activeIntervalSeconds,
    Expression<int>? activeDurationSeconds,
    Expression<bool>? microEnabled,
    Expression<int>? microIntervalSeconds,
    Expression<int>? microDurationSeconds,
    Expression<int>? activeHoursStartMinutes,
    Expression<int>? activeHoursEndMinutes,
    Expression<bool>? activeHoursEnabled,
    Expression<int>? snoozeSeconds,
    Expression<int>? maxConsecutiveSnoozes,
    Expression<int>? microSkipMarginSeconds,
    Expression<bool>? guidedBlink,
    Expression<bool>? blinkCues,
    Expression<int>? changedAtMs,
    Expression<bool>? pendingSync,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activeEnabled != null) 'active_enabled': activeEnabled,
      if (activeIntervalSeconds != null)
        'active_interval_seconds': activeIntervalSeconds,
      if (activeDurationSeconds != null)
        'active_duration_seconds': activeDurationSeconds,
      if (microEnabled != null) 'micro_enabled': microEnabled,
      if (microIntervalSeconds != null)
        'micro_interval_seconds': microIntervalSeconds,
      if (microDurationSeconds != null)
        'micro_duration_seconds': microDurationSeconds,
      if (activeHoursStartMinutes != null)
        'active_hours_start_minutes': activeHoursStartMinutes,
      if (activeHoursEndMinutes != null)
        'active_hours_end_minutes': activeHoursEndMinutes,
      if (activeHoursEnabled != null)
        'active_hours_enabled': activeHoursEnabled,
      if (snoozeSeconds != null) 'snooze_seconds': snoozeSeconds,
      if (maxConsecutiveSnoozes != null)
        'max_consecutive_snoozes': maxConsecutiveSnoozes,
      if (microSkipMarginSeconds != null)
        'micro_skip_margin_seconds': microSkipMarginSeconds,
      if (guidedBlink != null) 'guided_blink': guidedBlink,
      if (blinkCues != null) 'blink_cues': blinkCues,
      if (changedAtMs != null) 'changed_at_ms': changedAtMs,
      if (pendingSync != null) 'pending_sync': pendingSync,
    });
  }

  SettingsTableCompanion copyWith({
    Value<int>? id,
    Value<bool>? activeEnabled,
    Value<int>? activeIntervalSeconds,
    Value<int>? activeDurationSeconds,
    Value<bool>? microEnabled,
    Value<int>? microIntervalSeconds,
    Value<int>? microDurationSeconds,
    Value<int>? activeHoursStartMinutes,
    Value<int>? activeHoursEndMinutes,
    Value<bool>? activeHoursEnabled,
    Value<int>? snoozeSeconds,
    Value<int>? maxConsecutiveSnoozes,
    Value<int>? microSkipMarginSeconds,
    Value<bool>? guidedBlink,
    Value<bool>? blinkCues,
    Value<int>? changedAtMs,
    Value<bool>? pendingSync,
  }) {
    return SettingsTableCompanion(
      id: id ?? this.id,
      activeEnabled: activeEnabled ?? this.activeEnabled,
      activeIntervalSeconds:
          activeIntervalSeconds ?? this.activeIntervalSeconds,
      activeDurationSeconds:
          activeDurationSeconds ?? this.activeDurationSeconds,
      microEnabled: microEnabled ?? this.microEnabled,
      microIntervalSeconds: microIntervalSeconds ?? this.microIntervalSeconds,
      microDurationSeconds: microDurationSeconds ?? this.microDurationSeconds,
      activeHoursStartMinutes:
          activeHoursStartMinutes ?? this.activeHoursStartMinutes,
      activeHoursEndMinutes:
          activeHoursEndMinutes ?? this.activeHoursEndMinutes,
      activeHoursEnabled: activeHoursEnabled ?? this.activeHoursEnabled,
      snoozeSeconds: snoozeSeconds ?? this.snoozeSeconds,
      maxConsecutiveSnoozes:
          maxConsecutiveSnoozes ?? this.maxConsecutiveSnoozes,
      microSkipMarginSeconds:
          microSkipMarginSeconds ?? this.microSkipMarginSeconds,
      guidedBlink: guidedBlink ?? this.guidedBlink,
      blinkCues: blinkCues ?? this.blinkCues,
      changedAtMs: changedAtMs ?? this.changedAtMs,
      pendingSync: pendingSync ?? this.pendingSync,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activeEnabled.present) {
      map['active_enabled'] = Variable<bool>(activeEnabled.value);
    }
    if (activeIntervalSeconds.present) {
      map['active_interval_seconds'] = Variable<int>(
        activeIntervalSeconds.value,
      );
    }
    if (activeDurationSeconds.present) {
      map['active_duration_seconds'] = Variable<int>(
        activeDurationSeconds.value,
      );
    }
    if (microEnabled.present) {
      map['micro_enabled'] = Variable<bool>(microEnabled.value);
    }
    if (microIntervalSeconds.present) {
      map['micro_interval_seconds'] = Variable<int>(microIntervalSeconds.value);
    }
    if (microDurationSeconds.present) {
      map['micro_duration_seconds'] = Variable<int>(microDurationSeconds.value);
    }
    if (activeHoursStartMinutes.present) {
      map['active_hours_start_minutes'] = Variable<int>(
        activeHoursStartMinutes.value,
      );
    }
    if (activeHoursEndMinutes.present) {
      map['active_hours_end_minutes'] = Variable<int>(
        activeHoursEndMinutes.value,
      );
    }
    if (activeHoursEnabled.present) {
      map['active_hours_enabled'] = Variable<bool>(activeHoursEnabled.value);
    }
    if (snoozeSeconds.present) {
      map['snooze_seconds'] = Variable<int>(snoozeSeconds.value);
    }
    if (maxConsecutiveSnoozes.present) {
      map['max_consecutive_snoozes'] = Variable<int>(
        maxConsecutiveSnoozes.value,
      );
    }
    if (microSkipMarginSeconds.present) {
      map['micro_skip_margin_seconds'] = Variable<int>(
        microSkipMarginSeconds.value,
      );
    }
    if (guidedBlink.present) {
      map['guided_blink'] = Variable<bool>(guidedBlink.value);
    }
    if (blinkCues.present) {
      map['blink_cues'] = Variable<bool>(blinkCues.value);
    }
    if (changedAtMs.present) {
      map['changed_at_ms'] = Variable<int>(changedAtMs.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('activeEnabled: $activeEnabled, ')
          ..write('activeIntervalSeconds: $activeIntervalSeconds, ')
          ..write('activeDurationSeconds: $activeDurationSeconds, ')
          ..write('microEnabled: $microEnabled, ')
          ..write('microIntervalSeconds: $microIntervalSeconds, ')
          ..write('microDurationSeconds: $microDurationSeconds, ')
          ..write('activeHoursStartMinutes: $activeHoursStartMinutes, ')
          ..write('activeHoursEndMinutes: $activeHoursEndMinutes, ')
          ..write('activeHoursEnabled: $activeHoursEnabled, ')
          ..write('snoozeSeconds: $snoozeSeconds, ')
          ..write('maxConsecutiveSnoozes: $maxConsecutiveSnoozes, ')
          ..write('microSkipMarginSeconds: $microSkipMarginSeconds, ')
          ..write('guidedBlink: $guidedBlink, ')
          ..write('blinkCues: $blinkCues, ')
          ..write('changedAtMs: $changedAtMs, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }
}

class $SchedulerStateTableTable extends SchedulerStateTable
    with TableInfo<$SchedulerStateTableTable, SchedulerStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchedulerStateTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => _isSingleRow,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastActiveBreakAtMeta = const VerificationMeta(
    'lastActiveBreakAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastActiveBreakAt =
      GeneratedColumn<DateTime>(
        'last_active_break_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastMicroBreakAtMeta = const VerificationMeta(
    'lastMicroBreakAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastMicroBreakAt =
      GeneratedColumn<DateTime>(
        'last_micro_break_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<BreakKind?, String> snoozeKind =
      GeneratedColumn<String>(
        'snooze_kind',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<BreakKind?>(
        $SchedulerStateTableTable.$convertersnoozeKindn,
      );
  static const VerificationMeta _snoozeUntilMeta = const VerificationMeta(
    'snoozeUntil',
  );
  @override
  late final GeneratedColumn<DateTime> snoozeUntil = GeneratedColumn<DateTime>(
    'snooze_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consecutiveSnoozesMeta =
      const VerificationMeta('consecutiveSnoozes');
  @override
  late final GeneratedColumn<int> consecutiveSnoozes = GeneratedColumn<int>(
    'consecutive_snoozes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedUntilMeta = const VerificationMeta(
    'pausedUntil',
  );
  @override
  late final GeneratedColumn<DateTime> pausedUntil = GeneratedColumn<DateTime>(
    'paused_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedIndefinitelyMeta =
      const VerificationMeta('pausedIndefinitely');
  @override
  late final GeneratedColumn<bool> pausedIndefinitely = GeneratedColumn<bool>(
    'paused_indefinitely',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("paused_indefinitely" IN (0, 1))',
    ),
  );
  static const VerificationMeta _runningMeta = const VerificationMeta(
    'running',
  );
  @override
  late final GeneratedColumn<bool> running = GeneratedColumn<bool>(
    'running',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("running" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BreakKind?, String> ongoingKind =
      GeneratedColumn<String>(
        'ongoing_kind',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<BreakKind?>(
        $SchedulerStateTableTable.$converterongoingKindn,
      );
  static const VerificationMeta _ongoingStartedAtMeta = const VerificationMeta(
    'ongoingStartedAt',
  );
  @override
  late final GeneratedColumn<DateTime> ongoingStartedAt =
      GeneratedColumn<DateTime>(
        'ongoing_started_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ongoingDurationSecondsMeta =
      const VerificationMeta('ongoingDurationSeconds');
  @override
  late final GeneratedColumn<int> ongoingDurationSeconds = GeneratedColumn<int>(
    'ongoing_duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stoppedByInactivityMeta =
      const VerificationMeta('stoppedByInactivity');
  @override
  late final GeneratedColumn<bool> stoppedByInactivity = GeneratedColumn<bool>(
    'stopped_by_inactivity',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stopped_by_inactivity" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _changedAtMsMeta = const VerificationMeta(
    'changedAtMs',
  );
  @override
  late final GeneratedColumn<int> changedAtMs = GeneratedColumn<int>(
    'changed_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lastActiveBreakAt,
    lastMicroBreakAt,
    snoozeKind,
    snoozeUntil,
    consecutiveSnoozes,
    pausedAt,
    pausedUntil,
    pausedIndefinitely,
    running,
    ongoingKind,
    ongoingStartedAt,
    ongoingDurationSeconds,
    stoppedByInactivity,
    changedAtMs,
    pendingSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scheduler_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SchedulerStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_active_break_at')) {
      context.handle(
        _lastActiveBreakAtMeta,
        lastActiveBreakAt.isAcceptableOrUnknown(
          data['last_active_break_at']!,
          _lastActiveBreakAtMeta,
        ),
      );
    }
    if (data.containsKey('last_micro_break_at')) {
      context.handle(
        _lastMicroBreakAtMeta,
        lastMicroBreakAt.isAcceptableOrUnknown(
          data['last_micro_break_at']!,
          _lastMicroBreakAtMeta,
        ),
      );
    }
    if (data.containsKey('snooze_until')) {
      context.handle(
        _snoozeUntilMeta,
        snoozeUntil.isAcceptableOrUnknown(
          data['snooze_until']!,
          _snoozeUntilMeta,
        ),
      );
    }
    if (data.containsKey('consecutive_snoozes')) {
      context.handle(
        _consecutiveSnoozesMeta,
        consecutiveSnoozes.isAcceptableOrUnknown(
          data['consecutive_snoozes']!,
          _consecutiveSnoozesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consecutiveSnoozesMeta);
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    if (data.containsKey('paused_until')) {
      context.handle(
        _pausedUntilMeta,
        pausedUntil.isAcceptableOrUnknown(
          data['paused_until']!,
          _pausedUntilMeta,
        ),
      );
    }
    if (data.containsKey('paused_indefinitely')) {
      context.handle(
        _pausedIndefinitelyMeta,
        pausedIndefinitely.isAcceptableOrUnknown(
          data['paused_indefinitely']!,
          _pausedIndefinitelyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pausedIndefinitelyMeta);
    }
    if (data.containsKey('running')) {
      context.handle(
        _runningMeta,
        running.isAcceptableOrUnknown(data['running']!, _runningMeta),
      );
    }
    if (data.containsKey('ongoing_started_at')) {
      context.handle(
        _ongoingStartedAtMeta,
        ongoingStartedAt.isAcceptableOrUnknown(
          data['ongoing_started_at']!,
          _ongoingStartedAtMeta,
        ),
      );
    }
    if (data.containsKey('ongoing_duration_seconds')) {
      context.handle(
        _ongoingDurationSecondsMeta,
        ongoingDurationSeconds.isAcceptableOrUnknown(
          data['ongoing_duration_seconds']!,
          _ongoingDurationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('stopped_by_inactivity')) {
      context.handle(
        _stoppedByInactivityMeta,
        stoppedByInactivity.isAcceptableOrUnknown(
          data['stopped_by_inactivity']!,
          _stoppedByInactivityMeta,
        ),
      );
    }
    if (data.containsKey('changed_at_ms')) {
      context.handle(
        _changedAtMsMeta,
        changedAtMs.isAcceptableOrUnknown(
          data['changed_at_ms']!,
          _changedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SchedulerStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SchedulerStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastActiveBreakAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_active_break_at'],
      ),
      lastMicroBreakAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_micro_break_at'],
      ),
      snoozeKind: $SchedulerStateTableTable.$convertersnoozeKindn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}snooze_kind'],
        ),
      ),
      snoozeUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}snooze_until'],
      ),
      consecutiveSnoozes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consecutive_snoozes'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
      pausedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_until'],
      ),
      pausedIndefinitely: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}paused_indefinitely'],
      )!,
      running: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}running'],
      )!,
      ongoingKind: $SchedulerStateTableTable.$converterongoingKindn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ongoing_kind'],
        ),
      ),
      ongoingStartedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ongoing_started_at'],
      ),
      ongoingDurationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ongoing_duration_seconds'],
      ),
      stoppedByInactivity: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stopped_by_inactivity'],
      )!,
      changedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}changed_at_ms'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
    );
  }

  @override
  $SchedulerStateTableTable createAlias(String alias) {
    return $SchedulerStateTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BreakKind, String, String> $convertersnoozeKind =
      const EnumNameConverter<BreakKind>(BreakKind.values);
  static JsonTypeConverter2<BreakKind?, String?, String?>
  $convertersnoozeKindn = JsonTypeConverter2.asNullable($convertersnoozeKind);
  static JsonTypeConverter2<BreakKind, String, String> $converterongoingKind =
      const EnumNameConverter<BreakKind>(BreakKind.values);
  static JsonTypeConverter2<BreakKind?, String?, String?>
  $converterongoingKindn = JsonTypeConverter2.asNullable($converterongoingKind);
}

class SchedulerStateRow extends DataClass
    implements Insertable<SchedulerStateRow> {
  final int id;
  final DateTime? lastActiveBreakAt;
  final DateTime? lastMicroBreakAt;
  final BreakKind? snoozeKind;
  final DateTime? snoozeUntil;
  final int consecutiveSnoozes;

  /// Added in schema 4.
  final DateTime? pausedAt;
  final DateTime? pausedUntil;
  final bool pausedIndefinitely;

  /// Added in schema 7. Existing timers start stopped: the user presses
  /// "Start" once.
  final bool running;

  /// Added in schema 9: the break in progress, shared between devices.
  final BreakKind? ongoingKind;
  final DateTime? ongoingStartedAt;
  final int? ongoingDurationSeconds;

  /// Added in schema 14: the timer stopped by itself (ADR 0011).
  final bool stoppedByInactivity;

  /// Added in schema 8 for sync (ADR 0007): when this row last changed on
  /// this device (milliseconds since epoch, 0 = never), and whether that
  /// change still has to be uploaded.
  final int changedAtMs;
  final bool pendingSync;
  const SchedulerStateRow({
    required this.id,
    this.lastActiveBreakAt,
    this.lastMicroBreakAt,
    this.snoozeKind,
    this.snoozeUntil,
    required this.consecutiveSnoozes,
    this.pausedAt,
    this.pausedUntil,
    required this.pausedIndefinitely,
    required this.running,
    this.ongoingKind,
    this.ongoingStartedAt,
    this.ongoingDurationSeconds,
    required this.stoppedByInactivity,
    required this.changedAtMs,
    required this.pendingSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || lastActiveBreakAt != null) {
      map['last_active_break_at'] = Variable<DateTime>(lastActiveBreakAt);
    }
    if (!nullToAbsent || lastMicroBreakAt != null) {
      map['last_micro_break_at'] = Variable<DateTime>(lastMicroBreakAt);
    }
    if (!nullToAbsent || snoozeKind != null) {
      map['snooze_kind'] = Variable<String>(
        $SchedulerStateTableTable.$convertersnoozeKindn.toSql(snoozeKind),
      );
    }
    if (!nullToAbsent || snoozeUntil != null) {
      map['snooze_until'] = Variable<DateTime>(snoozeUntil);
    }
    map['consecutive_snoozes'] = Variable<int>(consecutiveSnoozes);
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<DateTime>(pausedAt);
    }
    if (!nullToAbsent || pausedUntil != null) {
      map['paused_until'] = Variable<DateTime>(pausedUntil);
    }
    map['paused_indefinitely'] = Variable<bool>(pausedIndefinitely);
    map['running'] = Variable<bool>(running);
    if (!nullToAbsent || ongoingKind != null) {
      map['ongoing_kind'] = Variable<String>(
        $SchedulerStateTableTable.$converterongoingKindn.toSql(ongoingKind),
      );
    }
    if (!nullToAbsent || ongoingStartedAt != null) {
      map['ongoing_started_at'] = Variable<DateTime>(ongoingStartedAt);
    }
    if (!nullToAbsent || ongoingDurationSeconds != null) {
      map['ongoing_duration_seconds'] = Variable<int>(ongoingDurationSeconds);
    }
    map['stopped_by_inactivity'] = Variable<bool>(stoppedByInactivity);
    map['changed_at_ms'] = Variable<int>(changedAtMs);
    map['pending_sync'] = Variable<bool>(pendingSync);
    return map;
  }

  SchedulerStateTableCompanion toCompanion(bool nullToAbsent) {
    return SchedulerStateTableCompanion(
      id: Value(id),
      lastActiveBreakAt: lastActiveBreakAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastActiveBreakAt),
      lastMicroBreakAt: lastMicroBreakAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMicroBreakAt),
      snoozeKind: snoozeKind == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozeKind),
      snoozeUntil: snoozeUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozeUntil),
      consecutiveSnoozes: Value(consecutiveSnoozes),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
      pausedUntil: pausedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedUntil),
      pausedIndefinitely: Value(pausedIndefinitely),
      running: Value(running),
      ongoingKind: ongoingKind == null && nullToAbsent
          ? const Value.absent()
          : Value(ongoingKind),
      ongoingStartedAt: ongoingStartedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(ongoingStartedAt),
      ongoingDurationSeconds: ongoingDurationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(ongoingDurationSeconds),
      stoppedByInactivity: Value(stoppedByInactivity),
      changedAtMs: Value(changedAtMs),
      pendingSync: Value(pendingSync),
    );
  }

  factory SchedulerStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SchedulerStateRow(
      id: serializer.fromJson<int>(json['id']),
      lastActiveBreakAt: serializer.fromJson<DateTime?>(
        json['lastActiveBreakAt'],
      ),
      lastMicroBreakAt: serializer.fromJson<DateTime?>(
        json['lastMicroBreakAt'],
      ),
      snoozeKind: $SchedulerStateTableTable.$convertersnoozeKindn.fromJson(
        serializer.fromJson<String?>(json['snoozeKind']),
      ),
      snoozeUntil: serializer.fromJson<DateTime?>(json['snoozeUntil']),
      consecutiveSnoozes: serializer.fromJson<int>(json['consecutiveSnoozes']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
      pausedUntil: serializer.fromJson<DateTime?>(json['pausedUntil']),
      pausedIndefinitely: serializer.fromJson<bool>(json['pausedIndefinitely']),
      running: serializer.fromJson<bool>(json['running']),
      ongoingKind: $SchedulerStateTableTable.$converterongoingKindn.fromJson(
        serializer.fromJson<String?>(json['ongoingKind']),
      ),
      ongoingStartedAt: serializer.fromJson<DateTime?>(
        json['ongoingStartedAt'],
      ),
      ongoingDurationSeconds: serializer.fromJson<int?>(
        json['ongoingDurationSeconds'],
      ),
      stoppedByInactivity: serializer.fromJson<bool>(
        json['stoppedByInactivity'],
      ),
      changedAtMs: serializer.fromJson<int>(json['changedAtMs']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastActiveBreakAt': serializer.toJson<DateTime?>(lastActiveBreakAt),
      'lastMicroBreakAt': serializer.toJson<DateTime?>(lastMicroBreakAt),
      'snoozeKind': serializer.toJson<String?>(
        $SchedulerStateTableTable.$convertersnoozeKindn.toJson(snoozeKind),
      ),
      'snoozeUntil': serializer.toJson<DateTime?>(snoozeUntil),
      'consecutiveSnoozes': serializer.toJson<int>(consecutiveSnoozes),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
      'pausedUntil': serializer.toJson<DateTime?>(pausedUntil),
      'pausedIndefinitely': serializer.toJson<bool>(pausedIndefinitely),
      'running': serializer.toJson<bool>(running),
      'ongoingKind': serializer.toJson<String?>(
        $SchedulerStateTableTable.$converterongoingKindn.toJson(ongoingKind),
      ),
      'ongoingStartedAt': serializer.toJson<DateTime?>(ongoingStartedAt),
      'ongoingDurationSeconds': serializer.toJson<int?>(ongoingDurationSeconds),
      'stoppedByInactivity': serializer.toJson<bool>(stoppedByInactivity),
      'changedAtMs': serializer.toJson<int>(changedAtMs),
      'pendingSync': serializer.toJson<bool>(pendingSync),
    };
  }

  SchedulerStateRow copyWith({
    int? id,
    Value<DateTime?> lastActiveBreakAt = const Value.absent(),
    Value<DateTime?> lastMicroBreakAt = const Value.absent(),
    Value<BreakKind?> snoozeKind = const Value.absent(),
    Value<DateTime?> snoozeUntil = const Value.absent(),
    int? consecutiveSnoozes,
    Value<DateTime?> pausedAt = const Value.absent(),
    Value<DateTime?> pausedUntil = const Value.absent(),
    bool? pausedIndefinitely,
    bool? running,
    Value<BreakKind?> ongoingKind = const Value.absent(),
    Value<DateTime?> ongoingStartedAt = const Value.absent(),
    Value<int?> ongoingDurationSeconds = const Value.absent(),
    bool? stoppedByInactivity,
    int? changedAtMs,
    bool? pendingSync,
  }) => SchedulerStateRow(
    id: id ?? this.id,
    lastActiveBreakAt: lastActiveBreakAt.present
        ? lastActiveBreakAt.value
        : this.lastActiveBreakAt,
    lastMicroBreakAt: lastMicroBreakAt.present
        ? lastMicroBreakAt.value
        : this.lastMicroBreakAt,
    snoozeKind: snoozeKind.present ? snoozeKind.value : this.snoozeKind,
    snoozeUntil: snoozeUntil.present ? snoozeUntil.value : this.snoozeUntil,
    consecutiveSnoozes: consecutiveSnoozes ?? this.consecutiveSnoozes,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
    pausedUntil: pausedUntil.present ? pausedUntil.value : this.pausedUntil,
    pausedIndefinitely: pausedIndefinitely ?? this.pausedIndefinitely,
    running: running ?? this.running,
    ongoingKind: ongoingKind.present ? ongoingKind.value : this.ongoingKind,
    ongoingStartedAt: ongoingStartedAt.present
        ? ongoingStartedAt.value
        : this.ongoingStartedAt,
    ongoingDurationSeconds: ongoingDurationSeconds.present
        ? ongoingDurationSeconds.value
        : this.ongoingDurationSeconds,
    stoppedByInactivity: stoppedByInactivity ?? this.stoppedByInactivity,
    changedAtMs: changedAtMs ?? this.changedAtMs,
    pendingSync: pendingSync ?? this.pendingSync,
  );
  SchedulerStateRow copyWithCompanion(SchedulerStateTableCompanion data) {
    return SchedulerStateRow(
      id: data.id.present ? data.id.value : this.id,
      lastActiveBreakAt: data.lastActiveBreakAt.present
          ? data.lastActiveBreakAt.value
          : this.lastActiveBreakAt,
      lastMicroBreakAt: data.lastMicroBreakAt.present
          ? data.lastMicroBreakAt.value
          : this.lastMicroBreakAt,
      snoozeKind: data.snoozeKind.present
          ? data.snoozeKind.value
          : this.snoozeKind,
      snoozeUntil: data.snoozeUntil.present
          ? data.snoozeUntil.value
          : this.snoozeUntil,
      consecutiveSnoozes: data.consecutiveSnoozes.present
          ? data.consecutiveSnoozes.value
          : this.consecutiveSnoozes,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      pausedUntil: data.pausedUntil.present
          ? data.pausedUntil.value
          : this.pausedUntil,
      pausedIndefinitely: data.pausedIndefinitely.present
          ? data.pausedIndefinitely.value
          : this.pausedIndefinitely,
      running: data.running.present ? data.running.value : this.running,
      ongoingKind: data.ongoingKind.present
          ? data.ongoingKind.value
          : this.ongoingKind,
      ongoingStartedAt: data.ongoingStartedAt.present
          ? data.ongoingStartedAt.value
          : this.ongoingStartedAt,
      ongoingDurationSeconds: data.ongoingDurationSeconds.present
          ? data.ongoingDurationSeconds.value
          : this.ongoingDurationSeconds,
      stoppedByInactivity: data.stoppedByInactivity.present
          ? data.stoppedByInactivity.value
          : this.stoppedByInactivity,
      changedAtMs: data.changedAtMs.present
          ? data.changedAtMs.value
          : this.changedAtMs,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SchedulerStateRow(')
          ..write('id: $id, ')
          ..write('lastActiveBreakAt: $lastActiveBreakAt, ')
          ..write('lastMicroBreakAt: $lastMicroBreakAt, ')
          ..write('snoozeKind: $snoozeKind, ')
          ..write('snoozeUntil: $snoozeUntil, ')
          ..write('consecutiveSnoozes: $consecutiveSnoozes, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedUntil: $pausedUntil, ')
          ..write('pausedIndefinitely: $pausedIndefinitely, ')
          ..write('running: $running, ')
          ..write('ongoingKind: $ongoingKind, ')
          ..write('ongoingStartedAt: $ongoingStartedAt, ')
          ..write('ongoingDurationSeconds: $ongoingDurationSeconds, ')
          ..write('stoppedByInactivity: $stoppedByInactivity, ')
          ..write('changedAtMs: $changedAtMs, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lastActiveBreakAt,
    lastMicroBreakAt,
    snoozeKind,
    snoozeUntil,
    consecutiveSnoozes,
    pausedAt,
    pausedUntil,
    pausedIndefinitely,
    running,
    ongoingKind,
    ongoingStartedAt,
    ongoingDurationSeconds,
    stoppedByInactivity,
    changedAtMs,
    pendingSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SchedulerStateRow &&
          other.id == this.id &&
          other.lastActiveBreakAt == this.lastActiveBreakAt &&
          other.lastMicroBreakAt == this.lastMicroBreakAt &&
          other.snoozeKind == this.snoozeKind &&
          other.snoozeUntil == this.snoozeUntil &&
          other.consecutiveSnoozes == this.consecutiveSnoozes &&
          other.pausedAt == this.pausedAt &&
          other.pausedUntil == this.pausedUntil &&
          other.pausedIndefinitely == this.pausedIndefinitely &&
          other.running == this.running &&
          other.ongoingKind == this.ongoingKind &&
          other.ongoingStartedAt == this.ongoingStartedAt &&
          other.ongoingDurationSeconds == this.ongoingDurationSeconds &&
          other.stoppedByInactivity == this.stoppedByInactivity &&
          other.changedAtMs == this.changedAtMs &&
          other.pendingSync == this.pendingSync);
}

class SchedulerStateTableCompanion extends UpdateCompanion<SchedulerStateRow> {
  final Value<int> id;
  final Value<DateTime?> lastActiveBreakAt;
  final Value<DateTime?> lastMicroBreakAt;
  final Value<BreakKind?> snoozeKind;
  final Value<DateTime?> snoozeUntil;
  final Value<int> consecutiveSnoozes;
  final Value<DateTime?> pausedAt;
  final Value<DateTime?> pausedUntil;
  final Value<bool> pausedIndefinitely;
  final Value<bool> running;
  final Value<BreakKind?> ongoingKind;
  final Value<DateTime?> ongoingStartedAt;
  final Value<int?> ongoingDurationSeconds;
  final Value<bool> stoppedByInactivity;
  final Value<int> changedAtMs;
  final Value<bool> pendingSync;
  const SchedulerStateTableCompanion({
    this.id = const Value.absent(),
    this.lastActiveBreakAt = const Value.absent(),
    this.lastMicroBreakAt = const Value.absent(),
    this.snoozeKind = const Value.absent(),
    this.snoozeUntil = const Value.absent(),
    this.consecutiveSnoozes = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.pausedIndefinitely = const Value.absent(),
    this.running = const Value.absent(),
    this.ongoingKind = const Value.absent(),
    this.ongoingStartedAt = const Value.absent(),
    this.ongoingDurationSeconds = const Value.absent(),
    this.stoppedByInactivity = const Value.absent(),
    this.changedAtMs = const Value.absent(),
    this.pendingSync = const Value.absent(),
  });
  SchedulerStateTableCompanion.insert({
    this.id = const Value.absent(),
    this.lastActiveBreakAt = const Value.absent(),
    this.lastMicroBreakAt = const Value.absent(),
    this.snoozeKind = const Value.absent(),
    this.snoozeUntil = const Value.absent(),
    required int consecutiveSnoozes,
    this.pausedAt = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    required bool pausedIndefinitely,
    this.running = const Value.absent(),
    this.ongoingKind = const Value.absent(),
    this.ongoingStartedAt = const Value.absent(),
    this.ongoingDurationSeconds = const Value.absent(),
    this.stoppedByInactivity = const Value.absent(),
    this.changedAtMs = const Value.absent(),
    this.pendingSync = const Value.absent(),
  }) : consecutiveSnoozes = Value(consecutiveSnoozes),
       pausedIndefinitely = Value(pausedIndefinitely);
  static Insertable<SchedulerStateRow> custom({
    Expression<int>? id,
    Expression<DateTime>? lastActiveBreakAt,
    Expression<DateTime>? lastMicroBreakAt,
    Expression<String>? snoozeKind,
    Expression<DateTime>? snoozeUntil,
    Expression<int>? consecutiveSnoozes,
    Expression<DateTime>? pausedAt,
    Expression<DateTime>? pausedUntil,
    Expression<bool>? pausedIndefinitely,
    Expression<bool>? running,
    Expression<String>? ongoingKind,
    Expression<DateTime>? ongoingStartedAt,
    Expression<int>? ongoingDurationSeconds,
    Expression<bool>? stoppedByInactivity,
    Expression<int>? changedAtMs,
    Expression<bool>? pendingSync,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastActiveBreakAt != null) 'last_active_break_at': lastActiveBreakAt,
      if (lastMicroBreakAt != null) 'last_micro_break_at': lastMicroBreakAt,
      if (snoozeKind != null) 'snooze_kind': snoozeKind,
      if (snoozeUntil != null) 'snooze_until': snoozeUntil,
      if (consecutiveSnoozes != null) 'consecutive_snoozes': consecutiveSnoozes,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (pausedUntil != null) 'paused_until': pausedUntil,
      if (pausedIndefinitely != null) 'paused_indefinitely': pausedIndefinitely,
      if (running != null) 'running': running,
      if (ongoingKind != null) 'ongoing_kind': ongoingKind,
      if (ongoingStartedAt != null) 'ongoing_started_at': ongoingStartedAt,
      if (ongoingDurationSeconds != null)
        'ongoing_duration_seconds': ongoingDurationSeconds,
      if (stoppedByInactivity != null)
        'stopped_by_inactivity': stoppedByInactivity,
      if (changedAtMs != null) 'changed_at_ms': changedAtMs,
      if (pendingSync != null) 'pending_sync': pendingSync,
    });
  }

  SchedulerStateTableCompanion copyWith({
    Value<int>? id,
    Value<DateTime?>? lastActiveBreakAt,
    Value<DateTime?>? lastMicroBreakAt,
    Value<BreakKind?>? snoozeKind,
    Value<DateTime?>? snoozeUntil,
    Value<int>? consecutiveSnoozes,
    Value<DateTime?>? pausedAt,
    Value<DateTime?>? pausedUntil,
    Value<bool>? pausedIndefinitely,
    Value<bool>? running,
    Value<BreakKind?>? ongoingKind,
    Value<DateTime?>? ongoingStartedAt,
    Value<int?>? ongoingDurationSeconds,
    Value<bool>? stoppedByInactivity,
    Value<int>? changedAtMs,
    Value<bool>? pendingSync,
  }) {
    return SchedulerStateTableCompanion(
      id: id ?? this.id,
      lastActiveBreakAt: lastActiveBreakAt ?? this.lastActiveBreakAt,
      lastMicroBreakAt: lastMicroBreakAt ?? this.lastMicroBreakAt,
      snoozeKind: snoozeKind ?? this.snoozeKind,
      snoozeUntil: snoozeUntil ?? this.snoozeUntil,
      consecutiveSnoozes: consecutiveSnoozes ?? this.consecutiveSnoozes,
      pausedAt: pausedAt ?? this.pausedAt,
      pausedUntil: pausedUntil ?? this.pausedUntil,
      pausedIndefinitely: pausedIndefinitely ?? this.pausedIndefinitely,
      running: running ?? this.running,
      ongoingKind: ongoingKind ?? this.ongoingKind,
      ongoingStartedAt: ongoingStartedAt ?? this.ongoingStartedAt,
      ongoingDurationSeconds:
          ongoingDurationSeconds ?? this.ongoingDurationSeconds,
      stoppedByInactivity: stoppedByInactivity ?? this.stoppedByInactivity,
      changedAtMs: changedAtMs ?? this.changedAtMs,
      pendingSync: pendingSync ?? this.pendingSync,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastActiveBreakAt.present) {
      map['last_active_break_at'] = Variable<DateTime>(lastActiveBreakAt.value);
    }
    if (lastMicroBreakAt.present) {
      map['last_micro_break_at'] = Variable<DateTime>(lastMicroBreakAt.value);
    }
    if (snoozeKind.present) {
      map['snooze_kind'] = Variable<String>(
        $SchedulerStateTableTable.$convertersnoozeKindn.toSql(snoozeKind.value),
      );
    }
    if (snoozeUntil.present) {
      map['snooze_until'] = Variable<DateTime>(snoozeUntil.value);
    }
    if (consecutiveSnoozes.present) {
      map['consecutive_snoozes'] = Variable<int>(consecutiveSnoozes.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (pausedUntil.present) {
      map['paused_until'] = Variable<DateTime>(pausedUntil.value);
    }
    if (pausedIndefinitely.present) {
      map['paused_indefinitely'] = Variable<bool>(pausedIndefinitely.value);
    }
    if (running.present) {
      map['running'] = Variable<bool>(running.value);
    }
    if (ongoingKind.present) {
      map['ongoing_kind'] = Variable<String>(
        $SchedulerStateTableTable.$converterongoingKindn.toSql(
          ongoingKind.value,
        ),
      );
    }
    if (ongoingStartedAt.present) {
      map['ongoing_started_at'] = Variable<DateTime>(ongoingStartedAt.value);
    }
    if (ongoingDurationSeconds.present) {
      map['ongoing_duration_seconds'] = Variable<int>(
        ongoingDurationSeconds.value,
      );
    }
    if (stoppedByInactivity.present) {
      map['stopped_by_inactivity'] = Variable<bool>(stoppedByInactivity.value);
    }
    if (changedAtMs.present) {
      map['changed_at_ms'] = Variable<int>(changedAtMs.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchedulerStateTableCompanion(')
          ..write('id: $id, ')
          ..write('lastActiveBreakAt: $lastActiveBreakAt, ')
          ..write('lastMicroBreakAt: $lastMicroBreakAt, ')
          ..write('snoozeKind: $snoozeKind, ')
          ..write('snoozeUntil: $snoozeUntil, ')
          ..write('consecutiveSnoozes: $consecutiveSnoozes, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedUntil: $pausedUntil, ')
          ..write('pausedIndefinitely: $pausedIndefinitely, ')
          ..write('running: $running, ')
          ..write('ongoingKind: $ongoingKind, ')
          ..write('ongoingStartedAt: $ongoingStartedAt, ')
          ..write('ongoingDurationSeconds: $ongoingDurationSeconds, ')
          ..write('stoppedByInactivity: $stoppedByInactivity, ')
          ..write('changedAtMs: $changedAtMs, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }
}

class $BreakEventsTable extends BreakEvents
    with TableInfo<$BreakEventsTable, BreakEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BreakEventsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<BreakKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BreakKind>($BreakEventsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<BreakOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BreakOutcome>($BreakEventsTable.$converteroutcome);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, outcome, at, syncId, synced];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'break_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<BreakEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BreakEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BreakEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: $BreakEventsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      outcome: $BreakEventsTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
      ),
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $BreakEventsTable createAlias(String alias) {
    return $BreakEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BreakKind, String, String> $converterkind =
      const EnumNameConverter<BreakKind>(BreakKind.values);
  static JsonTypeConverter2<BreakOutcome, String, String> $converteroutcome =
      const EnumNameConverter<BreakOutcome>(BreakOutcome.values);
}

class BreakEventRow extends DataClass implements Insertable<BreakEventRow> {
  final int id;
  final BreakKind kind;
  final BreakOutcome outcome;
  final DateTime at;

  /// Added in schema 8 for sync: an id shared by every device, and whether
  /// the event is already on the server.
  final String? syncId;
  final bool synced;
  const BreakEventRow({
    required this.id,
    required this.kind,
    required this.outcome,
    required this.at,
    this.syncId,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<String>(
        $BreakEventsTable.$converterkind.toSql(kind),
      );
    }
    {
      map['outcome'] = Variable<String>(
        $BreakEventsTable.$converteroutcome.toSql(outcome),
      );
    }
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  BreakEventsCompanion toCompanion(bool nullToAbsent) {
    return BreakEventsCompanion(
      id: Value(id),
      kind: Value(kind),
      outcome: Value(outcome),
      at: Value(at),
      syncId: syncId == null && nullToAbsent
          ? const Value.absent()
          : Value(syncId),
      synced: Value(synced),
    );
  }

  factory BreakEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BreakEventRow(
      id: serializer.fromJson<int>(json['id']),
      kind: $BreakEventsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      outcome: $BreakEventsTable.$converteroutcome.fromJson(
        serializer.fromJson<String>(json['outcome']),
      ),
      at: serializer.fromJson<DateTime>(json['at']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(
        $BreakEventsTable.$converterkind.toJson(kind),
      ),
      'outcome': serializer.toJson<String>(
        $BreakEventsTable.$converteroutcome.toJson(outcome),
      ),
      'at': serializer.toJson<DateTime>(at),
      'syncId': serializer.toJson<String?>(syncId),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  BreakEventRow copyWith({
    int? id,
    BreakKind? kind,
    BreakOutcome? outcome,
    DateTime? at,
    Value<String?> syncId = const Value.absent(),
    bool? synced,
  }) => BreakEventRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    outcome: outcome ?? this.outcome,
    at: at ?? this.at,
    syncId: syncId.present ? syncId.value : this.syncId,
    synced: synced ?? this.synced,
  );
  BreakEventRow copyWithCompanion(BreakEventsCompanion data) {
    return BreakEventRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      at: data.at.present ? data.at.value : this.at,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BreakEventRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('outcome: $outcome, ')
          ..write('at: $at, ')
          ..write('syncId: $syncId, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, outcome, at, syncId, synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BreakEventRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.outcome == this.outcome &&
          other.at == this.at &&
          other.syncId == this.syncId &&
          other.synced == this.synced);
}

class BreakEventsCompanion extends UpdateCompanion<BreakEventRow> {
  final Value<int> id;
  final Value<BreakKind> kind;
  final Value<BreakOutcome> outcome;
  final Value<DateTime> at;
  final Value<String?> syncId;
  final Value<bool> synced;
  const BreakEventsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.outcome = const Value.absent(),
    this.at = const Value.absent(),
    this.syncId = const Value.absent(),
    this.synced = const Value.absent(),
  });
  BreakEventsCompanion.insert({
    this.id = const Value.absent(),
    required BreakKind kind,
    required BreakOutcome outcome,
    required DateTime at,
    this.syncId = const Value.absent(),
    this.synced = const Value.absent(),
  }) : kind = Value(kind),
       outcome = Value(outcome),
       at = Value(at);
  static Insertable<BreakEventRow> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? outcome,
    Expression<DateTime>? at,
    Expression<String>? syncId,
    Expression<bool>? synced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (outcome != null) 'outcome': outcome,
      if (at != null) 'at': at,
      if (syncId != null) 'sync_id': syncId,
      if (synced != null) 'synced': synced,
    });
  }

  BreakEventsCompanion copyWith({
    Value<int>? id,
    Value<BreakKind>? kind,
    Value<BreakOutcome>? outcome,
    Value<DateTime>? at,
    Value<String?>? syncId,
    Value<bool>? synced,
  }) {
    return BreakEventsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      outcome: outcome ?? this.outcome,
      at: at ?? this.at,
      syncId: syncId ?? this.syncId,
      synced: synced ?? this.synced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $BreakEventsTable.$converterkind.toSql(kind.value),
      );
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $BreakEventsTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BreakEventsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('outcome: $outcome, ')
          ..write('at: $at, ')
          ..write('syncId: $syncId, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }
}

class $AppearanceTableTable extends AppearanceTable
    with TableInfo<$AppearanceTableTable, AppearanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppearanceTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => _isSingleRow,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _darkModeMeta = const VerificationMeta(
    'darkMode',
  );
  @override
  late final GeneratedColumn<bool> darkMode = GeneratedColumn<bool>(
    'dark_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dark_mode" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AccentColor, String> accent =
      GeneratedColumn<String>(
        'accent',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AccentColor>($AppearanceTableTable.$converteraccent);
  @override
  late final GeneratedColumnWithTypeConverter<TimerStyle, String> timerStyle =
      GeneratedColumn<String>(
        'timer_style',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(TimerStyle.classic.name),
      ).withConverter<TimerStyle>($AppearanceTableTable.$convertertimerStyle);
  @override
  late final GeneratedColumnWithTypeConverter<ThemeChoice, String> themeChoice =
      GeneratedColumn<String>(
        'theme_choice',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ThemeChoice.system.name),
      ).withConverter<ThemeChoice>($AppearanceTableTable.$converterthemeChoice);
  @override
  late final GeneratedColumnWithTypeConverter<AppLanguage, String> language =
      GeneratedColumn<String>(
        'language',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(AppLanguage.system.name),
      ).withConverter<AppLanguage>($AppearanceTableTable.$converterlanguage);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    darkMode,
    accent,
    timerStyle,
    themeChoice,
    language,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'appearance';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppearanceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dark_mode')) {
      context.handle(
        _darkModeMeta,
        darkMode.isAcceptableOrUnknown(data['dark_mode']!, _darkModeMeta),
      );
    } else if (isInserting) {
      context.missing(_darkModeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppearanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppearanceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      darkMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dark_mode'],
      )!,
      accent: $AppearanceTableTable.$converteraccent.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}accent'],
        )!,
      ),
      timerStyle: $AppearanceTableTable.$convertertimerStyle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}timer_style'],
        )!,
      ),
      themeChoice: $AppearanceTableTable.$converterthemeChoice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme_choice'],
        )!,
      ),
      language: $AppearanceTableTable.$converterlanguage.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}language'],
        )!,
      ),
    );
  }

  @override
  $AppearanceTableTable createAlias(String alias) {
    return $AppearanceTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AccentColor, String, String> $converteraccent =
      const EnumNameConverter<AccentColor>(AccentColor.values);
  static JsonTypeConverter2<TimerStyle, String, String> $convertertimerStyle =
      const EnumNameConverter<TimerStyle>(TimerStyle.values);
  static JsonTypeConverter2<ThemeChoice, String, String> $converterthemeChoice =
      const EnumNameConverter<ThemeChoice>(ThemeChoice.values);
  static JsonTypeConverter2<AppLanguage, String, String> $converterlanguage =
      const EnumNameConverter<AppLanguage>(AppLanguage.values);
}

class AppearanceRow extends DataClass implements Insertable<AppearanceRow> {
  final int id;
  final bool darkMode;
  final AccentColor accent;
  final TimerStyle timerStyle;

  /// Added in schema 11; replaces [darkMode], which is kept in step for
  /// older versions of the app.
  final ThemeChoice themeChoice;

  /// Added in schema 13.
  final AppLanguage language;
  const AppearanceRow({
    required this.id,
    required this.darkMode,
    required this.accent,
    required this.timerStyle,
    required this.themeChoice,
    required this.language,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dark_mode'] = Variable<bool>(darkMode);
    {
      map['accent'] = Variable<String>(
        $AppearanceTableTable.$converteraccent.toSql(accent),
      );
    }
    {
      map['timer_style'] = Variable<String>(
        $AppearanceTableTable.$convertertimerStyle.toSql(timerStyle),
      );
    }
    {
      map['theme_choice'] = Variable<String>(
        $AppearanceTableTable.$converterthemeChoice.toSql(themeChoice),
      );
    }
    {
      map['language'] = Variable<String>(
        $AppearanceTableTable.$converterlanguage.toSql(language),
      );
    }
    return map;
  }

  AppearanceTableCompanion toCompanion(bool nullToAbsent) {
    return AppearanceTableCompanion(
      id: Value(id),
      darkMode: Value(darkMode),
      accent: Value(accent),
      timerStyle: Value(timerStyle),
      themeChoice: Value(themeChoice),
      language: Value(language),
    );
  }

  factory AppearanceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppearanceRow(
      id: serializer.fromJson<int>(json['id']),
      darkMode: serializer.fromJson<bool>(json['darkMode']),
      accent: $AppearanceTableTable.$converteraccent.fromJson(
        serializer.fromJson<String>(json['accent']),
      ),
      timerStyle: $AppearanceTableTable.$convertertimerStyle.fromJson(
        serializer.fromJson<String>(json['timerStyle']),
      ),
      themeChoice: $AppearanceTableTable.$converterthemeChoice.fromJson(
        serializer.fromJson<String>(json['themeChoice']),
      ),
      language: $AppearanceTableTable.$converterlanguage.fromJson(
        serializer.fromJson<String>(json['language']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'darkMode': serializer.toJson<bool>(darkMode),
      'accent': serializer.toJson<String>(
        $AppearanceTableTable.$converteraccent.toJson(accent),
      ),
      'timerStyle': serializer.toJson<String>(
        $AppearanceTableTable.$convertertimerStyle.toJson(timerStyle),
      ),
      'themeChoice': serializer.toJson<String>(
        $AppearanceTableTable.$converterthemeChoice.toJson(themeChoice),
      ),
      'language': serializer.toJson<String>(
        $AppearanceTableTable.$converterlanguage.toJson(language),
      ),
    };
  }

  AppearanceRow copyWith({
    int? id,
    bool? darkMode,
    AccentColor? accent,
    TimerStyle? timerStyle,
    ThemeChoice? themeChoice,
    AppLanguage? language,
  }) => AppearanceRow(
    id: id ?? this.id,
    darkMode: darkMode ?? this.darkMode,
    accent: accent ?? this.accent,
    timerStyle: timerStyle ?? this.timerStyle,
    themeChoice: themeChoice ?? this.themeChoice,
    language: language ?? this.language,
  );
  AppearanceRow copyWithCompanion(AppearanceTableCompanion data) {
    return AppearanceRow(
      id: data.id.present ? data.id.value : this.id,
      darkMode: data.darkMode.present ? data.darkMode.value : this.darkMode,
      accent: data.accent.present ? data.accent.value : this.accent,
      timerStyle: data.timerStyle.present
          ? data.timerStyle.value
          : this.timerStyle,
      themeChoice: data.themeChoice.present
          ? data.themeChoice.value
          : this.themeChoice,
      language: data.language.present ? data.language.value : this.language,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppearanceRow(')
          ..write('id: $id, ')
          ..write('darkMode: $darkMode, ')
          ..write('accent: $accent, ')
          ..write('timerStyle: $timerStyle, ')
          ..write('themeChoice: $themeChoice, ')
          ..write('language: $language')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, darkMode, accent, timerStyle, themeChoice, language);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppearanceRow &&
          other.id == this.id &&
          other.darkMode == this.darkMode &&
          other.accent == this.accent &&
          other.timerStyle == this.timerStyle &&
          other.themeChoice == this.themeChoice &&
          other.language == this.language);
}

class AppearanceTableCompanion extends UpdateCompanion<AppearanceRow> {
  final Value<int> id;
  final Value<bool> darkMode;
  final Value<AccentColor> accent;
  final Value<TimerStyle> timerStyle;
  final Value<ThemeChoice> themeChoice;
  final Value<AppLanguage> language;
  const AppearanceTableCompanion({
    this.id = const Value.absent(),
    this.darkMode = const Value.absent(),
    this.accent = const Value.absent(),
    this.timerStyle = const Value.absent(),
    this.themeChoice = const Value.absent(),
    this.language = const Value.absent(),
  });
  AppearanceTableCompanion.insert({
    this.id = const Value.absent(),
    required bool darkMode,
    required AccentColor accent,
    this.timerStyle = const Value.absent(),
    this.themeChoice = const Value.absent(),
    this.language = const Value.absent(),
  }) : darkMode = Value(darkMode),
       accent = Value(accent);
  static Insertable<AppearanceRow> custom({
    Expression<int>? id,
    Expression<bool>? darkMode,
    Expression<String>? accent,
    Expression<String>? timerStyle,
    Expression<String>? themeChoice,
    Expression<String>? language,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (darkMode != null) 'dark_mode': darkMode,
      if (accent != null) 'accent': accent,
      if (timerStyle != null) 'timer_style': timerStyle,
      if (themeChoice != null) 'theme_choice': themeChoice,
      if (language != null) 'language': language,
    });
  }

  AppearanceTableCompanion copyWith({
    Value<int>? id,
    Value<bool>? darkMode,
    Value<AccentColor>? accent,
    Value<TimerStyle>? timerStyle,
    Value<ThemeChoice>? themeChoice,
    Value<AppLanguage>? language,
  }) {
    return AppearanceTableCompanion(
      id: id ?? this.id,
      darkMode: darkMode ?? this.darkMode,
      accent: accent ?? this.accent,
      timerStyle: timerStyle ?? this.timerStyle,
      themeChoice: themeChoice ?? this.themeChoice,
      language: language ?? this.language,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (darkMode.present) {
      map['dark_mode'] = Variable<bool>(darkMode.value);
    }
    if (accent.present) {
      map['accent'] = Variable<String>(
        $AppearanceTableTable.$converteraccent.toSql(accent.value),
      );
    }
    if (timerStyle.present) {
      map['timer_style'] = Variable<String>(
        $AppearanceTableTable.$convertertimerStyle.toSql(timerStyle.value),
      );
    }
    if (themeChoice.present) {
      map['theme_choice'] = Variable<String>(
        $AppearanceTableTable.$converterthemeChoice.toSql(themeChoice.value),
      );
    }
    if (language.present) {
      map['language'] = Variable<String>(
        $AppearanceTableTable.$converterlanguage.toSql(language.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppearanceTableCompanion(')
          ..write('id: $id, ')
          ..write('darkMode: $darkMode, ')
          ..write('accent: $accent, ')
          ..write('timerStyle: $timerStyle, ')
          ..write('themeChoice: $themeChoice, ')
          ..write('language: $language')
          ..write(')'))
        .toString();
  }
}

class $DesktopSettingsTableTable extends DesktopSettingsTable
    with TableInfo<$DesktopSettingsTableTable, DesktopSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DesktopSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => _isSingleRow,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startWithSystemMeta = const VerificationMeta(
    'startWithSystem',
  );
  @override
  late final GeneratedColumn<bool> startWithSystem = GeneratedColumn<bool>(
    'start_with_system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("start_with_system" IN (0, 1))',
    ),
  );
  static const VerificationMeta _waitWhileBusyMeta = const VerificationMeta(
    'waitWhileBusy',
  );
  @override
  late final GeneratedColumn<bool> waitWhileBusy = GeneratedColumn<bool>(
    'wait_while_busy',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("wait_while_busy" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _fullScreenBreakMeta = const VerificationMeta(
    'fullScreenBreak',
  );
  @override
  late final GeneratedColumn<bool> fullScreenBreak = GeneratedColumn<bool>(
    'full_screen_break',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("full_screen_break" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _blinksShownMeta = const VerificationMeta(
    'blinksShown',
  );
  @override
  late final GeneratedColumn<String> blinksShown = GeneratedColumn<String>(
    'blinks_shown',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startWithSystem,
    waitWhileBusy,
    fullScreenBreak,
    blinksShown,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'desktop_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DesktopSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start_with_system')) {
      context.handle(
        _startWithSystemMeta,
        startWithSystem.isAcceptableOrUnknown(
          data['start_with_system']!,
          _startWithSystemMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startWithSystemMeta);
    }
    if (data.containsKey('wait_while_busy')) {
      context.handle(
        _waitWhileBusyMeta,
        waitWhileBusy.isAcceptableOrUnknown(
          data['wait_while_busy']!,
          _waitWhileBusyMeta,
        ),
      );
    }
    if (data.containsKey('full_screen_break')) {
      context.handle(
        _fullScreenBreakMeta,
        fullScreenBreak.isAcceptableOrUnknown(
          data['full_screen_break']!,
          _fullScreenBreakMeta,
        ),
      );
    }
    if (data.containsKey('blinks_shown')) {
      context.handle(
        _blinksShownMeta,
        blinksShown.isAcceptableOrUnknown(
          data['blinks_shown']!,
          _blinksShownMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DesktopSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DesktopSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startWithSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}start_with_system'],
      )!,
      waitWhileBusy: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}wait_while_busy'],
      )!,
      fullScreenBreak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}full_screen_break'],
      )!,
      blinksShown: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blinks_shown'],
      )!,
    );
  }

  @override
  $DesktopSettingsTableTable createAlias(String alias) {
    return $DesktopSettingsTableTable(attachedDatabase, alias);
  }
}

class DesktopSettingsRow extends DataClass
    implements Insertable<DesktopSettingsRow> {
  final int id;
  final bool startWithSystem;

  /// Breaks wait while the user is busy. Added in schema 10.
  final bool waitWhileBusy;

  /// Breaks fill the screen (Windows). Added in schema 12.
  final bool fullScreenBreak;

  /// When guided blinking was last shown here (`BlinkGuide.encode`). Added
  /// in schema 15.
  final String blinksShown;
  const DesktopSettingsRow({
    required this.id,
    required this.startWithSystem,
    required this.waitWhileBusy,
    required this.fullScreenBreak,
    required this.blinksShown,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['start_with_system'] = Variable<bool>(startWithSystem);
    map['wait_while_busy'] = Variable<bool>(waitWhileBusy);
    map['full_screen_break'] = Variable<bool>(fullScreenBreak);
    map['blinks_shown'] = Variable<String>(blinksShown);
    return map;
  }

  DesktopSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return DesktopSettingsTableCompanion(
      id: Value(id),
      startWithSystem: Value(startWithSystem),
      waitWhileBusy: Value(waitWhileBusy),
      fullScreenBreak: Value(fullScreenBreak),
      blinksShown: Value(blinksShown),
    );
  }

  factory DesktopSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DesktopSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      startWithSystem: serializer.fromJson<bool>(json['startWithSystem']),
      waitWhileBusy: serializer.fromJson<bool>(json['waitWhileBusy']),
      fullScreenBreak: serializer.fromJson<bool>(json['fullScreenBreak']),
      blinksShown: serializer.fromJson<String>(json['blinksShown']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startWithSystem': serializer.toJson<bool>(startWithSystem),
      'waitWhileBusy': serializer.toJson<bool>(waitWhileBusy),
      'fullScreenBreak': serializer.toJson<bool>(fullScreenBreak),
      'blinksShown': serializer.toJson<String>(blinksShown),
    };
  }

  DesktopSettingsRow copyWith({
    int? id,
    bool? startWithSystem,
    bool? waitWhileBusy,
    bool? fullScreenBreak,
    String? blinksShown,
  }) => DesktopSettingsRow(
    id: id ?? this.id,
    startWithSystem: startWithSystem ?? this.startWithSystem,
    waitWhileBusy: waitWhileBusy ?? this.waitWhileBusy,
    fullScreenBreak: fullScreenBreak ?? this.fullScreenBreak,
    blinksShown: blinksShown ?? this.blinksShown,
  );
  DesktopSettingsRow copyWithCompanion(DesktopSettingsTableCompanion data) {
    return DesktopSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      startWithSystem: data.startWithSystem.present
          ? data.startWithSystem.value
          : this.startWithSystem,
      waitWhileBusy: data.waitWhileBusy.present
          ? data.waitWhileBusy.value
          : this.waitWhileBusy,
      fullScreenBreak: data.fullScreenBreak.present
          ? data.fullScreenBreak.value
          : this.fullScreenBreak,
      blinksShown: data.blinksShown.present
          ? data.blinksShown.value
          : this.blinksShown,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DesktopSettingsRow(')
          ..write('id: $id, ')
          ..write('startWithSystem: $startWithSystem, ')
          ..write('waitWhileBusy: $waitWhileBusy, ')
          ..write('fullScreenBreak: $fullScreenBreak, ')
          ..write('blinksShown: $blinksShown')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startWithSystem,
    waitWhileBusy,
    fullScreenBreak,
    blinksShown,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DesktopSettingsRow &&
          other.id == this.id &&
          other.startWithSystem == this.startWithSystem &&
          other.waitWhileBusy == this.waitWhileBusy &&
          other.fullScreenBreak == this.fullScreenBreak &&
          other.blinksShown == this.blinksShown);
}

class DesktopSettingsTableCompanion
    extends UpdateCompanion<DesktopSettingsRow> {
  final Value<int> id;
  final Value<bool> startWithSystem;
  final Value<bool> waitWhileBusy;
  final Value<bool> fullScreenBreak;
  final Value<String> blinksShown;
  const DesktopSettingsTableCompanion({
    this.id = const Value.absent(),
    this.startWithSystem = const Value.absent(),
    this.waitWhileBusy = const Value.absent(),
    this.fullScreenBreak = const Value.absent(),
    this.blinksShown = const Value.absent(),
  });
  DesktopSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    required bool startWithSystem,
    this.waitWhileBusy = const Value.absent(),
    this.fullScreenBreak = const Value.absent(),
    this.blinksShown = const Value.absent(),
  }) : startWithSystem = Value(startWithSystem);
  static Insertable<DesktopSettingsRow> custom({
    Expression<int>? id,
    Expression<bool>? startWithSystem,
    Expression<bool>? waitWhileBusy,
    Expression<bool>? fullScreenBreak,
    Expression<String>? blinksShown,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startWithSystem != null) 'start_with_system': startWithSystem,
      if (waitWhileBusy != null) 'wait_while_busy': waitWhileBusy,
      if (fullScreenBreak != null) 'full_screen_break': fullScreenBreak,
      if (blinksShown != null) 'blinks_shown': blinksShown,
    });
  }

  DesktopSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<bool>? startWithSystem,
    Value<bool>? waitWhileBusy,
    Value<bool>? fullScreenBreak,
    Value<String>? blinksShown,
  }) {
    return DesktopSettingsTableCompanion(
      id: id ?? this.id,
      startWithSystem: startWithSystem ?? this.startWithSystem,
      waitWhileBusy: waitWhileBusy ?? this.waitWhileBusy,
      fullScreenBreak: fullScreenBreak ?? this.fullScreenBreak,
      blinksShown: blinksShown ?? this.blinksShown,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startWithSystem.present) {
      map['start_with_system'] = Variable<bool>(startWithSystem.value);
    }
    if (waitWhileBusy.present) {
      map['wait_while_busy'] = Variable<bool>(waitWhileBusy.value);
    }
    if (fullScreenBreak.present) {
      map['full_screen_break'] = Variable<bool>(fullScreenBreak.value);
    }
    if (blinksShown.present) {
      map['blinks_shown'] = Variable<String>(blinksShown.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DesktopSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('startWithSystem: $startWithSystem, ')
          ..write('waitWhileBusy: $waitWhileBusy, ')
          ..write('fullScreenBreak: $fullScreenBreak, ')
          ..write('blinksShown: $blinksShown')
          ..write(')'))
        .toString();
  }
}

class $SyncMetaTableTable extends SyncMetaTable
    with TableInfo<$SyncMetaTableTable, SyncMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetaTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => _isSingleRow,
    type: DriftSqlType.int,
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
  static const VerificationMeta _eventsCursorMsMeta = const VerificationMeta(
    'eventsCursorMs',
  );
  @override
  late final GeneratedColumn<int> eventsCursorMs = GeneratedColumn<int>(
    'events_cursor_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, deviceId, eventsCursorMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('events_cursor_ms')) {
      context.handle(
        _eventsCursorMsMeta,
        eventsCursorMs.isAcceptableOrUnknown(
          data['events_cursor_ms']!,
          _eventsCursorMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      eventsCursorMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}events_cursor_ms'],
      ),
    );
  }

  @override
  $SyncMetaTableTable createAlias(String alias) {
    return $SyncMetaTableTable(attachedDatabase, alias);
  }
}

class SyncMetaRow extends DataClass implements Insertable<SyncMetaRow> {
  final int id;

  /// Random id of this install, stored with each upload.
  final String deviceId;

  /// Server time of the newest downloaded event (milliseconds since epoch).
  final int? eventsCursorMs;
  const SyncMetaRow({
    required this.id,
    required this.deviceId,
    this.eventsCursorMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['device_id'] = Variable<String>(deviceId);
    if (!nullToAbsent || eventsCursorMs != null) {
      map['events_cursor_ms'] = Variable<int>(eventsCursorMs);
    }
    return map;
  }

  SyncMetaTableCompanion toCompanion(bool nullToAbsent) {
    return SyncMetaTableCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      eventsCursorMs: eventsCursorMs == null && nullToAbsent
          ? const Value.absent()
          : Value(eventsCursorMs),
    );
  }

  factory SyncMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetaRow(
      id: serializer.fromJson<int>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      eventsCursorMs: serializer.fromJson<int?>(json['eventsCursorMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'eventsCursorMs': serializer.toJson<int?>(eventsCursorMs),
    };
  }

  SyncMetaRow copyWith({
    int? id,
    String? deviceId,
    Value<int?> eventsCursorMs = const Value.absent(),
  }) => SyncMetaRow(
    id: id ?? this.id,
    deviceId: deviceId ?? this.deviceId,
    eventsCursorMs: eventsCursorMs.present
        ? eventsCursorMs.value
        : this.eventsCursorMs,
  );
  SyncMetaRow copyWithCompanion(SyncMetaTableCompanion data) {
    return SyncMetaRow(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      eventsCursorMs: data.eventsCursorMs.present
          ? data.eventsCursorMs.value
          : this.eventsCursorMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaRow(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('eventsCursorMs: $eventsCursorMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deviceId, eventsCursorMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetaRow &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.eventsCursorMs == this.eventsCursorMs);
}

class SyncMetaTableCompanion extends UpdateCompanion<SyncMetaRow> {
  final Value<int> id;
  final Value<String> deviceId;
  final Value<int?> eventsCursorMs;
  const SyncMetaTableCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.eventsCursorMs = const Value.absent(),
  });
  SyncMetaTableCompanion.insert({
    this.id = const Value.absent(),
    required String deviceId,
    this.eventsCursorMs = const Value.absent(),
  }) : deviceId = Value(deviceId);
  static Insertable<SyncMetaRow> custom({
    Expression<int>? id,
    Expression<String>? deviceId,
    Expression<int>? eventsCursorMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (eventsCursorMs != null) 'events_cursor_ms': eventsCursorMs,
    });
  }

  SyncMetaTableCompanion copyWith({
    Value<int>? id,
    Value<String>? deviceId,
    Value<int?>? eventsCursorMs,
  }) {
    return SyncMetaTableCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      eventsCursorMs: eventsCursorMs ?? this.eventsCursorMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (eventsCursorMs.present) {
      map['events_cursor_ms'] = Variable<int>(eventsCursorMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaTableCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('eventsCursorMs: $eventsCursorMs')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  late final $SchedulerStateTableTable schedulerStateTable =
      $SchedulerStateTableTable(this);
  late final $BreakEventsTable breakEvents = $BreakEventsTable(this);
  late final $AppearanceTableTable appearanceTable = $AppearanceTableTable(
    this,
  );
  late final $DesktopSettingsTableTable desktopSettingsTable =
      $DesktopSettingsTableTable(this);
  late final $SyncMetaTableTable syncMetaTable = $SyncMetaTableTable(this);
  late final Index breakEventsAt = Index(
    'break_events_at',
    'CREATE INDEX break_events_at ON break_events (at)',
  );
  late final Index breakEventsSyncId = Index(
    'break_events_sync_id',
    'CREATE UNIQUE INDEX break_events_sync_id ON break_events (sync_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settingsTable,
    schedulerStateTable,
    breakEvents,
    appearanceTable,
    desktopSettingsTable,
    syncMetaTable,
    breakEventsAt,
    breakEventsSyncId,
  ];
}

typedef $$SettingsTableTableCreateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<int> id,
      required bool activeEnabled,
      required int activeIntervalSeconds,
      required int activeDurationSeconds,
      required bool microEnabled,
      required int microIntervalSeconds,
      required int microDurationSeconds,
      required int activeHoursStartMinutes,
      required int activeHoursEndMinutes,
      Value<bool> activeHoursEnabled,
      required int snoozeSeconds,
      required int maxConsecutiveSnoozes,
      required int microSkipMarginSeconds,
      Value<bool> guidedBlink,
      Value<bool> blinkCues,
      Value<int> changedAtMs,
      Value<bool> pendingSync,
    });
typedef $$SettingsTableTableUpdateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<int> id,
      Value<bool> activeEnabled,
      Value<int> activeIntervalSeconds,
      Value<int> activeDurationSeconds,
      Value<bool> microEnabled,
      Value<int> microIntervalSeconds,
      Value<int> microDurationSeconds,
      Value<int> activeHoursStartMinutes,
      Value<int> activeHoursEndMinutes,
      Value<bool> activeHoursEnabled,
      Value<int> snoozeSeconds,
      Value<int> maxConsecutiveSnoozes,
      Value<int> microSkipMarginSeconds,
      Value<bool> guidedBlink,
      Value<bool> blinkCues,
      Value<int> changedAtMs,
      Value<bool> pendingSync,
    });

class $$SettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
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

  ColumnFilters<bool> get activeEnabled => $composableBuilder(
    column: $table.activeEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeIntervalSeconds => $composableBuilder(
    column: $table.activeIntervalSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeDurationSeconds => $composableBuilder(
    column: $table.activeDurationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get microEnabled => $composableBuilder(
    column: $table.microEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get microIntervalSeconds => $composableBuilder(
    column: $table.microIntervalSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get microDurationSeconds => $composableBuilder(
    column: $table.microDurationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeHoursStartMinutes => $composableBuilder(
    column: $table.activeHoursStartMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeHoursEndMinutes => $composableBuilder(
    column: $table.activeHoursEndMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activeHoursEnabled => $composableBuilder(
    column: $table.activeHoursEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozeSeconds => $composableBuilder(
    column: $table.snoozeSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxConsecutiveSnoozes => $composableBuilder(
    column: $table.maxConsecutiveSnoozes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get microSkipMarginSeconds => $composableBuilder(
    column: $table.microSkipMarginSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get guidedBlink => $composableBuilder(
    column: $table.guidedBlink,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blinkCues => $composableBuilder(
    column: $table.blinkCues,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changedAtMs => $composableBuilder(
    column: $table.changedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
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

  ColumnOrderings<bool> get activeEnabled => $composableBuilder(
    column: $table.activeEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeIntervalSeconds => $composableBuilder(
    column: $table.activeIntervalSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeDurationSeconds => $composableBuilder(
    column: $table.activeDurationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get microEnabled => $composableBuilder(
    column: $table.microEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get microIntervalSeconds => $composableBuilder(
    column: $table.microIntervalSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get microDurationSeconds => $composableBuilder(
    column: $table.microDurationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeHoursStartMinutes => $composableBuilder(
    column: $table.activeHoursStartMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeHoursEndMinutes => $composableBuilder(
    column: $table.activeHoursEndMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activeHoursEnabled => $composableBuilder(
    column: $table.activeHoursEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozeSeconds => $composableBuilder(
    column: $table.snoozeSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxConsecutiveSnoozes => $composableBuilder(
    column: $table.maxConsecutiveSnoozes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get microSkipMarginSeconds => $composableBuilder(
    column: $table.microSkipMarginSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get guidedBlink => $composableBuilder(
    column: $table.guidedBlink,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blinkCues => $composableBuilder(
    column: $table.blinkCues,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedAtMs => $composableBuilder(
    column: $table.changedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get activeEnabled => $composableBuilder(
    column: $table.activeEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeIntervalSeconds => $composableBuilder(
    column: $table.activeIntervalSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeDurationSeconds => $composableBuilder(
    column: $table.activeDurationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get microEnabled => $composableBuilder(
    column: $table.microEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get microIntervalSeconds => $composableBuilder(
    column: $table.microIntervalSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get microDurationSeconds => $composableBuilder(
    column: $table.microDurationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeHoursStartMinutes => $composableBuilder(
    column: $table.activeHoursStartMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeHoursEndMinutes => $composableBuilder(
    column: $table.activeHoursEndMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get activeHoursEnabled => $composableBuilder(
    column: $table.activeHoursEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozeSeconds => $composableBuilder(
    column: $table.snoozeSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxConsecutiveSnoozes => $composableBuilder(
    column: $table.maxConsecutiveSnoozes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get microSkipMarginSeconds => $composableBuilder(
    column: $table.microSkipMarginSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get guidedBlink => $composableBuilder(
    column: $table.guidedBlink,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get blinkCues =>
      $composableBuilder(column: $table.blinkCues, builder: (column) => column);

  GeneratedColumn<int> get changedAtMs => $composableBuilder(
    column: $table.changedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );
}

class $$SettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTableTable,
          SettingsRow,
          $$SettingsTableTableFilterComposer,
          $$SettingsTableTableOrderingComposer,
          $$SettingsTableTableAnnotationComposer,
          $$SettingsTableTableCreateCompanionBuilder,
          $$SettingsTableTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableTableManager(_$AppDatabase db, $SettingsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> activeEnabled = const Value.absent(),
                Value<int> activeIntervalSeconds = const Value.absent(),
                Value<int> activeDurationSeconds = const Value.absent(),
                Value<bool> microEnabled = const Value.absent(),
                Value<int> microIntervalSeconds = const Value.absent(),
                Value<int> microDurationSeconds = const Value.absent(),
                Value<int> activeHoursStartMinutes = const Value.absent(),
                Value<int> activeHoursEndMinutes = const Value.absent(),
                Value<bool> activeHoursEnabled = const Value.absent(),
                Value<int> snoozeSeconds = const Value.absent(),
                Value<int> maxConsecutiveSnoozes = const Value.absent(),
                Value<int> microSkipMarginSeconds = const Value.absent(),
                Value<bool> guidedBlink = const Value.absent(),
                Value<bool> blinkCues = const Value.absent(),
                Value<int> changedAtMs = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
              }) => SettingsTableCompanion(
                id: id,
                activeEnabled: activeEnabled,
                activeIntervalSeconds: activeIntervalSeconds,
                activeDurationSeconds: activeDurationSeconds,
                microEnabled: microEnabled,
                microIntervalSeconds: microIntervalSeconds,
                microDurationSeconds: microDurationSeconds,
                activeHoursStartMinutes: activeHoursStartMinutes,
                activeHoursEndMinutes: activeHoursEndMinutes,
                activeHoursEnabled: activeHoursEnabled,
                snoozeSeconds: snoozeSeconds,
                maxConsecutiveSnoozes: maxConsecutiveSnoozes,
                microSkipMarginSeconds: microSkipMarginSeconds,
                guidedBlink: guidedBlink,
                blinkCues: blinkCues,
                changedAtMs: changedAtMs,
                pendingSync: pendingSync,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required bool activeEnabled,
                required int activeIntervalSeconds,
                required int activeDurationSeconds,
                required bool microEnabled,
                required int microIntervalSeconds,
                required int microDurationSeconds,
                required int activeHoursStartMinutes,
                required int activeHoursEndMinutes,
                Value<bool> activeHoursEnabled = const Value.absent(),
                required int snoozeSeconds,
                required int maxConsecutiveSnoozes,
                required int microSkipMarginSeconds,
                Value<bool> guidedBlink = const Value.absent(),
                Value<bool> blinkCues = const Value.absent(),
                Value<int> changedAtMs = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
              }) => SettingsTableCompanion.insert(
                id: id,
                activeEnabled: activeEnabled,
                activeIntervalSeconds: activeIntervalSeconds,
                activeDurationSeconds: activeDurationSeconds,
                microEnabled: microEnabled,
                microIntervalSeconds: microIntervalSeconds,
                microDurationSeconds: microDurationSeconds,
                activeHoursStartMinutes: activeHoursStartMinutes,
                activeHoursEndMinutes: activeHoursEndMinutes,
                activeHoursEnabled: activeHoursEnabled,
                snoozeSeconds: snoozeSeconds,
                maxConsecutiveSnoozes: maxConsecutiveSnoozes,
                microSkipMarginSeconds: microSkipMarginSeconds,
                guidedBlink: guidedBlink,
                blinkCues: blinkCues,
                changedAtMs: changedAtMs,
                pendingSync: pendingSync,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTableTable, SettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SettingsTableTable,
                    SettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTableTable,
      SettingsRow,
      $$SettingsTableTableFilterComposer,
      $$SettingsTableTableOrderingComposer,
      $$SettingsTableTableAnnotationComposer,
      $$SettingsTableTableCreateCompanionBuilder,
      $$SettingsTableTableUpdateCompanionBuilder,
      (
        SettingsRow,
        BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsRow>,
      ),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $$SchedulerStateTableTableCreateCompanionBuilder =
    SchedulerStateTableCompanion Function({
      Value<int> id,
      Value<DateTime?> lastActiveBreakAt,
      Value<DateTime?> lastMicroBreakAt,
      Value<BreakKind?> snoozeKind,
      Value<DateTime?> snoozeUntil,
      required int consecutiveSnoozes,
      Value<DateTime?> pausedAt,
      Value<DateTime?> pausedUntil,
      required bool pausedIndefinitely,
      Value<bool> running,
      Value<BreakKind?> ongoingKind,
      Value<DateTime?> ongoingStartedAt,
      Value<int?> ongoingDurationSeconds,
      Value<bool> stoppedByInactivity,
      Value<int> changedAtMs,
      Value<bool> pendingSync,
    });
typedef $$SchedulerStateTableTableUpdateCompanionBuilder =
    SchedulerStateTableCompanion Function({
      Value<int> id,
      Value<DateTime?> lastActiveBreakAt,
      Value<DateTime?> lastMicroBreakAt,
      Value<BreakKind?> snoozeKind,
      Value<DateTime?> snoozeUntil,
      Value<int> consecutiveSnoozes,
      Value<DateTime?> pausedAt,
      Value<DateTime?> pausedUntil,
      Value<bool> pausedIndefinitely,
      Value<bool> running,
      Value<BreakKind?> ongoingKind,
      Value<DateTime?> ongoingStartedAt,
      Value<int?> ongoingDurationSeconds,
      Value<bool> stoppedByInactivity,
      Value<int> changedAtMs,
      Value<bool> pendingSync,
    });

class $$SchedulerStateTableTableFilterComposer
    extends Composer<_$AppDatabase, $SchedulerStateTableTable> {
  $$SchedulerStateTableTableFilterComposer({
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

  ColumnFilters<DateTime> get lastActiveBreakAt => $composableBuilder(
    column: $table.lastActiveBreakAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastMicroBreakAt => $composableBuilder(
    column: $table.lastMicroBreakAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BreakKind?, BreakKind, String>
  get snoozeKind => $composableBuilder(
    column: $table.snoozeKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get consecutiveSnoozes => $composableBuilder(
    column: $table.consecutiveSnoozes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pausedIndefinitely => $composableBuilder(
    column: $table.pausedIndefinitely,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get running => $composableBuilder(
    column: $table.running,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BreakKind?, BreakKind, String>
  get ongoingKind => $composableBuilder(
    column: $table.ongoingKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get ongoingStartedAt => $composableBuilder(
    column: $table.ongoingStartedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ongoingDurationSeconds => $composableBuilder(
    column: $table.ongoingDurationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get stoppedByInactivity => $composableBuilder(
    column: $table.stoppedByInactivity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changedAtMs => $composableBuilder(
    column: $table.changedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SchedulerStateTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SchedulerStateTableTable> {
  $$SchedulerStateTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get lastActiveBreakAt => $composableBuilder(
    column: $table.lastActiveBreakAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastMicroBreakAt => $composableBuilder(
    column: $table.lastMicroBreakAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snoozeKind => $composableBuilder(
    column: $table.snoozeKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consecutiveSnoozes => $composableBuilder(
    column: $table.consecutiveSnoozes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pausedIndefinitely => $composableBuilder(
    column: $table.pausedIndefinitely,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get running => $composableBuilder(
    column: $table.running,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ongoingKind => $composableBuilder(
    column: $table.ongoingKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ongoingStartedAt => $composableBuilder(
    column: $table.ongoingStartedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ongoingDurationSeconds => $composableBuilder(
    column: $table.ongoingDurationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stoppedByInactivity => $composableBuilder(
    column: $table.stoppedByInactivity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedAtMs => $composableBuilder(
    column: $table.changedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SchedulerStateTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SchedulerStateTableTable> {
  $$SchedulerStateTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get lastActiveBreakAt => $composableBuilder(
    column: $table.lastActiveBreakAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastMicroBreakAt => $composableBuilder(
    column: $table.lastMicroBreakAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<BreakKind?, String> get snoozeKind =>
      $composableBuilder(
        column: $table.snoozeKind,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => column,
  );

  GeneratedColumn<int> get consecutiveSnoozes => $composableBuilder(
    column: $table.consecutiveSnoozes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pausedIndefinitely => $composableBuilder(
    column: $table.pausedIndefinitely,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get running =>
      $composableBuilder(column: $table.running, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BreakKind?, String> get ongoingKind =>
      $composableBuilder(
        column: $table.ongoingKind,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get ongoingStartedAt => $composableBuilder(
    column: $table.ongoingStartedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ongoingDurationSeconds => $composableBuilder(
    column: $table.ongoingDurationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get stoppedByInactivity => $composableBuilder(
    column: $table.stoppedByInactivity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get changedAtMs => $composableBuilder(
    column: $table.changedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );
}

class $$SchedulerStateTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SchedulerStateTableTable,
          SchedulerStateRow,
          $$SchedulerStateTableTableFilterComposer,
          $$SchedulerStateTableTableOrderingComposer,
          $$SchedulerStateTableTableAnnotationComposer,
          $$SchedulerStateTableTableCreateCompanionBuilder,
          $$SchedulerStateTableTableUpdateCompanionBuilder,
          (
            SchedulerStateRow,
            BaseReferences<
              _$AppDatabase,
              $SchedulerStateTableTable,
              SchedulerStateRow
            >,
          ),
          SchedulerStateRow,
          PrefetchHooks Function()
        > {
  $$SchedulerStateTableTableTableManager(
    _$AppDatabase db,
    $SchedulerStateTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SchedulerStateTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SchedulerStateTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SchedulerStateTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> lastActiveBreakAt = const Value.absent(),
                Value<DateTime?> lastMicroBreakAt = const Value.absent(),
                Value<BreakKind?> snoozeKind = const Value.absent(),
                Value<DateTime?> snoozeUntil = const Value.absent(),
                Value<int> consecutiveSnoozes = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<DateTime?> pausedUntil = const Value.absent(),
                Value<bool> pausedIndefinitely = const Value.absent(),
                Value<bool> running = const Value.absent(),
                Value<BreakKind?> ongoingKind = const Value.absent(),
                Value<DateTime?> ongoingStartedAt = const Value.absent(),
                Value<int?> ongoingDurationSeconds = const Value.absent(),
                Value<bool> stoppedByInactivity = const Value.absent(),
                Value<int> changedAtMs = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
              }) => SchedulerStateTableCompanion(
                id: id,
                lastActiveBreakAt: lastActiveBreakAt,
                lastMicroBreakAt: lastMicroBreakAt,
                snoozeKind: snoozeKind,
                snoozeUntil: snoozeUntil,
                consecutiveSnoozes: consecutiveSnoozes,
                pausedAt: pausedAt,
                pausedUntil: pausedUntil,
                pausedIndefinitely: pausedIndefinitely,
                running: running,
                ongoingKind: ongoingKind,
                ongoingStartedAt: ongoingStartedAt,
                ongoingDurationSeconds: ongoingDurationSeconds,
                stoppedByInactivity: stoppedByInactivity,
                changedAtMs: changedAtMs,
                pendingSync: pendingSync,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> lastActiveBreakAt = const Value.absent(),
                Value<DateTime?> lastMicroBreakAt = const Value.absent(),
                Value<BreakKind?> snoozeKind = const Value.absent(),
                Value<DateTime?> snoozeUntil = const Value.absent(),
                required int consecutiveSnoozes,
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<DateTime?> pausedUntil = const Value.absent(),
                required bool pausedIndefinitely,
                Value<bool> running = const Value.absent(),
                Value<BreakKind?> ongoingKind = const Value.absent(),
                Value<DateTime?> ongoingStartedAt = const Value.absent(),
                Value<int?> ongoingDurationSeconds = const Value.absent(),
                Value<bool> stoppedByInactivity = const Value.absent(),
                Value<int> changedAtMs = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
              }) => SchedulerStateTableCompanion.insert(
                id: id,
                lastActiveBreakAt: lastActiveBreakAt,
                lastMicroBreakAt: lastMicroBreakAt,
                snoozeKind: snoozeKind,
                snoozeUntil: snoozeUntil,
                consecutiveSnoozes: consecutiveSnoozes,
                pausedAt: pausedAt,
                pausedUntil: pausedUntil,
                pausedIndefinitely: pausedIndefinitely,
                running: running,
                ongoingKind: ongoingKind,
                ongoingStartedAt: ongoingStartedAt,
                ongoingDurationSeconds: ongoingDurationSeconds,
                stoppedByInactivity: stoppedByInactivity,
                changedAtMs: changedAtMs,
                pendingSync: pendingSync,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SchedulerStateTableTable, SchedulerStateRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SchedulerStateTableTable,
                    SchedulerStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SchedulerStateTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SchedulerStateTableTable,
      SchedulerStateRow,
      $$SchedulerStateTableTableFilterComposer,
      $$SchedulerStateTableTableOrderingComposer,
      $$SchedulerStateTableTableAnnotationComposer,
      $$SchedulerStateTableTableCreateCompanionBuilder,
      $$SchedulerStateTableTableUpdateCompanionBuilder,
      (
        SchedulerStateRow,
        BaseReferences<
          _$AppDatabase,
          $SchedulerStateTableTable,
          SchedulerStateRow
        >,
      ),
      SchedulerStateRow,
      PrefetchHooks Function()
    >;
typedef $$BreakEventsTableCreateCompanionBuilder =
    BreakEventsCompanion Function({
      Value<int> id,
      required BreakKind kind,
      required BreakOutcome outcome,
      required DateTime at,
      Value<String?> syncId,
      Value<bool> synced,
    });
typedef $$BreakEventsTableUpdateCompanionBuilder =
    BreakEventsCompanion Function({
      Value<int> id,
      Value<BreakKind> kind,
      Value<BreakOutcome> outcome,
      Value<DateTime> at,
      Value<String?> syncId,
      Value<bool> synced,
    });

class $$BreakEventsTableFilterComposer
    extends Composer<_$AppDatabase, $BreakEventsTable> {
  $$BreakEventsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<BreakKind, BreakKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<BreakOutcome, BreakOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BreakEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $BreakEventsTable> {
  $$BreakEventsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BreakEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BreakEventsTable> {
  $$BreakEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BreakKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BreakOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$BreakEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BreakEventsTable,
          BreakEventRow,
          $$BreakEventsTableFilterComposer,
          $$BreakEventsTableOrderingComposer,
          $$BreakEventsTableAnnotationComposer,
          $$BreakEventsTableCreateCompanionBuilder,
          $$BreakEventsTableUpdateCompanionBuilder,
          (
            BreakEventRow,
            BaseReferences<_$AppDatabase, $BreakEventsTable, BreakEventRow>,
          ),
          BreakEventRow,
          PrefetchHooks Function()
        > {
  $$BreakEventsTableTableManager(_$AppDatabase db, $BreakEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BreakEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BreakEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BreakEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<BreakKind> kind = const Value.absent(),
                Value<BreakOutcome> outcome = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
                Value<bool> synced = const Value.absent(),
              }) => BreakEventsCompanion(
                id: id,
                kind: kind,
                outcome: outcome,
                at: at,
                syncId: syncId,
                synced: synced,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required BreakKind kind,
                required BreakOutcome outcome,
                required DateTime at,
                Value<String?> syncId = const Value.absent(),
                Value<bool> synced = const Value.absent(),
              }) => BreakEventsCompanion.insert(
                id: id,
                kind: kind,
                outcome: outcome,
                at: at,
                syncId: syncId,
                synced: synced,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BreakEventsTable, BreakEventRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BreakEventsTable,
                    BreakEventRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BreakEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BreakEventsTable,
      BreakEventRow,
      $$BreakEventsTableFilterComposer,
      $$BreakEventsTableOrderingComposer,
      $$BreakEventsTableAnnotationComposer,
      $$BreakEventsTableCreateCompanionBuilder,
      $$BreakEventsTableUpdateCompanionBuilder,
      (
        BreakEventRow,
        BaseReferences<_$AppDatabase, $BreakEventsTable, BreakEventRow>,
      ),
      BreakEventRow,
      PrefetchHooks Function()
    >;
typedef $$AppearanceTableTableCreateCompanionBuilder =
    AppearanceTableCompanion Function({
      Value<int> id,
      required bool darkMode,
      required AccentColor accent,
      Value<TimerStyle> timerStyle,
      Value<ThemeChoice> themeChoice,
      Value<AppLanguage> language,
    });
typedef $$AppearanceTableTableUpdateCompanionBuilder =
    AppearanceTableCompanion Function({
      Value<int> id,
      Value<bool> darkMode,
      Value<AccentColor> accent,
      Value<TimerStyle> timerStyle,
      Value<ThemeChoice> themeChoice,
      Value<AppLanguage> language,
    });

class $$AppearanceTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppearanceTableTable> {
  $$AppearanceTableTableFilterComposer({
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

  ColumnFilters<bool> get darkMode => $composableBuilder(
    column: $table.darkMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AccentColor, AccentColor, String> get accent =>
      $composableBuilder(
        column: $table.accent,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<TimerStyle, TimerStyle, String>
  get timerStyle => $composableBuilder(
    column: $table.timerStyle,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ThemeChoice, ThemeChoice, String>
  get themeChoice => $composableBuilder(
    column: $table.themeChoice,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<AppLanguage, AppLanguage, String>
  get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$AppearanceTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppearanceTableTable> {
  $$AppearanceTableTableOrderingComposer({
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

  ColumnOrderings<bool> get darkMode => $composableBuilder(
    column: $table.darkMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accent => $composableBuilder(
    column: $table.accent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timerStyle => $composableBuilder(
    column: $table.timerStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeChoice => $composableBuilder(
    column: $table.themeChoice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppearanceTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppearanceTableTable> {
  $$AppearanceTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get darkMode =>
      $composableBuilder(column: $table.darkMode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AccentColor, String> get accent =>
      $composableBuilder(column: $table.accent, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TimerStyle, String> get timerStyle =>
      $composableBuilder(
        column: $table.timerStyle,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ThemeChoice, String> get themeChoice =>
      $composableBuilder(
        column: $table.themeChoice,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<AppLanguage, String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);
}

class $$AppearanceTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppearanceTableTable,
          AppearanceRow,
          $$AppearanceTableTableFilterComposer,
          $$AppearanceTableTableOrderingComposer,
          $$AppearanceTableTableAnnotationComposer,
          $$AppearanceTableTableCreateCompanionBuilder,
          $$AppearanceTableTableUpdateCompanionBuilder,
          (
            AppearanceRow,
            BaseReferences<_$AppDatabase, $AppearanceTableTable, AppearanceRow>,
          ),
          AppearanceRow,
          PrefetchHooks Function()
        > {
  $$AppearanceTableTableTableManager(
    _$AppDatabase db,
    $AppearanceTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppearanceTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppearanceTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppearanceTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> darkMode = const Value.absent(),
                Value<AccentColor> accent = const Value.absent(),
                Value<TimerStyle> timerStyle = const Value.absent(),
                Value<ThemeChoice> themeChoice = const Value.absent(),
                Value<AppLanguage> language = const Value.absent(),
              }) => AppearanceTableCompanion(
                id: id,
                darkMode: darkMode,
                accent: accent,
                timerStyle: timerStyle,
                themeChoice: themeChoice,
                language: language,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required bool darkMode,
                required AccentColor accent,
                Value<TimerStyle> timerStyle = const Value.absent(),
                Value<ThemeChoice> themeChoice = const Value.absent(),
                Value<AppLanguage> language = const Value.absent(),
              }) => AppearanceTableCompanion.insert(
                id: id,
                darkMode: darkMode,
                accent: accent,
                timerStyle: timerStyle,
                themeChoice: themeChoice,
                language: language,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppearanceTableTable, AppearanceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppearanceTableTable,
                    AppearanceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppearanceTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppearanceTableTable,
      AppearanceRow,
      $$AppearanceTableTableFilterComposer,
      $$AppearanceTableTableOrderingComposer,
      $$AppearanceTableTableAnnotationComposer,
      $$AppearanceTableTableCreateCompanionBuilder,
      $$AppearanceTableTableUpdateCompanionBuilder,
      (
        AppearanceRow,
        BaseReferences<_$AppDatabase, $AppearanceTableTable, AppearanceRow>,
      ),
      AppearanceRow,
      PrefetchHooks Function()
    >;
typedef $$DesktopSettingsTableTableCreateCompanionBuilder =
    DesktopSettingsTableCompanion Function({
      Value<int> id,
      required bool startWithSystem,
      Value<bool> waitWhileBusy,
      Value<bool> fullScreenBreak,
      Value<String> blinksShown,
    });
typedef $$DesktopSettingsTableTableUpdateCompanionBuilder =
    DesktopSettingsTableCompanion Function({
      Value<int> id,
      Value<bool> startWithSystem,
      Value<bool> waitWhileBusy,
      Value<bool> fullScreenBreak,
      Value<String> blinksShown,
    });

class $$DesktopSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DesktopSettingsTableTable> {
  $$DesktopSettingsTableTableFilterComposer({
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

  ColumnFilters<bool> get startWithSystem => $composableBuilder(
    column: $table.startWithSystem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get waitWhileBusy => $composableBuilder(
    column: $table.waitWhileBusy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fullScreenBreak => $composableBuilder(
    column: $table.fullScreenBreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blinksShown => $composableBuilder(
    column: $table.blinksShown,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DesktopSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DesktopSettingsTableTable> {
  $$DesktopSettingsTableTableOrderingComposer({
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

  ColumnOrderings<bool> get startWithSystem => $composableBuilder(
    column: $table.startWithSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get waitWhileBusy => $composableBuilder(
    column: $table.waitWhileBusy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fullScreenBreak => $composableBuilder(
    column: $table.fullScreenBreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blinksShown => $composableBuilder(
    column: $table.blinksShown,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DesktopSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DesktopSettingsTableTable> {
  $$DesktopSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get startWithSystem => $composableBuilder(
    column: $table.startWithSystem,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get waitWhileBusy => $composableBuilder(
    column: $table.waitWhileBusy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get fullScreenBreak => $composableBuilder(
    column: $table.fullScreenBreak,
    builder: (column) => column,
  );

  GeneratedColumn<String> get blinksShown => $composableBuilder(
    column: $table.blinksShown,
    builder: (column) => column,
  );
}

class $$DesktopSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DesktopSettingsTableTable,
          DesktopSettingsRow,
          $$DesktopSettingsTableTableFilterComposer,
          $$DesktopSettingsTableTableOrderingComposer,
          $$DesktopSettingsTableTableAnnotationComposer,
          $$DesktopSettingsTableTableCreateCompanionBuilder,
          $$DesktopSettingsTableTableUpdateCompanionBuilder,
          (
            DesktopSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $DesktopSettingsTableTable,
              DesktopSettingsRow
            >,
          ),
          DesktopSettingsRow,
          PrefetchHooks Function()
        > {
  $$DesktopSettingsTableTableTableManager(
    _$AppDatabase db,
    $DesktopSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DesktopSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DesktopSettingsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DesktopSettingsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> startWithSystem = const Value.absent(),
                Value<bool> waitWhileBusy = const Value.absent(),
                Value<bool> fullScreenBreak = const Value.absent(),
                Value<String> blinksShown = const Value.absent(),
              }) => DesktopSettingsTableCompanion(
                id: id,
                startWithSystem: startWithSystem,
                waitWhileBusy: waitWhileBusy,
                fullScreenBreak: fullScreenBreak,
                blinksShown: blinksShown,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required bool startWithSystem,
                Value<bool> waitWhileBusy = const Value.absent(),
                Value<bool> fullScreenBreak = const Value.absent(),
                Value<String> blinksShown = const Value.absent(),
              }) => DesktopSettingsTableCompanion.insert(
                id: id,
                startWithSystem: startWithSystem,
                waitWhileBusy: waitWhileBusy,
                fullScreenBreak: fullScreenBreak,
                blinksShown: blinksShown,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DesktopSettingsTableTable, DesktopSettingsRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DesktopSettingsTableTable,
                    DesktopSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DesktopSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DesktopSettingsTableTable,
      DesktopSettingsRow,
      $$DesktopSettingsTableTableFilterComposer,
      $$DesktopSettingsTableTableOrderingComposer,
      $$DesktopSettingsTableTableAnnotationComposer,
      $$DesktopSettingsTableTableCreateCompanionBuilder,
      $$DesktopSettingsTableTableUpdateCompanionBuilder,
      (
        DesktopSettingsRow,
        BaseReferences<
          _$AppDatabase,
          $DesktopSettingsTableTable,
          DesktopSettingsRow
        >,
      ),
      DesktopSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$SyncMetaTableTableCreateCompanionBuilder =
    SyncMetaTableCompanion Function({
      Value<int> id,
      required String deviceId,
      Value<int?> eventsCursorMs,
    });
typedef $$SyncMetaTableTableUpdateCompanionBuilder =
    SyncMetaTableCompanion Function({
      Value<int> id,
      Value<String> deviceId,
      Value<int?> eventsCursorMs,
    });

class $$SyncMetaTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetaTableTable> {
  $$SyncMetaTableTableFilterComposer({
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

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eventsCursorMs => $composableBuilder(
    column: $table.eventsCursorMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetaTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetaTableTable> {
  $$SyncMetaTableTableOrderingComposer({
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

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eventsCursorMs => $composableBuilder(
    column: $table.eventsCursorMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetaTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetaTableTable> {
  $$SyncMetaTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get eventsCursorMs => $composableBuilder(
    column: $table.eventsCursorMs,
    builder: (column) => column,
  );
}

class $$SyncMetaTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetaTableTable,
          SyncMetaRow,
          $$SyncMetaTableTableFilterComposer,
          $$SyncMetaTableTableOrderingComposer,
          $$SyncMetaTableTableAnnotationComposer,
          $$SyncMetaTableTableCreateCompanionBuilder,
          $$SyncMetaTableTableUpdateCompanionBuilder,
          (
            SyncMetaRow,
            BaseReferences<_$AppDatabase, $SyncMetaTableTable, SyncMetaRow>,
          ),
          SyncMetaRow,
          PrefetchHooks Function()
        > {
  $$SyncMetaTableTableTableManager(_$AppDatabase db, $SyncMetaTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetaTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetaTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetaTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int?> eventsCursorMs = const Value.absent(),
              }) => SyncMetaTableCompanion(
                id: id,
                deviceId: deviceId,
                eventsCursorMs: eventsCursorMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String deviceId,
                Value<int?> eventsCursorMs = const Value.absent(),
              }) => SyncMetaTableCompanion.insert(
                id: id,
                deviceId: deviceId,
                eventsCursorMs: eventsCursorMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetaTableTable, SyncMetaRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncMetaTableTable,
                    SyncMetaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetaTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetaTableTable,
      SyncMetaRow,
      $$SyncMetaTableTableFilterComposer,
      $$SyncMetaTableTableOrderingComposer,
      $$SyncMetaTableTableAnnotationComposer,
      $$SyncMetaTableTableCreateCompanionBuilder,
      $$SyncMetaTableTableUpdateCompanionBuilder,
      (
        SyncMetaRow,
        BaseReferences<_$AppDatabase, $SyncMetaTableTable, SyncMetaRow>,
      ),
      SyncMetaRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
  $$SchedulerStateTableTableTableManager get schedulerStateTable =>
      $$SchedulerStateTableTableTableManager(_db, _db.schedulerStateTable);
  $$BreakEventsTableTableManager get breakEvents =>
      $$BreakEventsTableTableManager(_db, _db.breakEvents);
  $$AppearanceTableTableTableManager get appearanceTable =>
      $$AppearanceTableTableTableManager(_db, _db.appearanceTable);
  $$DesktopSettingsTableTableTableManager get desktopSettingsTable =>
      $$DesktopSettingsTableTableTableManager(_db, _db.desktopSettingsTable);
  $$SyncMetaTableTableTableManager get syncMetaTable =>
      $$SyncMetaTableTableTableManager(_db, _db.syncMetaTable);
}
