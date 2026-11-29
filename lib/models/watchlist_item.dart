class WatchlistItem {
  final int tmdbId;
  final String title;
  final String posterPath;
  final int runtimeMinutes;
  final List<int> genreIds;
  DateTime cachedAt;

  DateTime get addedAt => cachedAt;

  WatchlistItem({
    required this.tmdbId,
    required this.title,
    required this.posterPath,
    required this.runtimeMinutes,
    required this.genreIds,
    DateTime? cachedAt,
    DateTime? addedAt,
  }) : cachedAt = cachedAt ?? addedAt ?? DateTime.now();

  factory WatchlistItem.fromJson(Map<String, dynamic> json) => WatchlistItem(
        tmdbId: json['tmdb_id'] as int,
        title: json['title'] as String,
        posterPath: json['poster_path'] as String? ?? '',
        runtimeMinutes: json['runtime_minutes'] as int? ?? 0,
        genreIds: List<int>.from(json['genre_ids'] ?? const []),
        addedAt: DateTime.tryParse(json['added_at']?.toString() ?? '') ?? DateTime.now(),
      );
}
