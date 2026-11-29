import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import 'dart:html' as html;
import 'package:file_picker/file_picker.dart';
import '../models/planner_models.dart';
import '../models/watchlist_item.dart';
import '../models/scheduled_event.dart';
import '../models/user_preferences.dart';

class SupabaseDbService {
  final SupabaseClient client;
  SupabaseDbService({SupabaseClient? client}) : client = client ?? Supabase.instance.client;
  String get userId { final id = client.auth.currentUser?.id; if (id == null) throw StateError('Sign in is required'); return id; }

  Future<List<dynamic>> loadPlannerData() async {
    final uid = userId;
    await provisionDefaults(uid);
    final results = await Future.wait<dynamic>([
      client.from('scheduled_movie_nights').select().eq('user_id', uid),
      client.from('watch_logs').select().eq('user_id', uid),
      client.from('reviews').select().eq('user_id', uid),
      client.from('watchlist_items').select().eq('user_id', uid),
      client.from('user_preferences').select().eq('user_id', uid).maybeSingle(),
    ]);
    return results;
  }

  Future<void> provisionDefaults(String uid) async {
    await client.from('user_preferences').upsert({'user_id':uid, 'notifications_enabled':true, 'reminder_lead_minutes':30, 'region':'US', 'streaming_platforms':<String>[]}, onConflict:'user_id', ignoreDuplicates:true);
  }
  Future<void> savePreferences(UserPreferences preferences) async {
    await client.from('user_preferences').upsert({'user_id': userId, ...preferences.toJson()}, onConflict: 'user_id');
  }
  Future<void> addWatchLog(WatchLog log) async {
    await client.from('watch_logs').insert({'user_id': userId, 'tmdb_id': log.tmdbId, 'title': log.title, 'poster_path': log.posterPath, 'runtime_minutes': log.runtimeMinutes, 'watched_on': log.watchedOn.toIso8601String(), 'scheduled_night_id': log.scheduledNightId, 'genres': log.genres});
  }
  Future<void> addReview(MovieReview review) async {
    await client.from('reviews').insert({'user_id': userId, 'tmdb_id': review.tmdbId, 'watch_log_id': review.watchLogId, 'rating': review.rating, 'body': review.body});
  }
  Future<String> scheduleEvent(ScheduledEvent event) async {
    final startsAtUtc = event.scheduledDate.toUtc();
    final endsAtUtc = event.runtime > 0
        ? startsAtUtc.add(Duration(minutes: event.runtime))
        : null;

    final row = await client.from('scheduled_movie_nights').insert({'user_id': userId, 'tmdb_id': int.tryParse(event.movieId) ?? 0, 'title': event.movieTitle, 'poster_path': event.posterUrl, 'runtime_minutes': event.runtime, 'starts_at': startsAtUtc.toIso8601String(), 'ends_at': endsAtUtc?.toIso8601String(), 'platform': event.platform, 'notes': event.note, 'status': event.isWatched ? 'watched' : 'planned'}).select('id').single();
    return row['id'].toString();
  }
  Future<void> updateEventReview(ScheduledEvent event, double rating, String note) async {
    await client.rpc('review_scheduled_movie_night', params: {
      'p_night_id': event.id,
      'p_rating': rating.round(),
      'p_body': note,
      'p_genres': event.genres,
    });
  }
  Future<void> addWatchlistItem(WatchlistItem item) async {
    final uid = userId;
    await client.from('watchlist_items').insert({
      'user_id': uid,
      'tmdb_id': item.tmdbId,
      'title': item.title,
      'poster_path': item.posterPath,
      'runtime_minutes': item.runtimeMinutes,
      'genre_ids': item.genreIds,
      'added_at': item.addedAt.toIso8601String(),
    });
  }
  Future<bool> containsWatchlistItem(int tmdbId) async {
    final rows = await client
        .from('watchlist_items')
        .select('id')
        .eq('user_id', userId)
        .eq('tmdb_id', tmdbId)
        .limit(1);
    return rows.isNotEmpty;
  }
  Future<void> removeWatchlistItem(int tmdbId) => client.from('watchlist_items').delete().eq('user_id',userId).eq('tmdb_id',tmdbId);
  Future<void> addNight(ScheduledMovieNight night) => client.from('scheduled_movie_nights').insert(night.toJson());
  Future<void> updateNight(ScheduledMovieNight night) => client.from('scheduled_movie_nights').update(night.toJson()..remove('id')..remove('user_id')).eq('user_id',userId).eq('id',night.id);
  Future<void> deleteNight(String id) => client.from('scheduled_movie_nights').delete().eq('user_id',userId).eq('id',id);

  Future<void> exportDatabase() async {
    final data = await loadPlannerData();
    final json = jsonEncode({'scheduled_movie_nights':data[0], 'watch_logs':data[1], 'reviews':data[2], 'watchlist_items':data[3], 'user_preferences':data[4]});
    final blob = html.Blob([utf8.encode(json)], 'application/json');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href:url)..setAttribute('download','movieit_backup.json')..click();
    html.Url.revokeObjectUrl(url);
  }

  Future<bool> importDatabase() async {
    final result = await FilePicker.platform.pickFiles(type:FileType.custom, allowedExtensions:['json'], withData:true);
    if (result == null || result.files.single.bytes == null) return false;
    final backup = jsonDecode(utf8.decode(result.files.single.bytes!)) as Map<String,dynamic>;
    final uid = userId;
    for (final table in ['reviews','watch_logs','scheduled_movie_nights','watchlist_items']) {
      await client.from(table).delete().eq('user_id', uid);
    }
    for (final table in ['scheduled_movie_nights','watch_logs','reviews','watchlist_items']) {
      final rows = (backup[table] as List<dynamic>? ?? []).map((e) => Map<String,dynamic>.from(e as Map)..['user_id']=uid).toList();
      if (rows.isNotEmpty) await client.from(table).insert(rows);
    }
    final prefs = backup['user_preferences'];
    if (prefs is Map) await client.from('user_preferences').upsert({...Map<String,dynamic>.from(prefs), 'user_id':uid}, onConflict:'user_id');
    return true;
  }
}
