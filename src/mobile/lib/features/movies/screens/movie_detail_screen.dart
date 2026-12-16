import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../tickets/screens/seat_selection_screen.dart';
import '../models/movie.dart';
import '../models/movie_details.dart';
import '../services/tmdb_service.dart';

/// Detalhes do filme, escolha da sessão e entrada para a compra.
class MovieDetailScreen extends StatefulWidget {
  const MovieDetailScreen({
    super.key,
    required this.movie,
    this.tmdbService,
    this.detalhes,
  });

  final Movie movie;
  final TmdbService? tmdbService;
  final MovieDetails? detalhes;

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  static const List<String> _horarios = <String>[
    '14:00', '16:30', '19:00', '21:30',
  ];

  Future<MovieDetails>? _detalhesFuture;
  int _diaIndex = 0;
  String _horario = '19:00';

  List<DateTime> get _dias => List<DateTime>.generate(
        3,
        (index) => DateTime.now().add(Duration(days: index)),
      );

  String get _diaLabel {
    if (_diaIndex == 0) return 'Hoje';
    if (_diaIndex == 1) return 'Amanhã';
    final data = _dias[_diaIndex];
    return '${data.day}/${data.month}';
  }

  String get _sessao => '$_diaLabel $_horario';

  @override
  void initState() {
    super.initState();
    if (widget.detalhes != null) {
      _detalhesFuture = Future<MovieDetails>.value(widget.detalhes);
    } else if (widget.movie.id > 0) {
      _detalhesFuture =
          (widget.tmdbService ?? TmdbService()).obterDetalhesFilme(widget.movie.id);
    }
  }

  Future<void> _abrirTrailer(String url) async {
    final uri = Uri.parse(url);
    var abriu = false;

    // Tenta o app externo (YouTube/navegador) e, se falhar, o modo padrão.
    for (final modo in <LaunchMode>[
      LaunchMode.externalApplication,
      LaunchMode.platformDefault,
    ]) {
      try {
        abriu = await launchUrl(uri, mode: modo);
        if (abriu) break;
      } catch (e) {
        abriu = false;
      }
    }

    if (!abriu && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível abrir o trailer neste dispositivo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final posterUrl = widget.movie.posterUrl;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.movie.title),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (posterUrl != null)
              Image.network(
                posterUrl,
                width: double.infinity,
                height: 320,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: double.infinity,
                  height: 320,
                  color: Colors.blue[100],
                  child: const Icon(Icons.movie, size: 100),
                ),
              )
            else
              Container(
                width: double.infinity,
                height: 320,
                color: Colors.blue[100],
                child: const Icon(Icons.movie, size: 100, color: Colors.blue),
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.movie.title,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.movie.voteLabel} • ${widget.movie.releaseLabel} • '
                    'Classificação: ${widget.movie.ratingLabel}',
                    style: TextStyle(fontSize: 15, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Sinopse',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(widget.movie.overview,
                      style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 24),

                  // Sessões disponíveis (dia + horário)
                  const Text(
                    'Escolha a sessão',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _dias.length,
                      itemBuilder: (context, index) {
                        final data = _dias[index];
                        final label = index == 0
                            ? 'Hoje'
                            : index == 1
                                ? 'Amanhã'
                                : '${data.day}/${data.month}';
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(label),
                            selected: _diaIndex == index,
                            onSelected: (_) =>
                                setState(() => _diaIndex = index),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: _horarios
                        .map(
                          (horario) => ChoiceChip(
                            label: Text(horario),
                            selected: _horario == horario,
                            onSelected: (_) =>
                                setState(() => _horario = horario),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),

                  // Trailer e elenco vindos da API do TMDB
                  if (_detalhesFuture != null) ...[
                    const Text(
                      'Trailer e elenco',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    FutureBuilder<MovieDetails>(
                      future: _detalhesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Text(
                            'Detalhes complementares indisponíveis.',
                            style: TextStyle(color: Colors.grey),
                          );
                        }

                        final detalhes = snapshot.data!;
                        final trailerUrl = detalhes.trailerUrl;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (trailerUrl != null)
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  key: const Key('trailer_button'),
                                  onPressed: () => _abrirTrailer(trailerUrl),
                                  icon: const Icon(Icons.play_circle_outline),
                                  label: const Text('Assistir ao trailer'),
                                ),
                              ),
                            const SizedBox(height: 12),
                            if (detalhes.elenco.isNotEmpty) ...[
                              const Text(
                                'Elenco',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 34,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: detalhes.elenco.length,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: Center(
                                        child: Text(
                                          detalhes.elenco[index].name,
                                          style:
                                              const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      key: const Key('detail_advance'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SeatSelectionScreen(
                              movieTitle: widget.movie.title,
                              session: _sessao,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[900],
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Selecionar Assentos',
                          style: TextStyle(fontSize: 18)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
