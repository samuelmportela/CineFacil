# Resposta às observações do professor

## Observação recebida

> “App excessivamente simplista com quase tudo mocado até o momento, precisa melhorar um pouco a experiência do usuário.”

Este documento registra o que mudou no projeto em resposta a essa crítica.

---

## 1. “Quase tudo mocado”

| Antes | Depois |
|---|---|
| Lista de filmes baseada em `lib/mocks/movies_mock.dart` | Catálogo real da API do TMDB (`/movie/now_playing`), com Dio, interceptors, HTTPS e chave via `--dart-define`. O arquivo de mock foi removido. |
| Gênero e duração eram textos inventados no card | Nota e data reais do TMDB; gêneros retornados por `/genre/movie/list` e usados nos filtros. |
| Detalhes continham apenas sinopse e nota | Trailer e elenco reais via `/movie/{id}?append_to_response=credits,videos`. |
| 9 poltronas fixas, sempre disponíveis | 48 poltronas; as já compradas são lidas do histórico e bloqueadas, além das pré-vendidas. |
| Compra de apenas 1 ingresso | Seleção múltipla, com um ingresso e QR Code por poltrona. |
| Sem combos | Catálogo de combos com preços, quantidades e total calculado. |
| Sessão inexistente | Seleção de dia e horário antes dos assentos; a sessão aparece no checkout e no ingresso. |

**Ainda é simulado (registrado com transparência):** o pagamento é uma confirmação local (não há gateway real) e não existe backend próprio para usuários/reservas. Mesmo assim, todos os dados de filmes, gêneros, trailer e elenco passaram a vir de uma API externa real.

## 2. “Experiência do usuário”

Melhorias implementadas:

- Busca por título e filtro por gênero na tela inicial.
- Seleção de sessão (hoje/amanhã/próximos dias + horários).
- Mapa de assentos com 6 colunas alinhadas, cores para livre/selecionado/ocupado e bloqueio de assentos já vendidos.
- Tela de combos com controles `+`/`-` e total atualizado em tempo real.
- Feedback visual: `CircularProgressIndicator` para carregamento, mensagens de erro/estado vazio, `SnackBar` e `AlertDialog` de confirmação.
- Contador global de ingressos na barra superior atualizado via `Provider`.
- Cidade do usuário via GPS, com degradação graciosa quando a permissão é negada.
- Acessibilidade com `Semantics` no mapa de assentos, incluindo `liveRegion` para anunciar a seleção.
- Navegação em abas com `IndexedStack`, preservando o estado das telas.

## 3. Qualidade de código (Etapa 8)

- Código organizado por funcionalidade em `lib/features/` (movies, tickets, location), com `core/` para configuração e erros.
- Modelos tipados (`Movie`, `Genre`, `MovieDetails`, `Ticket`, `ComboItem`).
- 62 testes automatizados (unitários e de widgets) com mocks de API, GPS e persistência.
- Cobertura de **91,86%** das linhas (`flutter test --coverage`).
- `flutter analyze` sem problemas com `flutter_lints` + regras adicionais.
- Chave da API fora do repositório, injetada por `--dart-define`.

## 4. Como verificar

```sh
cd src/mobile
flutter pub get
flutter test
flutter test --coverage
flutter analyze
flutter run --dart-define=TMDB_API_KEY=SUA_CHAVE
```

Versão publicada: https://samuelmportela.github.io/CineFacil/

## 5. Limitações conhecidas

- Pagamento e reservas ainda são simulados localmente; não há backend ou autenticação.
- Horários de sessão são uma seleção de interface (a API do TMDB não fornece sessões de cinema).
- O histórico fica no dispositivo/navegador; limpar os dados do site remove os ingressos salvos.
