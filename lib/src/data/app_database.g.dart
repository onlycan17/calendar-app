// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $EventCacheEntriesTable extends EventCacheEntries
    with TableInfo<$EventCacheEntriesTable, EventCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventCacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<DateTime> endsAt = GeneratedColumn<DateTime>(
    'ends_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calendarIdMeta = const VerificationMeta(
    'calendarId',
  );
  @override
  late final GeneratedColumn<String> calendarId = GeneratedColumn<String>(
    'calendar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAllDayMeta = const VerificationMeta(
    'isAllDay',
  );
  @override
  late final GeneratedColumn<bool> isAllDay = GeneratedColumn<bool>(
    'is_all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_all_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPendingMeta = const VerificationMeta(
    'isPending',
  );
  @override
  late final GeneratedColumn<bool> isPending = GeneratedColumn<bool>(
    'is_pending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pending" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    startsAt,
    endsAt,
    calendarId,
    colorHex,
    isAllDay,
    isPending,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_cache_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventCacheEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endsAtMeta);
    }
    if (data.containsKey('calendar_id')) {
      context.handle(
        _calendarIdMeta,
        calendarId.isAcceptableOrUnknown(data['calendar_id']!, _calendarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_calendarIdMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('is_all_day')) {
      context.handle(
        _isAllDayMeta,
        isAllDay.isAcceptableOrUnknown(data['is_all_day']!, _isAllDayMeta),
      );
    }
    if (data.containsKey('is_pending')) {
      context.handle(
        _isPendingMeta,
        isPending.isAcceptableOrUnknown(data['is_pending']!, _isPendingMeta),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventCacheEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      )!,
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ends_at'],
      )!,
      calendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_id'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      ),
      isAllDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_all_day'],
      )!,
      isPending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pending'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $EventCacheEntriesTable createAlias(String alias) {
    return $EventCacheEntriesTable(attachedDatabase, alias);
  }
}

class EventCacheEntry extends DataClass implements Insertable<EventCacheEntry> {
  final String id;
  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final String calendarId;
  final String? colorHex;
  final bool isAllDay;
  final bool isPending;
  final DateTime syncedAt;
  const EventCacheEntry({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.calendarId,
    this.colorHex,
    required this.isAllDay,
    required this.isPending,
    required this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['starts_at'] = Variable<DateTime>(startsAt);
    map['ends_at'] = Variable<DateTime>(endsAt);
    map['calendar_id'] = Variable<String>(calendarId);
    if (!nullToAbsent || colorHex != null) {
      map['color_hex'] = Variable<String>(colorHex);
    }
    map['is_all_day'] = Variable<bool>(isAllDay);
    map['is_pending'] = Variable<bool>(isPending);
    map['synced_at'] = Variable<DateTime>(syncedAt);
    return map;
  }

  EventCacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return EventCacheEntriesCompanion(
      id: Value(id),
      title: Value(title),
      startsAt: Value(startsAt),
      endsAt: Value(endsAt),
      calendarId: Value(calendarId),
      colorHex: colorHex == null && nullToAbsent
          ? const Value.absent()
          : Value(colorHex),
      isAllDay: Value(isAllDay),
      isPending: Value(isPending),
      syncedAt: Value(syncedAt),
    );
  }

  factory EventCacheEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventCacheEntry(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      startsAt: serializer.fromJson<DateTime>(json['startsAt']),
      endsAt: serializer.fromJson<DateTime>(json['endsAt']),
      calendarId: serializer.fromJson<String>(json['calendarId']),
      colorHex: serializer.fromJson<String?>(json['colorHex']),
      isAllDay: serializer.fromJson<bool>(json['isAllDay']),
      isPending: serializer.fromJson<bool>(json['isPending']),
      syncedAt: serializer.fromJson<DateTime>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'startsAt': serializer.toJson<DateTime>(startsAt),
      'endsAt': serializer.toJson<DateTime>(endsAt),
      'calendarId': serializer.toJson<String>(calendarId),
      'colorHex': serializer.toJson<String?>(colorHex),
      'isAllDay': serializer.toJson<bool>(isAllDay),
      'isPending': serializer.toJson<bool>(isPending),
      'syncedAt': serializer.toJson<DateTime>(syncedAt),
    };
  }

  EventCacheEntry copyWith({
    String? id,
    String? title,
    DateTime? startsAt,
    DateTime? endsAt,
    String? calendarId,
    Value<String?> colorHex = const Value.absent(),
    bool? isAllDay,
    bool? isPending,
    DateTime? syncedAt,
  }) => EventCacheEntry(
    id: id ?? this.id,
    title: title ?? this.title,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt ?? this.endsAt,
    calendarId: calendarId ?? this.calendarId,
    colorHex: colorHex.present ? colorHex.value : this.colorHex,
    isAllDay: isAllDay ?? this.isAllDay,
    isPending: isPending ?? this.isPending,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  EventCacheEntry copyWithCompanion(EventCacheEntriesCompanion data) {
    return EventCacheEntry(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      calendarId: data.calendarId.present
          ? data.calendarId.value
          : this.calendarId,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      isAllDay: data.isAllDay.present ? data.isAllDay.value : this.isAllDay,
      isPending: data.isPending.present ? data.isPending.value : this.isPending,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventCacheEntry(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('calendarId: $calendarId, ')
          ..write('colorHex: $colorHex, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('isPending: $isPending, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    startsAt,
    endsAt,
    calendarId,
    colorHex,
    isAllDay,
    isPending,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventCacheEntry &&
          other.id == this.id &&
          other.title == this.title &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.calendarId == this.calendarId &&
          other.colorHex == this.colorHex &&
          other.isAllDay == this.isAllDay &&
          other.isPending == this.isPending &&
          other.syncedAt == this.syncedAt);
}

class EventCacheEntriesCompanion extends UpdateCompanion<EventCacheEntry> {
  final Value<String> id;
  final Value<String> title;
  final Value<DateTime> startsAt;
  final Value<DateTime> endsAt;
  final Value<String> calendarId;
  final Value<String?> colorHex;
  final Value<bool> isAllDay;
  final Value<bool> isPending;
  final Value<DateTime> syncedAt;
  final Value<int> rowid;
  const EventCacheEntriesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.calendarId = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.isPending = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventCacheEntriesCompanion.insert({
    required String id,
    required String title,
    required DateTime startsAt,
    required DateTime endsAt,
    required String calendarId,
    this.colorHex = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.isPending = const Value.absent(),
    required DateTime syncedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       startsAt = Value(startsAt),
       endsAt = Value(endsAt),
       calendarId = Value(calendarId),
       syncedAt = Value(syncedAt);
  static Insertable<EventCacheEntry> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<DateTime>? startsAt,
    Expression<DateTime>? endsAt,
    Expression<String>? calendarId,
    Expression<String>? colorHex,
    Expression<bool>? isAllDay,
    Expression<bool>? isPending,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (calendarId != null) 'calendar_id': calendarId,
      if (colorHex != null) 'color_hex': colorHex,
      if (isAllDay != null) 'is_all_day': isAllDay,
      if (isPending != null) 'is_pending': isPending,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventCacheEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<DateTime>? startsAt,
    Value<DateTime>? endsAt,
    Value<String>? calendarId,
    Value<String?>? colorHex,
    Value<bool>? isAllDay,
    Value<bool>? isPending,
    Value<DateTime>? syncedAt,
    Value<int>? rowid,
  }) {
    return EventCacheEntriesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      calendarId: calendarId ?? this.calendarId,
      colorHex: colorHex ?? this.colorHex,
      isAllDay: isAllDay ?? this.isAllDay,
      isPending: isPending ?? this.isPending,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<DateTime>(endsAt.value);
    }
    if (calendarId.present) {
      map['calendar_id'] = Variable<String>(calendarId.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (isAllDay.present) {
      map['is_all_day'] = Variable<bool>(isAllDay.value);
    }
    if (isPending.present) {
      map['is_pending'] = Variable<bool>(isPending.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventCacheEntriesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('calendarId: $calendarId, ')
          ..write('colorHex: $colorHex, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('isPending: $isPending, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SelectedAlbumEntriesTable extends SelectedAlbumEntries
    with TableInfo<$SelectedAlbumEntriesTable, SelectedAlbumEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SelectedAlbumEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _selectedAtMeta = const VerificationMeta(
    'selectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> selectedAt = GeneratedColumn<DateTime>(
    'selected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, selectedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'selected_album_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SelectedAlbumEntry> instance, {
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
    if (data.containsKey('selected_at')) {
      context.handle(
        _selectedAtMeta,
        selectedAt.isAcceptableOrUnknown(data['selected_at']!, _selectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_selectedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SelectedAlbumEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SelectedAlbumEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      selectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}selected_at'],
      )!,
    );
  }

  @override
  $SelectedAlbumEntriesTable createAlias(String alias) {
    return $SelectedAlbumEntriesTable(attachedDatabase, alias);
  }
}

class SelectedAlbumEntry extends DataClass
    implements Insertable<SelectedAlbumEntry> {
  final String id;
  final String name;
  final DateTime selectedAt;
  const SelectedAlbumEntry({
    required this.id,
    required this.name,
    required this.selectedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['selected_at'] = Variable<DateTime>(selectedAt);
    return map;
  }

  SelectedAlbumEntriesCompanion toCompanion(bool nullToAbsent) {
    return SelectedAlbumEntriesCompanion(
      id: Value(id),
      name: Value(name),
      selectedAt: Value(selectedAt),
    );
  }

  factory SelectedAlbumEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SelectedAlbumEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      selectedAt: serializer.fromJson<DateTime>(json['selectedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'selectedAt': serializer.toJson<DateTime>(selectedAt),
    };
  }

  SelectedAlbumEntry copyWith({
    String? id,
    String? name,
    DateTime? selectedAt,
  }) => SelectedAlbumEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    selectedAt: selectedAt ?? this.selectedAt,
  );
  SelectedAlbumEntry copyWithCompanion(SelectedAlbumEntriesCompanion data) {
    return SelectedAlbumEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      selectedAt: data.selectedAt.present
          ? data.selectedAt.value
          : this.selectedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SelectedAlbumEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('selectedAt: $selectedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, selectedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SelectedAlbumEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.selectedAt == this.selectedAt);
}

class SelectedAlbumEntriesCompanion
    extends UpdateCompanion<SelectedAlbumEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> selectedAt;
  final Value<int> rowid;
  const SelectedAlbumEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.selectedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SelectedAlbumEntriesCompanion.insert({
    required String id,
    required String name,
    required DateTime selectedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       selectedAt = Value(selectedAt);
  static Insertable<SelectedAlbumEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? selectedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (selectedAt != null) 'selected_at': selectedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SelectedAlbumEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? selectedAt,
    Value<int>? rowid,
  }) {
    return SelectedAlbumEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      selectedAt: selectedAt ?? this.selectedAt,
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
    if (selectedAt.present) {
      map['selected_at'] = Variable<DateTime>(selectedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SelectedAlbumEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('selectedAt: $selectedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SelectedAssetEntriesTable extends SelectedAssetEntries
    with TableInfo<$SelectedAssetEntriesTable, SelectedAssetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SelectedAssetEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedAtMeta = const VerificationMeta(
    'selectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> selectedAt = GeneratedColumn<DateTime>(
    'selected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, sortOrder, selectedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'selected_asset_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SelectedAssetEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('selected_at')) {
      context.handle(
        _selectedAtMeta,
        selectedAt.isAcceptableOrUnknown(data['selected_at']!, _selectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_selectedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SelectedAssetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SelectedAssetEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      selectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}selected_at'],
      )!,
    );
  }

  @override
  $SelectedAssetEntriesTable createAlias(String alias) {
    return $SelectedAssetEntriesTable(attachedDatabase, alias);
  }
}

class SelectedAssetEntry extends DataClass
    implements Insertable<SelectedAssetEntry> {
  final String id;
  final int sortOrder;
  final DateTime selectedAt;
  const SelectedAssetEntry({
    required this.id,
    required this.sortOrder,
    required this.selectedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sort_order'] = Variable<int>(sortOrder);
    map['selected_at'] = Variable<DateTime>(selectedAt);
    return map;
  }

  SelectedAssetEntriesCompanion toCompanion(bool nullToAbsent) {
    return SelectedAssetEntriesCompanion(
      id: Value(id),
      sortOrder: Value(sortOrder),
      selectedAt: Value(selectedAt),
    );
  }

  factory SelectedAssetEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SelectedAssetEntry(
      id: serializer.fromJson<String>(json['id']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      selectedAt: serializer.fromJson<DateTime>(json['selectedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'selectedAt': serializer.toJson<DateTime>(selectedAt),
    };
  }

  SelectedAssetEntry copyWith({
    String? id,
    int? sortOrder,
    DateTime? selectedAt,
  }) => SelectedAssetEntry(
    id: id ?? this.id,
    sortOrder: sortOrder ?? this.sortOrder,
    selectedAt: selectedAt ?? this.selectedAt,
  );
  SelectedAssetEntry copyWithCompanion(SelectedAssetEntriesCompanion data) {
    return SelectedAssetEntry(
      id: data.id.present ? data.id.value : this.id,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      selectedAt: data.selectedAt.present
          ? data.selectedAt.value
          : this.selectedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SelectedAssetEntry(')
          ..write('id: $id, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('selectedAt: $selectedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sortOrder, selectedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SelectedAssetEntry &&
          other.id == this.id &&
          other.sortOrder == this.sortOrder &&
          other.selectedAt == this.selectedAt);
}

class SelectedAssetEntriesCompanion
    extends UpdateCompanion<SelectedAssetEntry> {
  final Value<String> id;
  final Value<int> sortOrder;
  final Value<DateTime> selectedAt;
  final Value<int> rowid;
  const SelectedAssetEntriesCompanion({
    this.id = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.selectedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SelectedAssetEntriesCompanion.insert({
    required String id,
    required int sortOrder,
    required DateTime selectedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sortOrder = Value(sortOrder),
       selectedAt = Value(selectedAt);
  static Insertable<SelectedAssetEntry> custom({
    Expression<String>? id,
    Expression<int>? sortOrder,
    Expression<DateTime>? selectedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (selectedAt != null) 'selected_at': selectedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SelectedAssetEntriesCompanion copyWith({
    Value<String>? id,
    Value<int>? sortOrder,
    Value<DateTime>? selectedAt,
    Value<int>? rowid,
  }) {
    return SelectedAssetEntriesCompanion(
      id: id ?? this.id,
      sortOrder: sortOrder ?? this.sortOrder,
      selectedAt: selectedAt ?? this.selectedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (selectedAt.present) {
      map['selected_at'] = Variable<DateTime>(selectedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SelectedAssetEntriesCompanion(')
          ..write('id: $id, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('selectedAt: $selectedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsEntriesTable extends SettingsEntries
    with TableInfo<$SettingsEntriesTable, SettingsEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _displayModeMeta = const VerificationMeta(
    'displayMode',
  );
  @override
  late final GeneratedColumn<String> displayMode = GeneratedColumn<String>(
    'display_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('photoFrame'),
  );
  static const VerificationMeta _slideIntervalSecondsMeta =
      const VerificationMeta('slideIntervalSeconds');
  @override
  late final GeneratedColumn<int> slideIntervalSeconds = GeneratedColumn<int>(
    'slide_interval_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _use24HourClockMeta = const VerificationMeta(
    'use24HourClock',
  );
  @override
  late final GeneratedColumn<bool> use24HourClock = GeneratedColumn<bool>(
    'use24_hour_clock',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("use24_hour_clock" IN (0, 1))',
    ),
  );
  static const VerificationMeta _keepScreenAwakeMeta = const VerificationMeta(
    'keepScreenAwake',
  );
  @override
  late final GeneratedColumn<bool> keepScreenAwake = GeneratedColumn<bool>(
    'keep_screen_awake',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("keep_screen_awake" IN (0, 1))',
    ),
  );
  static const VerificationMeta _showMemoriesMeta = const VerificationMeta(
    'showMemories',
  );
  @override
  late final GeneratedColumn<bool> showMemories = GeneratedColumn<bool>(
    'show_memories',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_memories" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayMode,
    templateId,
    slideIntervalSeconds,
    use24HourClock,
    keepScreenAwake,
    showMemories,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('display_mode')) {
      context.handle(
        _displayModeMeta,
        displayMode.isAcceptableOrUnknown(
          data['display_mode']!,
          _displayModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayModeMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('slide_interval_seconds')) {
      context.handle(
        _slideIntervalSecondsMeta,
        slideIntervalSeconds.isAcceptableOrUnknown(
          data['slide_interval_seconds']!,
          _slideIntervalSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_slideIntervalSecondsMeta);
    }
    if (data.containsKey('use24_hour_clock')) {
      context.handle(
        _use24HourClockMeta,
        use24HourClock.isAcceptableOrUnknown(
          data['use24_hour_clock']!,
          _use24HourClockMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_use24HourClockMeta);
    }
    if (data.containsKey('keep_screen_awake')) {
      context.handle(
        _keepScreenAwakeMeta,
        keepScreenAwake.isAcceptableOrUnknown(
          data['keep_screen_awake']!,
          _keepScreenAwakeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_keepScreenAwakeMeta);
    }
    if (data.containsKey('show_memories')) {
      context.handle(
        _showMemoriesMeta,
        showMemories.isAcceptableOrUnknown(
          data['show_memories']!,
          _showMemoriesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      displayMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_mode'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      slideIntervalSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slide_interval_seconds'],
      )!,
      use24HourClock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}use24_hour_clock'],
      )!,
      keepScreenAwake: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}keep_screen_awake'],
      )!,
      showMemories: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_memories'],
      )!,
    );
  }

  @override
  $SettingsEntriesTable createAlias(String alias) {
    return $SettingsEntriesTable(attachedDatabase, alias);
  }
}

class SettingsEntry extends DataClass implements Insertable<SettingsEntry> {
  final int id;
  final String displayMode;
  final String templateId;
  final int slideIntervalSeconds;
  final bool use24HourClock;
  final bool keepScreenAwake;
  final bool showMemories;
  const SettingsEntry({
    required this.id,
    required this.displayMode,
    required this.templateId,
    required this.slideIntervalSeconds,
    required this.use24HourClock,
    required this.keepScreenAwake,
    required this.showMemories,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['display_mode'] = Variable<String>(displayMode);
    map['template_id'] = Variable<String>(templateId);
    map['slide_interval_seconds'] = Variable<int>(slideIntervalSeconds);
    map['use24_hour_clock'] = Variable<bool>(use24HourClock);
    map['keep_screen_awake'] = Variable<bool>(keepScreenAwake);
    map['show_memories'] = Variable<bool>(showMemories);
    return map;
  }

  SettingsEntriesCompanion toCompanion(bool nullToAbsent) {
    return SettingsEntriesCompanion(
      id: Value(id),
      displayMode: Value(displayMode),
      templateId: Value(templateId),
      slideIntervalSeconds: Value(slideIntervalSeconds),
      use24HourClock: Value(use24HourClock),
      keepScreenAwake: Value(keepScreenAwake),
      showMemories: Value(showMemories),
    );
  }

  factory SettingsEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsEntry(
      id: serializer.fromJson<int>(json['id']),
      displayMode: serializer.fromJson<String>(json['displayMode']),
      templateId: serializer.fromJson<String>(json['templateId']),
      slideIntervalSeconds: serializer.fromJson<int>(
        json['slideIntervalSeconds'],
      ),
      use24HourClock: serializer.fromJson<bool>(json['use24HourClock']),
      keepScreenAwake: serializer.fromJson<bool>(json['keepScreenAwake']),
      showMemories: serializer.fromJson<bool>(json['showMemories']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayMode': serializer.toJson<String>(displayMode),
      'templateId': serializer.toJson<String>(templateId),
      'slideIntervalSeconds': serializer.toJson<int>(slideIntervalSeconds),
      'use24HourClock': serializer.toJson<bool>(use24HourClock),
      'keepScreenAwake': serializer.toJson<bool>(keepScreenAwake),
      'showMemories': serializer.toJson<bool>(showMemories),
    };
  }

  SettingsEntry copyWith({
    int? id,
    String? displayMode,
    String? templateId,
    int? slideIntervalSeconds,
    bool? use24HourClock,
    bool? keepScreenAwake,
    bool? showMemories,
  }) => SettingsEntry(
    id: id ?? this.id,
    displayMode: displayMode ?? this.displayMode,
    templateId: templateId ?? this.templateId,
    slideIntervalSeconds: slideIntervalSeconds ?? this.slideIntervalSeconds,
    use24HourClock: use24HourClock ?? this.use24HourClock,
    keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
    showMemories: showMemories ?? this.showMemories,
  );
  SettingsEntry copyWithCompanion(SettingsEntriesCompanion data) {
    return SettingsEntry(
      id: data.id.present ? data.id.value : this.id,
      displayMode: data.displayMode.present
          ? data.displayMode.value
          : this.displayMode,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      slideIntervalSeconds: data.slideIntervalSeconds.present
          ? data.slideIntervalSeconds.value
          : this.slideIntervalSeconds,
      use24HourClock: data.use24HourClock.present
          ? data.use24HourClock.value
          : this.use24HourClock,
      keepScreenAwake: data.keepScreenAwake.present
          ? data.keepScreenAwake.value
          : this.keepScreenAwake,
      showMemories: data.showMemories.present
          ? data.showMemories.value
          : this.showMemories,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsEntry(')
          ..write('id: $id, ')
          ..write('displayMode: $displayMode, ')
          ..write('templateId: $templateId, ')
          ..write('slideIntervalSeconds: $slideIntervalSeconds, ')
          ..write('use24HourClock: $use24HourClock, ')
          ..write('keepScreenAwake: $keepScreenAwake, ')
          ..write('showMemories: $showMemories')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayMode,
    templateId,
    slideIntervalSeconds,
    use24HourClock,
    keepScreenAwake,
    showMemories,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsEntry &&
          other.id == this.id &&
          other.displayMode == this.displayMode &&
          other.templateId == this.templateId &&
          other.slideIntervalSeconds == this.slideIntervalSeconds &&
          other.use24HourClock == this.use24HourClock &&
          other.keepScreenAwake == this.keepScreenAwake &&
          other.showMemories == this.showMemories);
}

class SettingsEntriesCompanion extends UpdateCompanion<SettingsEntry> {
  final Value<int> id;
  final Value<String> displayMode;
  final Value<String> templateId;
  final Value<int> slideIntervalSeconds;
  final Value<bool> use24HourClock;
  final Value<bool> keepScreenAwake;
  final Value<bool> showMemories;
  const SettingsEntriesCompanion({
    this.id = const Value.absent(),
    this.displayMode = const Value.absent(),
    this.templateId = const Value.absent(),
    this.slideIntervalSeconds = const Value.absent(),
    this.use24HourClock = const Value.absent(),
    this.keepScreenAwake = const Value.absent(),
    this.showMemories = const Value.absent(),
  });
  SettingsEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String displayMode,
    this.templateId = const Value.absent(),
    required int slideIntervalSeconds,
    required bool use24HourClock,
    required bool keepScreenAwake,
    this.showMemories = const Value.absent(),
  }) : displayMode = Value(displayMode),
       slideIntervalSeconds = Value(slideIntervalSeconds),
       use24HourClock = Value(use24HourClock),
       keepScreenAwake = Value(keepScreenAwake);
  static Insertable<SettingsEntry> custom({
    Expression<int>? id,
    Expression<String>? displayMode,
    Expression<String>? templateId,
    Expression<int>? slideIntervalSeconds,
    Expression<bool>? use24HourClock,
    Expression<bool>? keepScreenAwake,
    Expression<bool>? showMemories,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayMode != null) 'display_mode': displayMode,
      if (templateId != null) 'template_id': templateId,
      if (slideIntervalSeconds != null)
        'slide_interval_seconds': slideIntervalSeconds,
      if (use24HourClock != null) 'use24_hour_clock': use24HourClock,
      if (keepScreenAwake != null) 'keep_screen_awake': keepScreenAwake,
      if (showMemories != null) 'show_memories': showMemories,
    });
  }

  SettingsEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? displayMode,
    Value<String>? templateId,
    Value<int>? slideIntervalSeconds,
    Value<bool>? use24HourClock,
    Value<bool>? keepScreenAwake,
    Value<bool>? showMemories,
  }) {
    return SettingsEntriesCompanion(
      id: id ?? this.id,
      displayMode: displayMode ?? this.displayMode,
      templateId: templateId ?? this.templateId,
      slideIntervalSeconds: slideIntervalSeconds ?? this.slideIntervalSeconds,
      use24HourClock: use24HourClock ?? this.use24HourClock,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      showMemories: showMemories ?? this.showMemories,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayMode.present) {
      map['display_mode'] = Variable<String>(displayMode.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (slideIntervalSeconds.present) {
      map['slide_interval_seconds'] = Variable<int>(slideIntervalSeconds.value);
    }
    if (use24HourClock.present) {
      map['use24_hour_clock'] = Variable<bool>(use24HourClock.value);
    }
    if (keepScreenAwake.present) {
      map['keep_screen_awake'] = Variable<bool>(keepScreenAwake.value);
    }
    if (showMemories.present) {
      map['show_memories'] = Variable<bool>(showMemories.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsEntriesCompanion(')
          ..write('id: $id, ')
          ..write('displayMode: $displayMode, ')
          ..write('templateId: $templateId, ')
          ..write('slideIntervalSeconds: $slideIntervalSeconds, ')
          ..write('use24HourClock: $use24HourClock, ')
          ..write('keepScreenAwake: $keepScreenAwake, ')
          ..write('showMemories: $showMemories')
          ..write(')'))
        .toString();
  }
}

class $FailedEventDraftEntriesTable extends FailedEventDraftEntries
    with TableInfo<$FailedEventDraftEntriesTable, FailedEventDraftEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FailedEventDraftEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<DateTime> endsAt = GeneratedColumn<DateTime>(
    'ends_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calendarIdMeta = const VerificationMeta(
    'calendarId',
  );
  @override
  late final GeneratedColumn<String> calendarId = GeneratedColumn<String>(
    'calendar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failureReasonMeta = const VerificationMeta(
    'failureReason',
  );
  @override
  late final GeneratedColumn<String> failureReason = GeneratedColumn<String>(
    'failure_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    startsAt,
    endsAt,
    calendarId,
    note,
    failureReason,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'failed_event_draft_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FailedEventDraftEntry> instance, {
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
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endsAtMeta);
    }
    if (data.containsKey('calendar_id')) {
      context.handle(
        _calendarIdMeta,
        calendarId.isAcceptableOrUnknown(data['calendar_id']!, _calendarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_calendarIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('failure_reason')) {
      context.handle(
        _failureReasonMeta,
        failureReason.isAcceptableOrUnknown(
          data['failure_reason']!,
          _failureReasonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_failureReasonMeta);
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
  FailedEventDraftEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FailedEventDraftEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      )!,
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ends_at'],
      )!,
      calendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      failureReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure_reason'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FailedEventDraftEntriesTable createAlias(String alias) {
    return $FailedEventDraftEntriesTable(attachedDatabase, alias);
  }
}

class FailedEventDraftEntry extends DataClass
    implements Insertable<FailedEventDraftEntry> {
  final int id;
  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final String calendarId;
  final String? note;
  final String failureReason;
  final DateTime createdAt;
  const FailedEventDraftEntry({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.calendarId,
    this.note,
    required this.failureReason,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['starts_at'] = Variable<DateTime>(startsAt);
    map['ends_at'] = Variable<DateTime>(endsAt);
    map['calendar_id'] = Variable<String>(calendarId);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['failure_reason'] = Variable<String>(failureReason);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FailedEventDraftEntriesCompanion toCompanion(bool nullToAbsent) {
    return FailedEventDraftEntriesCompanion(
      id: Value(id),
      title: Value(title),
      startsAt: Value(startsAt),
      endsAt: Value(endsAt),
      calendarId: Value(calendarId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      failureReason: Value(failureReason),
      createdAt: Value(createdAt),
    );
  }

  factory FailedEventDraftEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FailedEventDraftEntry(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      startsAt: serializer.fromJson<DateTime>(json['startsAt']),
      endsAt: serializer.fromJson<DateTime>(json['endsAt']),
      calendarId: serializer.fromJson<String>(json['calendarId']),
      note: serializer.fromJson<String?>(json['note']),
      failureReason: serializer.fromJson<String>(json['failureReason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'startsAt': serializer.toJson<DateTime>(startsAt),
      'endsAt': serializer.toJson<DateTime>(endsAt),
      'calendarId': serializer.toJson<String>(calendarId),
      'note': serializer.toJson<String?>(note),
      'failureReason': serializer.toJson<String>(failureReason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FailedEventDraftEntry copyWith({
    int? id,
    String? title,
    DateTime? startsAt,
    DateTime? endsAt,
    String? calendarId,
    Value<String?> note = const Value.absent(),
    String? failureReason,
    DateTime? createdAt,
  }) => FailedEventDraftEntry(
    id: id ?? this.id,
    title: title ?? this.title,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt ?? this.endsAt,
    calendarId: calendarId ?? this.calendarId,
    note: note.present ? note.value : this.note,
    failureReason: failureReason ?? this.failureReason,
    createdAt: createdAt ?? this.createdAt,
  );
  FailedEventDraftEntry copyWithCompanion(
    FailedEventDraftEntriesCompanion data,
  ) {
    return FailedEventDraftEntry(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      calendarId: data.calendarId.present
          ? data.calendarId.value
          : this.calendarId,
      note: data.note.present ? data.note.value : this.note,
      failureReason: data.failureReason.present
          ? data.failureReason.value
          : this.failureReason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FailedEventDraftEntry(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('calendarId: $calendarId, ')
          ..write('note: $note, ')
          ..write('failureReason: $failureReason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    startsAt,
    endsAt,
    calendarId,
    note,
    failureReason,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FailedEventDraftEntry &&
          other.id == this.id &&
          other.title == this.title &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.calendarId == this.calendarId &&
          other.note == this.note &&
          other.failureReason == this.failureReason &&
          other.createdAt == this.createdAt);
}

class FailedEventDraftEntriesCompanion
    extends UpdateCompanion<FailedEventDraftEntry> {
  final Value<int> id;
  final Value<String> title;
  final Value<DateTime> startsAt;
  final Value<DateTime> endsAt;
  final Value<String> calendarId;
  final Value<String?> note;
  final Value<String> failureReason;
  final Value<DateTime> createdAt;
  const FailedEventDraftEntriesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.calendarId = const Value.absent(),
    this.note = const Value.absent(),
    this.failureReason = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FailedEventDraftEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required DateTime startsAt,
    required DateTime endsAt,
    required String calendarId,
    this.note = const Value.absent(),
    required String failureReason,
    required DateTime createdAt,
  }) : title = Value(title),
       startsAt = Value(startsAt),
       endsAt = Value(endsAt),
       calendarId = Value(calendarId),
       failureReason = Value(failureReason),
       createdAt = Value(createdAt);
  static Insertable<FailedEventDraftEntry> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<DateTime>? startsAt,
    Expression<DateTime>? endsAt,
    Expression<String>? calendarId,
    Expression<String>? note,
    Expression<String>? failureReason,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (calendarId != null) 'calendar_id': calendarId,
      if (note != null) 'note': note,
      if (failureReason != null) 'failure_reason': failureReason,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FailedEventDraftEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<DateTime>? startsAt,
    Value<DateTime>? endsAt,
    Value<String>? calendarId,
    Value<String?>? note,
    Value<String>? failureReason,
    Value<DateTime>? createdAt,
  }) {
    return FailedEventDraftEntriesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      calendarId: calendarId ?? this.calendarId,
      note: note ?? this.note,
      failureReason: failureReason ?? this.failureReason,
      createdAt: createdAt ?? this.createdAt,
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
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<DateTime>(endsAt.value);
    }
    if (calendarId.present) {
      map['calendar_id'] = Variable<String>(calendarId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (failureReason.present) {
      map['failure_reason'] = Variable<String>(failureReason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FailedEventDraftEntriesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('calendarId: $calendarId, ')
          ..write('note: $note, ')
          ..write('failureReason: $failureReason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $EventCacheEntriesTable eventCacheEntries =
      $EventCacheEntriesTable(this);
  late final $SelectedAlbumEntriesTable selectedAlbumEntries =
      $SelectedAlbumEntriesTable(this);
  late final $SelectedAssetEntriesTable selectedAssetEntries =
      $SelectedAssetEntriesTable(this);
  late final $SettingsEntriesTable settingsEntries = $SettingsEntriesTable(
    this,
  );
  late final $FailedEventDraftEntriesTable failedEventDraftEntries =
      $FailedEventDraftEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    eventCacheEntries,
    selectedAlbumEntries,
    selectedAssetEntries,
    settingsEntries,
    failedEventDraftEntries,
  ];
}

typedef $$EventCacheEntriesTableCreateCompanionBuilder =
    EventCacheEntriesCompanion Function({
      required String id,
      required String title,
      required DateTime startsAt,
      required DateTime endsAt,
      required String calendarId,
      Value<String?> colorHex,
      Value<bool> isAllDay,
      Value<bool> isPending,
      required DateTime syncedAt,
      Value<int> rowid,
    });
typedef $$EventCacheEntriesTableUpdateCompanionBuilder =
    EventCacheEntriesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<DateTime> startsAt,
      Value<DateTime> endsAt,
      Value<String> calendarId,
      Value<String?> colorHex,
      Value<bool> isAllDay,
      Value<bool> isPending,
      Value<DateTime> syncedAt,
      Value<int> rowid,
    });

class $$EventCacheEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EventCacheEntriesTable> {
  $$EventCacheEntriesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPending => $composableBuilder(
    column: $table.isPending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventCacheEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EventCacheEntriesTable> {
  $$EventCacheEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPending => $composableBuilder(
    column: $table.isPending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventCacheEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventCacheEntriesTable> {
  $$EventCacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<bool> get isAllDay =>
      $composableBuilder(column: $table.isAllDay, builder: (column) => column);

  GeneratedColumn<bool> get isPending =>
      $composableBuilder(column: $table.isPending, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$EventCacheEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventCacheEntriesTable,
          EventCacheEntry,
          $$EventCacheEntriesTableFilterComposer,
          $$EventCacheEntriesTableOrderingComposer,
          $$EventCacheEntriesTableAnnotationComposer,
          $$EventCacheEntriesTableCreateCompanionBuilder,
          $$EventCacheEntriesTableUpdateCompanionBuilder,
          (
            EventCacheEntry,
            BaseReferences<
              _$AppDatabase,
              $EventCacheEntriesTable,
              EventCacheEntry
            >,
          ),
          EventCacheEntry,
          PrefetchHooks Function()
        > {
  $$EventCacheEntriesTableTableManager(
    _$AppDatabase db,
    $EventCacheEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventCacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventCacheEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventCacheEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> startsAt = const Value.absent(),
                Value<DateTime> endsAt = const Value.absent(),
                Value<String> calendarId = const Value.absent(),
                Value<String?> colorHex = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<bool> isPending = const Value.absent(),
                Value<DateTime> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventCacheEntriesCompanion(
                id: id,
                title: title,
                startsAt: startsAt,
                endsAt: endsAt,
                calendarId: calendarId,
                colorHex: colorHex,
                isAllDay: isAllDay,
                isPending: isPending,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required DateTime startsAt,
                required DateTime endsAt,
                required String calendarId,
                Value<String?> colorHex = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<bool> isPending = const Value.absent(),
                required DateTime syncedAt,
                Value<int> rowid = const Value.absent(),
              }) => EventCacheEntriesCompanion.insert(
                id: id,
                title: title,
                startsAt: startsAt,
                endsAt: endsAt,
                calendarId: calendarId,
                colorHex: colorHex,
                isAllDay: isAllDay,
                isPending: isPending,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventCacheEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventCacheEntriesTable,
      EventCacheEntry,
      $$EventCacheEntriesTableFilterComposer,
      $$EventCacheEntriesTableOrderingComposer,
      $$EventCacheEntriesTableAnnotationComposer,
      $$EventCacheEntriesTableCreateCompanionBuilder,
      $$EventCacheEntriesTableUpdateCompanionBuilder,
      (
        EventCacheEntry,
        BaseReferences<_$AppDatabase, $EventCacheEntriesTable, EventCacheEntry>,
      ),
      EventCacheEntry,
      PrefetchHooks Function()
    >;
typedef $$SelectedAlbumEntriesTableCreateCompanionBuilder =
    SelectedAlbumEntriesCompanion Function({
      required String id,
      required String name,
      required DateTime selectedAt,
      Value<int> rowid,
    });
typedef $$SelectedAlbumEntriesTableUpdateCompanionBuilder =
    SelectedAlbumEntriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> selectedAt,
      Value<int> rowid,
    });

class $$SelectedAlbumEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SelectedAlbumEntriesTable> {
  $$SelectedAlbumEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SelectedAlbumEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SelectedAlbumEntriesTable> {
  $$SelectedAlbumEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SelectedAlbumEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SelectedAlbumEntriesTable> {
  $$SelectedAlbumEntriesTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => column,
  );
}

class $$SelectedAlbumEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SelectedAlbumEntriesTable,
          SelectedAlbumEntry,
          $$SelectedAlbumEntriesTableFilterComposer,
          $$SelectedAlbumEntriesTableOrderingComposer,
          $$SelectedAlbumEntriesTableAnnotationComposer,
          $$SelectedAlbumEntriesTableCreateCompanionBuilder,
          $$SelectedAlbumEntriesTableUpdateCompanionBuilder,
          (
            SelectedAlbumEntry,
            BaseReferences<
              _$AppDatabase,
              $SelectedAlbumEntriesTable,
              SelectedAlbumEntry
            >,
          ),
          SelectedAlbumEntry,
          PrefetchHooks Function()
        > {
  $$SelectedAlbumEntriesTableTableManager(
    _$AppDatabase db,
    $SelectedAlbumEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SelectedAlbumEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SelectedAlbumEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SelectedAlbumEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> selectedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SelectedAlbumEntriesCompanion(
                id: id,
                name: name,
                selectedAt: selectedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime selectedAt,
                Value<int> rowid = const Value.absent(),
              }) => SelectedAlbumEntriesCompanion.insert(
                id: id,
                name: name,
                selectedAt: selectedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SelectedAlbumEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SelectedAlbumEntriesTable,
      SelectedAlbumEntry,
      $$SelectedAlbumEntriesTableFilterComposer,
      $$SelectedAlbumEntriesTableOrderingComposer,
      $$SelectedAlbumEntriesTableAnnotationComposer,
      $$SelectedAlbumEntriesTableCreateCompanionBuilder,
      $$SelectedAlbumEntriesTableUpdateCompanionBuilder,
      (
        SelectedAlbumEntry,
        BaseReferences<
          _$AppDatabase,
          $SelectedAlbumEntriesTable,
          SelectedAlbumEntry
        >,
      ),
      SelectedAlbumEntry,
      PrefetchHooks Function()
    >;
typedef $$SelectedAssetEntriesTableCreateCompanionBuilder =
    SelectedAssetEntriesCompanion Function({
      required String id,
      required int sortOrder,
      required DateTime selectedAt,
      Value<int> rowid,
    });
typedef $$SelectedAssetEntriesTableUpdateCompanionBuilder =
    SelectedAssetEntriesCompanion Function({
      Value<String> id,
      Value<int> sortOrder,
      Value<DateTime> selectedAt,
      Value<int> rowid,
    });

class $$SelectedAssetEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SelectedAssetEntriesTable> {
  $$SelectedAssetEntriesTableFilterComposer({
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

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SelectedAssetEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SelectedAssetEntriesTable> {
  $$SelectedAssetEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SelectedAssetEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SelectedAssetEntriesTable> {
  $$SelectedAssetEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => column,
  );
}

class $$SelectedAssetEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SelectedAssetEntriesTable,
          SelectedAssetEntry,
          $$SelectedAssetEntriesTableFilterComposer,
          $$SelectedAssetEntriesTableOrderingComposer,
          $$SelectedAssetEntriesTableAnnotationComposer,
          $$SelectedAssetEntriesTableCreateCompanionBuilder,
          $$SelectedAssetEntriesTableUpdateCompanionBuilder,
          (
            SelectedAssetEntry,
            BaseReferences<
              _$AppDatabase,
              $SelectedAssetEntriesTable,
              SelectedAssetEntry
            >,
          ),
          SelectedAssetEntry,
          PrefetchHooks Function()
        > {
  $$SelectedAssetEntriesTableTableManager(
    _$AppDatabase db,
    $SelectedAssetEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SelectedAssetEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SelectedAssetEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SelectedAssetEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> selectedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SelectedAssetEntriesCompanion(
                id: id,
                sortOrder: sortOrder,
                selectedAt: selectedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int sortOrder,
                required DateTime selectedAt,
                Value<int> rowid = const Value.absent(),
              }) => SelectedAssetEntriesCompanion.insert(
                id: id,
                sortOrder: sortOrder,
                selectedAt: selectedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SelectedAssetEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SelectedAssetEntriesTable,
      SelectedAssetEntry,
      $$SelectedAssetEntriesTableFilterComposer,
      $$SelectedAssetEntriesTableOrderingComposer,
      $$SelectedAssetEntriesTableAnnotationComposer,
      $$SelectedAssetEntriesTableCreateCompanionBuilder,
      $$SelectedAssetEntriesTableUpdateCompanionBuilder,
      (
        SelectedAssetEntry,
        BaseReferences<
          _$AppDatabase,
          $SelectedAssetEntriesTable,
          SelectedAssetEntry
        >,
      ),
      SelectedAssetEntry,
      PrefetchHooks Function()
    >;
typedef $$SettingsEntriesTableCreateCompanionBuilder =
    SettingsEntriesCompanion Function({
      Value<int> id,
      required String displayMode,
      Value<String> templateId,
      required int slideIntervalSeconds,
      required bool use24HourClock,
      required bool keepScreenAwake,
      Value<bool> showMemories,
    });
typedef $$SettingsEntriesTableUpdateCompanionBuilder =
    SettingsEntriesCompanion Function({
      Value<int> id,
      Value<String> displayMode,
      Value<String> templateId,
      Value<int> slideIntervalSeconds,
      Value<bool> use24HourClock,
      Value<bool> keepScreenAwake,
      Value<bool> showMemories,
    });

class $$SettingsEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableFilterComposer({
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

  ColumnFilters<String> get displayMode => $composableBuilder(
    column: $table.displayMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slideIntervalSeconds => $composableBuilder(
    column: $table.slideIntervalSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get use24HourClock => $composableBuilder(
    column: $table.use24HourClock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keepScreenAwake => $composableBuilder(
    column: $table.keepScreenAwake,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showMemories => $composableBuilder(
    column: $table.showMemories,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get displayMode => $composableBuilder(
    column: $table.displayMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slideIntervalSeconds => $composableBuilder(
    column: $table.slideIntervalSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get use24HourClock => $composableBuilder(
    column: $table.use24HourClock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keepScreenAwake => $composableBuilder(
    column: $table.keepScreenAwake,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showMemories => $composableBuilder(
    column: $table.showMemories,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayMode => $composableBuilder(
    column: $table.displayMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get slideIntervalSeconds => $composableBuilder(
    column: $table.slideIntervalSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get use24HourClock => $composableBuilder(
    column: $table.use24HourClock,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get keepScreenAwake => $composableBuilder(
    column: $table.keepScreenAwake,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showMemories => $composableBuilder(
    column: $table.showMemories,
    builder: (column) => column,
  );
}

class $$SettingsEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsEntriesTable,
          SettingsEntry,
          $$SettingsEntriesTableFilterComposer,
          $$SettingsEntriesTableOrderingComposer,
          $$SettingsEntriesTableAnnotationComposer,
          $$SettingsEntriesTableCreateCompanionBuilder,
          $$SettingsEntriesTableUpdateCompanionBuilder,
          (
            SettingsEntry,
            BaseReferences<_$AppDatabase, $SettingsEntriesTable, SettingsEntry>,
          ),
          SettingsEntry,
          PrefetchHooks Function()
        > {
  $$SettingsEntriesTableTableManager(
    _$AppDatabase db,
    $SettingsEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> displayMode = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<int> slideIntervalSeconds = const Value.absent(),
                Value<bool> use24HourClock = const Value.absent(),
                Value<bool> keepScreenAwake = const Value.absent(),
                Value<bool> showMemories = const Value.absent(),
              }) => SettingsEntriesCompanion(
                id: id,
                displayMode: displayMode,
                templateId: templateId,
                slideIntervalSeconds: slideIntervalSeconds,
                use24HourClock: use24HourClock,
                keepScreenAwake: keepScreenAwake,
                showMemories: showMemories,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String displayMode,
                Value<String> templateId = const Value.absent(),
                required int slideIntervalSeconds,
                required bool use24HourClock,
                required bool keepScreenAwake,
                Value<bool> showMemories = const Value.absent(),
              }) => SettingsEntriesCompanion.insert(
                id: id,
                displayMode: displayMode,
                templateId: templateId,
                slideIntervalSeconds: slideIntervalSeconds,
                use24HourClock: use24HourClock,
                keepScreenAwake: keepScreenAwake,
                showMemories: showMemories,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsEntriesTable,
      SettingsEntry,
      $$SettingsEntriesTableFilterComposer,
      $$SettingsEntriesTableOrderingComposer,
      $$SettingsEntriesTableAnnotationComposer,
      $$SettingsEntriesTableCreateCompanionBuilder,
      $$SettingsEntriesTableUpdateCompanionBuilder,
      (
        SettingsEntry,
        BaseReferences<_$AppDatabase, $SettingsEntriesTable, SettingsEntry>,
      ),
      SettingsEntry,
      PrefetchHooks Function()
    >;
typedef $$FailedEventDraftEntriesTableCreateCompanionBuilder =
    FailedEventDraftEntriesCompanion Function({
      Value<int> id,
      required String title,
      required DateTime startsAt,
      required DateTime endsAt,
      required String calendarId,
      Value<String?> note,
      required String failureReason,
      required DateTime createdAt,
    });
typedef $$FailedEventDraftEntriesTableUpdateCompanionBuilder =
    FailedEventDraftEntriesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<DateTime> startsAt,
      Value<DateTime> endsAt,
      Value<String> calendarId,
      Value<String?> note,
      Value<String> failureReason,
      Value<DateTime> createdAt,
    });

class $$FailedEventDraftEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FailedEventDraftEntriesTable> {
  $$FailedEventDraftEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FailedEventDraftEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FailedEventDraftEntriesTable> {
  $$FailedEventDraftEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FailedEventDraftEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FailedEventDraftEntriesTable> {
  $$FailedEventDraftEntriesTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FailedEventDraftEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FailedEventDraftEntriesTable,
          FailedEventDraftEntry,
          $$FailedEventDraftEntriesTableFilterComposer,
          $$FailedEventDraftEntriesTableOrderingComposer,
          $$FailedEventDraftEntriesTableAnnotationComposer,
          $$FailedEventDraftEntriesTableCreateCompanionBuilder,
          $$FailedEventDraftEntriesTableUpdateCompanionBuilder,
          (
            FailedEventDraftEntry,
            BaseReferences<
              _$AppDatabase,
              $FailedEventDraftEntriesTable,
              FailedEventDraftEntry
            >,
          ),
          FailedEventDraftEntry,
          PrefetchHooks Function()
        > {
  $$FailedEventDraftEntriesTableTableManager(
    _$AppDatabase db,
    $FailedEventDraftEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FailedEventDraftEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$FailedEventDraftEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FailedEventDraftEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> startsAt = const Value.absent(),
                Value<DateTime> endsAt = const Value.absent(),
                Value<String> calendarId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> failureReason = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FailedEventDraftEntriesCompanion(
                id: id,
                title: title,
                startsAt: startsAt,
                endsAt: endsAt,
                calendarId: calendarId,
                note: note,
                failureReason: failureReason,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required DateTime startsAt,
                required DateTime endsAt,
                required String calendarId,
                Value<String?> note = const Value.absent(),
                required String failureReason,
                required DateTime createdAt,
              }) => FailedEventDraftEntriesCompanion.insert(
                id: id,
                title: title,
                startsAt: startsAt,
                endsAt: endsAt,
                calendarId: calendarId,
                note: note,
                failureReason: failureReason,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FailedEventDraftEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FailedEventDraftEntriesTable,
      FailedEventDraftEntry,
      $$FailedEventDraftEntriesTableFilterComposer,
      $$FailedEventDraftEntriesTableOrderingComposer,
      $$FailedEventDraftEntriesTableAnnotationComposer,
      $$FailedEventDraftEntriesTableCreateCompanionBuilder,
      $$FailedEventDraftEntriesTableUpdateCompanionBuilder,
      (
        FailedEventDraftEntry,
        BaseReferences<
          _$AppDatabase,
          $FailedEventDraftEntriesTable,
          FailedEventDraftEntry
        >,
      ),
      FailedEventDraftEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$EventCacheEntriesTableTableManager get eventCacheEntries =>
      $$EventCacheEntriesTableTableManager(_db, _db.eventCacheEntries);
  $$SelectedAlbumEntriesTableTableManager get selectedAlbumEntries =>
      $$SelectedAlbumEntriesTableTableManager(_db, _db.selectedAlbumEntries);
  $$SelectedAssetEntriesTableTableManager get selectedAssetEntries =>
      $$SelectedAssetEntriesTableTableManager(_db, _db.selectedAssetEntries);
  $$SettingsEntriesTableTableManager get settingsEntries =>
      $$SettingsEntriesTableTableManager(_db, _db.settingsEntries);
  $$FailedEventDraftEntriesTableTableManager get failedEventDraftEntries =>
      $$FailedEventDraftEntriesTableTableManager(
        _db,
        _db.failedEventDraftEntries,
      );
}
