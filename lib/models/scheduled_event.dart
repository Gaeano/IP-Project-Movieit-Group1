class ScheduledEvent {
  final String id; 

  final String movieId;

  final String movieTitle;

  final String posterUrl;

  final DateTime scheduledDate;

  final String platform; 

  final String? googleEventId;

  final int runtime; 

  final List<String> genres; 

  bool isReviewed;

  double? rating;

  String? note;

  bool isWatched;

  final int reminderOffsetMinutes;

  bool isNotified;

  ScheduledEvent({
    required this.id,
    required this.movieId,
    required this.movieTitle,
    required this.posterUrl,
    required this.scheduledDate,
    required this.platform,
    this.googleEventId,
    required this.runtime,
    required this.genres,
    this.isReviewed = false,
    this.rating,
    this.note,
    this.isWatched = false,
    required this.reminderOffsetMinutes,
    this.isNotified = false,  
  });

  factory ScheduledEvent.fromNight(Map<String, dynamic> row) => ScheduledEvent(
    id: row['id'].toString(), movieId: row['tmdb_id'].toString(),
    movieTitle: row['title'] as String? ?? '', posterUrl: row['poster_path'] as String? ?? '',
    scheduledDate: DateTime.parse(row['starts_at'] as String), platform: row['platform'] as String? ?? '',
    googleEventId: row['google_event_id'] as String?,
    runtime: row['runtime_minutes'] as int? ?? 0, genres: List<String>.from(row['genres'] ?? const []),
    isReviewed: row['is_reviewed'] as bool? ?? false, rating: (row['rating'] as num?)?.toDouble(), note: row['notes'] as String?,
    isWatched: row['status'] == 'watched', reminderOffsetMinutes: row['reminder_lead_minutes'] as int? ?? 30,
  );
}
