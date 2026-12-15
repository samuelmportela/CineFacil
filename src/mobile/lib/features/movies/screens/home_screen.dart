import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../location/services/location_service.dart';
import '../../tickets/providers/ticket_provider.dart';
import '../models/genre.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../widgets/movie_card.dart';

/// Tela inicial: busca, filtros por gênero, catálogo e cidade detectada.
///
/// Os serviços podem ser injetados via construtor, o que permite testar a
/// tela sem depender de internet nem de GPS.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    TmdbService? tmdbService,
    LocationService? locationService,
  })  : _tmdbService = tmdbService,
        _locationService = locationService;

  final TmdbService? _tmdbService;
  final LocationService? _locationService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Movie>> _filmesFuturos;
  late Future<List<Genre>> _generosFuturos;
  int? _generoSelecionado;
  String _busca = '';
  String _cidadeAtual = 'Buscando localização...';

  @override
  void initState() {
    super.initState();
    final service = widget._tmdbService ?? TmdbService();
    _filmesFuturos = service.obterFilmesEmCartaz();
    _generosFuturos = service.obterGeneros();
    _buscarLocalizacao();
  }

  Future<void> _buscarLocalizacao() async {
    final service = widget._locationService ?? const FallbackLocationService();
    final cidade = await service.obterCidadeAtual();
    if (mounted) setState(() => _cidadeAtual = cidade);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CineFácil - Em Cartaz',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  _cidadeAtual,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
        actions: [
          Consumer<TicketProvider>(
            builder: (context, provider, _) {
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Chip(
                  avatar: const Icon(
                    Icons.confirmation_number,
                    size: 16,
                    color: Colors.blue,
                  ),
                  label: Text('${provider.totalIngressos}'),
                  backgroundColor: Colors.white,
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const Key('search_field'),
              decoration: const InputDecoration(
                labelText: 'Buscar filme',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _busca = value.trim()),
            ),
          ),
          FutureBuilder<List<Genre>>(
            future: _generosFuturos,
            builder: (context, snapshot) {
              final generos = snapshot.data ?? <Genre>[];
              return SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    FilterChip(
                      label: const Text('Todos'),
                      selected: _generoSelecionado == null,
                      onSelected: (_) =>
                          setState(() => _generoSelecionado = null),
                    ),
                    const SizedBox(width: 8),
                    ...generos.map(
                      (genero) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(genero.name),
                          selected: _generoSelecionado == genero.id,
                          onSelected: (_) => setState(
                            () => _generoSelecionado = genero.id,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: FutureBuilder<List<Movie>>(
              future: _filmesFuturos,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('Nenhum filme em cartaz no momento.'),
                  );
                }

                final filmes = snapshot.data!.where((filme) {
                  final okGenero = _generoSelecionado == null ||
                      filme.genreIds.contains(_generoSelecionado);
                  final okBusca = _busca.isEmpty ||
                      filme.title.toLowerCase().contains(_busca.toLowerCase());
                  return okGenero && okBusca;
                }).toList();

                if (filmes.isEmpty) {
                  return const Center(
                    child: Text('Nenhum filme encontrado para esse filtro.'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: filmes.length,
                  itemBuilder: (context, index) {
                    return MovieCard(movie: filmes[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
