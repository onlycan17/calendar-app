import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../features/ambient_display/domain/ambient_settings.dart';
import '../features/ambient_display/domain/display_mode.dart';
import '../features/calendar_sync/domain/calendar_models.dart';
import '../features/media_library/domain/media_models.dart';
import '../features/templates/domain/calendar_template.dart';

part 'app_database.g.dart';

class EventCacheEntries extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  DateTimeColumn get startsAt => dateTime()();
  DateTimeColumn get endsAt => dateTime()();
  TextColumn get calendarId => text()();
  TextColumn get colorHex => text().nullable()();
  BoolColumn get isAllDay => boolean().withDefault(const Constant(false))();
  BoolColumn get isPending => boolean().withDefault(const Constant(false))();
  DateTimeColumn get syncedAt => dateTime()();

  @override
  Set<Column<Object>>? get primaryKey => <Column<Object>>{id};
}

class SelectedAlbumEntries extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get selectedAt => dateTime()();

  @override
  Set<Column<Object>>? get primaryKey => <Column<Object>>{id};
}

class SelectedAssetEntries extends Table {
  TextColumn get id => text()();
  IntColumn get sortOrder => integer()();
  DateTimeColumn get selectedAt => dateTime()();

  @override
  Set<Column<Object>>? get primaryKey => <Column<Object>>{id};
}

class SettingsEntries extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get displayMode => text()();
  TextColumn get templateId =>
      text().withDefault(const Constant('photoFrame'))();
  IntColumn get slideIntervalSeconds => integer()();
  BoolColumn get use24HourClock => boolean()();
  BoolColumn get keepScreenAwake => boolean()();
  BoolColumn get showMemories => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>>? get primaryKey => <Column<Object>>{id};
}

class FailedEventDraftEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  DateTimeColumn get startsAt => dateTime()();
  DateTimeColumn get endsAt => dateTime()();
  TextColumn get calendarId => text()();
  TextColumn get note => text().nullable()();
  TextColumn get failureReason => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(
  tables: <Type>[
    EventCacheEntries,
    SelectedAlbumEntries,
    SelectedAssetEntries,
    SettingsEntries,
    FailedEventDraftEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'living_calendar'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(selectedAssetEntries);
      }
      if (from < 3) {
        await migrator.addColumn(settingsEntries, settingsEntries.templateId);
      }
      if (from < 4) {
        await migrator.addColumn(settingsEntries, settingsEntries.showMemories);
      }
    },
  );

  Stream<List<CalendarEventSnapshot>> watchEvents(DateTime from, DateTime to) {
    final query = select(eventCacheEntries)
      ..where((event) => event.endsAt.isBiggerOrEqualValue(from))
      ..where((event) => event.startsAt.isSmallerOrEqualValue(to))
      ..orderBy(<OrderingTerm Function($EventCacheEntriesTable)>[
        (event) => OrderingTerm.asc(event.startsAt),
      ]);

    return query.watch().map(
      (rows) => rows
          .map(
            (row) => CalendarEventSnapshot(
              id: row.id,
              title: row.title,
              startsAt: row.startsAt,
              endsAt: row.endsAt,
              calendarId: row.calendarId,
              colorHex: row.colorHex,
              isAllDay: row.isAllDay,
              isPending: row.isPending,
            ),
          )
          .toList(growable: false),
    );
  }

  Future<void> replaceSyncedEvents(List<CalendarEventSnapshot> events) async {
    final now = DateTime.now();
    await batch((batch) {
      batch.deleteWhere(
        eventCacheEntries,
        (event) => event.isPending.equals(false),
      );
      batch.insertAllOnConflictUpdate(
        eventCacheEntries,
        events
            .map((event) {
              return EventCacheEntriesCompanion.insert(
                id: event.id,
                title: event.title,
                startsAt: event.startsAt,
                endsAt: event.endsAt,
                calendarId: event.calendarId,
                colorHex: Value(event.colorHex),
                isAllDay: Value(event.isAllDay),
                isPending: Value(event.isPending),
                syncedAt: now,
              );
            })
            .toList(growable: false),
      );
    });
  }

  Future<void> cachePendingDraft(CreateCalendarEventDraft draft) {
    final id = 'pending-${DateTime.now().microsecondsSinceEpoch}';
    return into(eventCacheEntries).insertOnConflictUpdate(
      EventCacheEntriesCompanion.insert(
        id: id,
        title: draft.title.trim(),
        startsAt: draft.startsAt,
        endsAt: draft.endsAt,
        calendarId: draft.calendarId,
        colorHex: const Value('#8FE3CF'),
        isAllDay: const Value(false),
        isPending: const Value(true),
        syncedAt: DateTime.now(),
      ),
    );
  }

  Future<void> rememberFailedDraft(
    CreateCalendarEventDraft draft,
    Object error,
  ) {
    return into(failedEventDraftEntries).insert(
      FailedEventDraftEntriesCompanion.insert(
        title: draft.title.trim(),
        startsAt: draft.startsAt,
        endsAt: draft.endsAt,
        calendarId: draft.calendarId,
        note: Value(draft.note),
        failureReason: error.toString(),
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteEventCacheEntry(String id) {
    return (delete(
      eventCacheEntries,
    )..where((event) => event.id.equals(id))).go();
  }

  Future<void> deleteFailedDrafts(CreateCalendarEventDraft draft) {
    return (delete(failedEventDraftEntries)..where(
          (row) =>
              row.title.equals(draft.title.trim()) &
              row.startsAt.equals(draft.startsAt) &
              row.endsAt.equals(draft.endsAt),
        ))
        .go();
  }

  Stream<AmbientSettings> watchSettings() {
    return (select(settingsEntries)..limit(1)).watchSingleOrNull().map((row) {
      if (row == null) {
        return const AmbientSettings.defaults();
      }
      return AmbientSettings(
        displayMode: DisplayMode.values.firstWhere(
          (mode) => mode.name == row.displayMode,
          orElse: () => DisplayMode.ambientClock,
        ),
        templateId: CalendarTemplateId.values.firstWhere(
          (templateId) => templateId.name == row.templateId,
          orElse: () => CalendarTemplateId.photoFrame,
        ),
        slideIntervalSeconds: row.slideIntervalSeconds,
        use24HourClock: row.use24HourClock,
        keepScreenAwake: row.keepScreenAwake,
        showMemories: row.showMemories,
      );
    });
  }

  Future<void> saveSettings(AmbientSettings settings) {
    return into(settingsEntries).insertOnConflictUpdate(
      SettingsEntriesCompanion.insert(
        id: const Value(1),
        displayMode: settings.displayMode.name,
        templateId: Value(settings.templateId.name),
        slideIntervalSeconds: settings.slideIntervalSeconds,
        use24HourClock: settings.use24HourClock,
        keepScreenAwake: settings.keepScreenAwake,
        showMemories: Value(settings.showMemories),
      ),
    );
  }

  Stream<SelectedAlbum?> watchSelectedAlbum() {
    return (select(selectedAlbumEntries)..limit(1)).watchSingleOrNull().map(
      (row) => row == null
          ? null
          : SelectedAlbum(
              id: row.id,
              name: row.name,
              selectedAt: row.selectedAt,
            ),
    );
  }

  Future<void> saveSelectedAlbum(SelectedAlbum album) async {
    await delete(selectedAlbumEntries).go();
    await into(selectedAlbumEntries).insert(
      SelectedAlbumEntriesCompanion.insert(
        id: album.id,
        name: album.name,
        selectedAt: album.selectedAt,
      ),
    );
  }

  Future<List<String>> getSelectedAssetIds() async {
    final query = select(selectedAssetEntries)
      ..orderBy(<OrderingTerm Function($SelectedAssetEntriesTable)>[
        (asset) => OrderingTerm.asc(asset.sortOrder),
      ]);
    final rows = await query.get();
    return rows.map((row) => row.id).toList(growable: false);
  }

  Future<void> saveSelectedAssetIds(List<String> assetIds) async {
    await delete(selectedAssetEntries).go();
    await batch((batch) {
      batch.insertAll(
        selectedAssetEntries,
        List<SelectedAssetEntriesCompanion>.generate(assetIds.length, (index) {
          return SelectedAssetEntriesCompanion.insert(
            id: assetIds[index],
            sortOrder: index,
            selectedAt: DateTime.now(),
          );
        }),
      );
    });
  }
}
