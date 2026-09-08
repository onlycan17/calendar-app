import 'dart:async';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as calendar;

import '../../../core/google_oauth.dart';
import '../../../data/app_database.dart';
import '../../../data/database_provider.dart';
import '../domain/calendar_models.dart';

const List<String> calendarScopes = <String>[
  calendar.CalendarApi.calendarEventsScope,
];

final StreamProvider<List<CalendarEventSnapshot>> calendarEventsProvider =
    StreamProvider<List<CalendarEventSnapshot>>((ref) {
      final now = DateTime.now();
      final from = DateTime(
        now.year,
        now.month,
        1,
      ).subtract(const Duration(days: 7));
      final to = DateTime(
        now.year,
        now.month + 1,
        1,
      ).add(const Duration(days: 7));
      return ref.watch(appDatabaseProvider).watchEvents(from, to);
    });

final StateNotifierProvider<CalendarSyncController, CalendarSyncState>
calendarSyncControllerProvider =
    StateNotifierProvider<CalendarSyncController, CalendarSyncState>((ref) {
      return CalendarSyncController(ref.watch(appDatabaseProvider))
        ..initialize();
    });

class CalendarSyncState {
  const CalendarSyncState({
    this.user,
    this.isInitializing = false,
    this.isSyncing = false,
    this.isCreating = false,
    this.hasCalendarAuthorization = false,
    this.message,
  });

  final GoogleSignInAccount? user;
  final bool isInitializing;
  final bool isSyncing;
  final bool isCreating;
  final bool hasCalendarAuthorization;
  final String? message;

  bool get isSignedIn => user != null;

  CalendarSyncState copyWith({
    GoogleSignInAccount? user,
    bool clearUser = false,
    bool? isInitializing,
    bool? isSyncing,
    bool? isCreating,
    bool? hasCalendarAuthorization,
    String? message,
  }) {
    return CalendarSyncState(
      user: clearUser ? null : user ?? this.user,
      isInitializing: isInitializing ?? this.isInitializing,
      isSyncing: isSyncing ?? this.isSyncing,
      isCreating: isCreating ?? this.isCreating,
      hasCalendarAuthorization:
          hasCalendarAuthorization ?? this.hasCalendarAuthorization,
      message: message,
    );
  }
}

class CalendarSyncController extends StateNotifier<CalendarSyncState> {
  CalendarSyncController(this._database) : super(const CalendarSyncState());

  final AppDatabase _database;
  final GoogleSignIn _signIn = GoogleSignIn.instance;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _authSubscription;
  GoogleSignInClientAuthorization? _authorization;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    _initialized = true;
    state = state.copyWith(isInitializing: true);
    try {
      // Android requires the web OAuth client id as serverClientId.
      await _signIn.initialize(serverClientId: googleServerClientId);
      _authSubscription = _signIn.authenticationEvents.listen(
        _handleAuthEvent,
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('Google sign-in event error: $error');
          state = state.copyWith(
            isInitializing: false,
            message: 'Google 로그인 상태를 확인하지 못했습니다.',
          );
        },
      );
      await _signIn.attemptLightweightAuthentication();
      state = state.copyWith(isInitializing: false);
    } catch (error) {
      state = state.copyWith(
        isInitializing: false,
        message: 'Google 로그인 초기화가 필요합니다: $error',
      );
    }
  }

  Future<void> signIn() async {
    state = state.copyWith(isInitializing: true, message: null);
    try {
      final account = await _signIn.authenticate(scopeHint: calendarScopes);
      await _setUser(account);
    } catch (error) {
      debugPrint('Google sign-in failed: $error');
      state = state.copyWith(
        isInitializing: false,
        message: '로그인이 취소되었거나 실패했습니다.',
      );
    }
  }

  Future<void> signOut() async {
    await _signIn.disconnect();
    _authorization = null;
    state = state.copyWith(clearUser: true, hasCalendarAuthorization: false);
  }

  Future<void> requestCalendarAuthorization() async {
    final user = state.user;
    if (user == null) {
      await signIn();
      return;
    }
    try {
      _authorization = await user.authorizationClient.authorizeScopes(
        calendarScopes,
      );
      state = state.copyWith(hasCalendarAuthorization: true, message: null);
      await syncEvents();
    } catch (error) {
      debugPrint('Google calendar scope authorization failed: $error');
      state = state.copyWith(
        hasCalendarAuthorization: false,
        message: '일정 접근 권한이 필요합니다.',
      );
    }
  }

  Future<void> syncEvents() async {
    state = state.copyWith(isSyncing: true, message: null);
    try {
      final api = await _calendarApi();
      final now = DateTime.now();
      final response = await api.events.list(
        'primary',
        maxResults: 80,
        singleEvents: true,
        orderBy: 'startTime',
        timeMin: DateTime(
          now.year,
          now.month,
          1,
        ).subtract(const Duration(days: 7)),
        timeMax: DateTime(
          now.year,
          now.month + 1,
          1,
        ).add(const Duration(days: 7)),
      );
      final events = (response.items ?? <calendar.Event>[])
          .where((event) => event.status != 'cancelled')
          .map(_mapEvent)
          .whereType<CalendarEventSnapshot>()
          .toList(growable: false);
      await _database.replaceSyncedEvents(events);
      state = state.copyWith(isSyncing: false, message: 'Google 일정 동기화 완료');
    } catch (error) {
      debugPrint('Google calendar sync failed: $error');
      state = state.copyWith(isSyncing: false, message: '오프라인 캐시를 표시 중입니다.');
    }
  }

  /// Returns true when the draft reached Google Calendar successfully.
  Future<bool> createEvent(CreateCalendarEventDraft draft) async {
    if (!draft.isValid) {
      state = state.copyWith(message: '제목과 종료 시간을 확인해주세요.');
      return false;
    }
    state = state.copyWith(isCreating: true, message: null);
    try {
      await _insertDraftRemotely(draft);
      await syncEvents();
      state = state.copyWith(isCreating: false, message: '일정이 추가되었습니다.');
      return true;
    } catch (error) {
      debugPrint('Google event creation failed: $error');
      await _database.cachePendingDraft(draft);
      await _database.rememberFailedDraft(draft, error);
      state = state.copyWith(
        isCreating: false,
        message: '추가에 실패해 임시 일정으로 보관했습니다.',
      );
      return false;
    }
  }

  Future<void> _insertDraftRemotely(CreateCalendarEventDraft draft) async {
    final api = await _calendarApi();
    await api.events.insert(
      calendar.Event(
        summary: draft.title.trim(),
        description: draft.note?.trim().isEmpty == true ? null : draft.note,
        start: calendar.EventDateTime(dateTime: draft.startsAt),
        end: calendar.EventDateTime(dateTime: draft.endsAt),
      ),
      draft.calendarId,
      sendUpdates: 'none',
    );
  }

  /// Resends a locally cached pending event. On success the pending cache
  /// entry and its failure record are removed; on failure they are kept
  /// (no duplicate pending rows are created).
  Future<void> retryPendingEvent(CalendarEventSnapshot event) async {
    final CreateCalendarEventDraft draft = CreateCalendarEventDraft(
      title: event.title,
      startsAt: event.startsAt,
      endsAt: event.endsAt,
      calendarId: event.calendarId,
    );
    if (!draft.isValid) {
      state = state.copyWith(message: '제목과 종료 시간을 확인해주세요.');
      return;
    }
    state = state.copyWith(isCreating: true, message: null);
    try {
      await _insertDraftRemotely(draft);
      await _database.deleteEventCacheEntry(event.id);
      await _database.deleteFailedDrafts(draft);
      await syncEvents();
      state = state.copyWith(
        isCreating: false,
        message: '임시 일정을 Google 캘린더에 보냈습니다.',
      );
    } catch (error) {
      debugPrint('Pending event retry failed: $error');
      state = state.copyWith(
        isCreating: false,
        message: '아직 보낼 수 없습니다. 임시 일정을 유지합니다.',
      );
    }
  }

  /// Updates a synced Google event in place. The original description is
  /// fetched first so an omitted note does not wipe it.
  Future<void> updateEvent(
    CalendarEventSnapshot original,
    CreateCalendarEventDraft draft,
  ) async {
    if (!draft.isValid) {
      state = state.copyWith(message: '제목과 종료 시간을 확인해주세요.');
      return;
    }
    state = state.copyWith(isCreating: true, message: null);
    try {
      final api = await _calendarApi();
      final calendar.Event existing = await api.events.get(
        draft.calendarId,
        original.id,
      );
      await api.events.update(
        calendar.Event(
          summary: draft.title.trim(),
          description: draft.note ?? existing.description,
          start: calendar.EventDateTime(dateTime: draft.startsAt),
          end: calendar.EventDateTime(dateTime: draft.endsAt),
        ),
        draft.calendarId,
        original.id,
        sendUpdates: 'none',
      );
      await syncEvents();
      state = state.copyWith(isCreating: false, message: '일정이 수정되었습니다.');
    } catch (error) {
      debugPrint('Google event update failed: $error');
      state = state.copyWith(
        isCreating: false,
        message: '일정 수정에 실패했습니다. 연결 상태를 확인해주세요.',
      );
    }
  }

  /// Deletes a synced Google event, or just the local row for pending ones.
  Future<void> deleteEvent(CalendarEventSnapshot event) async {
    if (event.isPending) {
      await _database.deleteEventCacheEntry(event.id);
      state = state.copyWith(message: '임시 일정을 삭제했습니다.');
      return;
    }
    state = state.copyWith(isCreating: true, message: null);
    try {
      final api = await _calendarApi();
      await api.events.delete(event.calendarId, event.id, sendUpdates: 'none');
      await syncEvents();
      state = state.copyWith(isCreating: false, message: '일정이 삭제되었습니다.');
    } catch (error) {
      debugPrint('Google event deletion failed: $error');
      state = state.copyWith(
        isCreating: false,
        message: '일정 삭제에 실패했습니다. 연결 상태를 확인해주세요.',
      );
    }
  }

  Future<calendar.CalendarApi> _calendarApi() async {
    final user = state.user;
    if (user == null) {
      throw StateError('Google account is not signed in.');
    }
    _authorization ??= await user.authorizationClient.authorizationForScopes(
      calendarScopes,
    );
    _authorization ??= await user.authorizationClient.authorizeScopes(
      calendarScopes,
    );
    final client = _authorization!.authClient(scopes: calendarScopes);
    return calendar.CalendarApi(client);
  }

  Future<void> _handleAuthEvent(GoogleSignInAuthenticationEvent event) async {
    switch (event) {
      case GoogleSignInAuthenticationEventSignIn():
        await _setUser(event.user);
      case GoogleSignInAuthenticationEventSignOut():
        _authorization = null;
        state = state.copyWith(
          clearUser: true,
          isInitializing: false,
          hasCalendarAuthorization: false,
        );
    }
  }

  Future<void> _setUser(GoogleSignInAccount account) async {
    _authorization = await account.authorizationClient.authorizationForScopes(
      calendarScopes,
    );
    state = state.copyWith(
      user: account,
      isInitializing: false,
      hasCalendarAuthorization: _authorization != null,
      message: null,
    );
    if (_authorization != null) {
      unawaited(syncEvents());
    }
  }

  CalendarEventSnapshot? _mapEvent(calendar.Event event) {
    final start = event.start?.dateTime ?? event.start?.date;
    final end = event.end?.dateTime ?? event.end?.date;
    if (start == null || end == null) {
      return null;
    }
    return CalendarEventSnapshot(
      id: event.id ?? event.iCalUID ?? '${event.summary}-$start',
      title: event.summary?.trim().isNotEmpty == true
          ? event.summary!
          : '제목 없음',
      startsAt: start.toLocal(),
      endsAt: end.toLocal(),
      calendarId: 'primary',
      colorHex: event.colorId == null ? null : '#8FE3CF',
      isAllDay: event.start?.date != null,
    );
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    super.dispose();
  }
}
