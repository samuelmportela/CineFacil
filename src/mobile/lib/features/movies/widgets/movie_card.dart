import 'package:flutter/material.dart';

import '../models/movie.dart';
import '../screens/movie_detail_screen.dart';

/// Card reutilizável da lista de filmes em cartaz.
class MovieCard extends StatelessWidget {
  const MovieCard({super.key, required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final thumbnail = movie.thumbnailUrl;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: ListTile(
        leading: SizedBox(
          width: 50,
          height: 70,
          child: thumbnail != null
              ? Image.network(
                  thumbnail,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                )
              : Container(
                  color: Colors.blue[100],
                  child: const Icon(Icons.movie, color: Colors.blue),
                ),
        ),
        title: Text(movie.title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${movie.voteLabel}\n${movie.releaseLabel}\nClassificação: ${movie.ratingLabel}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MovieDetailScreen(movie: movie),
            ),
          );
        },
      ),
    );
  }
}
