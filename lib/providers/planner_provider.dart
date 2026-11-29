import 'package:flutter/foundation.dart';
import '../models/planner_models.dart';
import '../models/user_preferences.dart';
import '../models/user_stats.dart';
import '../models/watchlist_item.dart';
import '../models/scheduled_event.dart';
import '../services/supabase_db_service.dart';

class PlannerProvider extends ChangeNotifier {
  final SupabaseDbService service;
  PlannerProvider({SupabaseDbService? service}) : service = service ?? SupabaseDbService();
  List<ScheduledMovieNight> scheduledNights = [];
  List<WatchLog> watchLogs = [];
  List<MovieReview> reviews = [];
  List<WatchlistItem> watchlist = [];
  List<ScheduledEvent> get events => scheduledNights.map((n) {
    final matchedLogs = watchLogs.where((l) => l.scheduledNightId == n.id).toList();
    final log = matchedLogs.isEmpty ? null : matchedLogs.first;
    final matchedReviews = reviews.where((r) => r.tmdbId == n.tmdbId && (r.watchLogId == null || r.watchLogId == log?.id)).toList();
    final review = matchedReviews.isEmpty ? null : matchedReviews.first;
    return ScheduledEvent(id:n.id,movieId:'${n.tmdbId}',movieTitle:n.title,posterUrl:n.posterPath,scheduledDate:n.startsAt,platform:n.platform ?? '',runtime:n.runtimeMinutes ?? 0,genres:log?.genres ?? const [],isReviewed:review != null,rating:review?.rating.toDouble(),note:review?.body,isWatched:n.status=='watched' || log != null,reminderOffsetMinutes:preferences.reminderLeadMinutes);
  }).toList();
  UserPreferences preferences = UserPreferences();
  UserStats stats = UserStats();
  bool loading = false;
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
    notifyListeners();
  }
  Future<void> deleteNight(String id) async { await service.deleteNight(id); scheduledNights.removeWhere((e)=>e.id==id); _recompute(); notifyListeners(); }
  Future<void> scheduleEvent(ScheduledEvent e) async { await service.scheduleEvent(e); await loadAll(); }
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
