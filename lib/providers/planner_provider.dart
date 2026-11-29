import 'package:flutter/foundation.dart';
import '../models/planner_models.dart';
import '../models/user_preferences.dart';
import '../models/user_stats.dart';
import '../models/watchlist_item.dart';
import '../models/scheduled_event.dart';
import '../services/calendar_api_service.dart';
import '../services/supabase_db_service.dart';
import 'package:url_launcher/url_launcher.dart';

class PlannerProvider extends ChangeNotifier {
  final SupabaseDbService service;
  final CalendarApiService calendarService;
  PlannerProvider({SupabaseDbService? service, CalendarApiService? calendarService})
      : service = service ?? SupabaseDbService(),
        calendarService = calendarService ?? CalendarApiService();
  List<ScheduledMovieNight> scheduledNights = [];
  List<WatchLog> watchLogs = [];
  List<MovieReview> reviews = [];
  List<WatchlistItem> watchlist = [];
  List<ScheduledEvent> get events => scheduledNights.map((n) {
    final matchedLogs = watchLogs.where((l) => l.scheduledNightId == n.id).toList();
    final log = matchedLogs.isEmpty ? null : matchedLogs.first;
    final matchedReviews = reviews.where((r) => r.tmdbId == n.tmdbId && (r.watchLogId == null || r.watchLogId == log?.id)).toList();
    final review = matchedReviews.isEmpty ? null : matchedReviews.first;
    return ScheduledEvent(id:n.id,movieId:'${n.tmdbId}',movieTitle:n.title,posterUrl:n.posterPath,scheduledDate:n.startsAt,platform:n.platform ?? '',googleEventId:n.googleEventId,runtime:n.runtimeMinutes ?? 0,genres:log?.genres ?? const [],isReviewed:review != null,rating:review?.rating.toDouble(),note:review?.body,isWatched:n.status=='watched' || log != null,reminderOffsetMinutes:preferences.reminderLeadMinutes);
  }).toList();
  UserPreferences preferences = UserPreferences();
  UserStats stats = UserStats();
  bool loading = false;
  bool isCalendarConnected = false;
  bool calendarBusy = false;
  bool calendarReauthRequired = false;
  String? errorMessage;
  void _recompute() => stats = UserStats.fromData(nights:scheduledNights, logs:watchLogs, reviews:reviews);
  Future<void> loadAll() async {
    loading = true; notifyListeners();
    errorMessage = null;
    try {
      final data = await service.loadPlannerData();
      scheduledNights = (data[0] as List).map((e)=>ScheduledMovieNight.fromJson(e)).toList();
      watchLogs = (data[1] as List).map((e)=>WatchLog.fromJson(e)).toList();
      reviews = (data[2] as List).map((e)=>MovieReview.fromJson(e)).toList();
      watchlist = (data[3] as List).map((e)=>WatchlistItem.fromJson(e)).toList();
      final pref = data[4] as Map<String,dynamic>?;
      preferences = pref == null ? UserPreferences() : UserPreferences.fromJson(pref);
      _recompute();
      try {
        isCalendarConnected = await calendarService.isConnected();
        calendarReauthRequired = false;
      } on CalendarApiException catch (error) {
        isCalendarConnected = false;
        calendarReauthRequired = error.requiresReauthentication;
      } catch (_) {
        // Calendar availability must not prevent the local planner from loading.
      }
    } catch (error) {
      errorMessage = error.toString();
    } finally { loading = false; notifyListeners(); }
  }
  Future<void> load() => loadAll();
  void clear() {
    scheduledNights = [];
    watchLogs = [];
    reviews = [];
    watchlist = [];
    preferences = UserPreferences();
    stats = UserStats();
    loading = false;
    errorMessage = null;
    isCalendarConnected = false;
    calendarBusy = false;
    calendarReauthRequired = false;
    notifyListeners();
  }
  Future<void> connectGoogleCalendar() async {
    calendarBusy = true;
    calendarReauthRequired = false;
    notifyListeners();
    try {
      final url = await calendarService.getAuthUrl();
      final launched = await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication);
      if (!launched) {
        throw const CalendarApiException(
            'Could not open Google authorization in the browser.');
      }
    } on CalendarApiException catch (error) {
      calendarReauthRequired = error.requiresReauthentication;
      rethrow;
    } finally {
      calendarBusy = false;
      notifyListeners();
    }
  }

  Future<void> disconnectGoogleCalendar() async {
    calendarBusy = true;
    notifyListeners();
    try {
      await calendarService.disconnect();
      isCalendarConnected = false;
      calendarReauthRequired = false;
    } on CalendarApiException catch (error) {
      calendarReauthRequired = error.requiresReauthentication;
      rethrow;
    } finally {
      calendarBusy = false;
      notifyListeners();
    }
  }

  Future<void> deleteNight(String id) async {
    ScheduledMovieNight? night;
    for (final item in scheduledNights) {
      if (item.id == id) {
        night = item;
        break;
      }
    }
    if (isCalendarConnected && night?.googleEventId != null) {
      try {
        await calendarService.deleteEvent(id);
      } on CalendarApiException catch (error) {
        if (error.requiresReauthentication) {
          isCalendarConnected = false;
          calendarReauthRequired = true;
          notifyListeners();
        }
        // Local deletion remains available if Google is temporarily unavailable.
      } catch (_) {}
    }
    await service.deleteNight(id);
    scheduledNights.removeWhere((e)=>e.id==id);
    _recompute();
    notifyListeners();
  }

  Future<void> scheduleEvent(ScheduledEvent e) async {
    final nightId = await service.scheduleEvent(e);
    if (isCalendarConnected) {
      try {
        await calendarService.createEvent(nightId);
      } on CalendarApiException catch (error) {
        debugPrint('Calendar sync failed (${error.code}): ${error.message}');
        if (error.requiresReauthentication) {
          isCalendarConnected = false;
          calendarReauthRequired = true;
        }
      } catch (error) {
        debugPrint('Calendar sync error: $error');
      }
    }
    await loadAll();
  }
  Future<void> reviewEvent(ScheduledEvent e,double rating,String note) async { await service.updateEventReview(e,rating,note); await loadAll(); }
  Future<void> savePreferences(UserPreferences p) async { await service.savePreferences(p); preferences=p; notifyListeners(); }
  bool isInWatchlist(int id) => watchlist.any((m)=>m.tmdbId==id);
  Future<void> toggleWatchlist(WatchlistItem item) async {
    final exists = await service.containsWatchlistItem(item.tmdbId);
    if (exists) {
      await service.removeWatchlistItem(item.tmdbId);
      watchlist.removeWhere((e) => e.tmdbId == item.tmdbId);
    } else {
      await service.addWatchlistItem(item);
      watchlist.removeWhere((e) => e.tmdbId == item.tmdbId);
      watchlist.add(item);
    }
    notifyListeners();
  }
}
