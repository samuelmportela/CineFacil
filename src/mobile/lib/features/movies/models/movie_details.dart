/// Informações complementares obtidas de `/movie/{id}` com
/// `append_to_response=credits,videos`.
class MovieDetails {
  const MovieDetails({
    this.trailerKey,
    this.elenco = const <CastMember>[],
  });

  final String? trailerKey;
  final List<CastMember> elenco;

  factory MovieDetails.fromTmdb(Map<String, dynamic> json) {
    final videos = json['videos']?['results'] as List<dynamic>? ?? <dynamic>[];
    String? trailerKey;

    for (final video in videos) {
      if (video is! Map<String, dynamic>) continue;
      if (video['site'] == 'YouTube' && video['type'] == 'Trailer') {
        trailerKey = video['key']?.toString();
        break;
      }
    }
    trailerKey ??= videos.isNotEmpty && videos.first is Map<String, dynamic>
        ? (videos.first as Map<String, dynamic>)['key']?.toString()
        : null;

    final cast = json['credits']?['cast'] as List<dynamic>? ?? <dynamic>[];
    final elenco = cast
        .whereType<Map<String, dynamic>>()
        .take(10)
        .map(CastMember.fromTmdb)
        .toList();

    return MovieDetails(trailerKey: trailerKey, elenco: elenco);
  }

  String? get trailerUrl => trailerKey == null
      ? null
      : 'https://www.youtube.com/watch?v=$trailerKey';
}

/// Ator do elenco de um filme.
class CastMember {
  const CastMember({
    required this.name,
    required this.character,
    this.profilePath,
  });

  final String name;
  final String character;
  final String? profilePath;

  factory CastMember.fromTmdb(Map<String, dynamic> json) => CastMember(
        name: json['name'] as String? ?? 'Ator',
        character: json['character'] as String? ?? '',
        profilePath: json['profile_path'] as String?,
      );
}
