# Etapa 8 — Segurança, Testes e Qualidade de Código

## Objetivo

Melhorar a confiabilidade, a segurança, a organização e a qualidade técnica do CineFácil, mantendo o fluxo de compra de ingressos já implementado nas etapas anteriores.

---

## 1. Informações sensíveis existentes e como são protegidas

| Informação | Onde era usada | Proteção adotada na Etapa 8 |
|---|---|---|
| Chave de API do TMDB | String fixa em `tmdb_service.dart` | Removida do código. Lida de `String.fromEnvironment('TMDB_API_KEY')` em `lib/core/config/env_config.dart` e injetada na compilação com `--dart-define`. |
| Dados dos ingressos | Maps soltos em `shared_preferences` | Agora passam pelo modelo `Ticket` e pela camada `TicketService`; nenhum dado sensível (token, senha, cartão) é persistido. |
| Logs de requisição | `LogInterceptor` sempre ativo | Restringido a `kDebugMode` e desligável via parâmetro `enableLogs` (usado nos testes). |

A chave é verificada em tempo de execução por `EnvConfig.requireTmdbApiKey()`. Se não for informada, a tela inicial exibe:

> `TMDB_API_KEY não configurada. Informe --dart-define=TMDB_API_KEY=SUA_CHAVE.`

Nenhuma credencial, token ou chave privada está presente no código-fonte atual. **Observação:** a chave utilizada nas etapas anteriores permanece no histórico do Git (tags antigas). Por boas práticas de segurança, ela deve ser considerada exposta e rotacionada no painel do TMDB; a documentação e o código atuais não a reproduzem.

---

## 2. Estratégia de comunicação segura

- Base URL da API: `https://api.themoviedb.org/3` (`EnvConfig.tmdbBaseUrl`).
- Base URL das imagens: `https://image.tmdb.org/t/p` (`EnvConfig.tmdbImageBaseUrl`).
- Todas as URLs de pôster são montadas pelos getters `Movie.posterUrl` e `Movie.thumbnailUrl`, sempre sobre HTTPS.
- `android:usesCleartextTraffic="false"` no `AndroidManifest.xml` impede tráfego HTTP em texto claro no Android.
- Permissão `android.permission.INTERNET` declarada explicitamente no manifest principal.
- `Dio` com `connectTimeout` e `receiveTimeout` de 10 segundos e erros traduzidos para `AppException`, sem vazar detalhes da requisição para a interface.

---

## 3. Estratégia de armazenamento e uso de tokens/credenciais

- A aplicação **não possui login nem tokens** nesta etapa; a compra é simulada localmente.
- A credencial da API externa é uma variável de ambiente de **compilação** (`--dart-define`), não um arquivo `.env` versionado nem uma string no código.
- O `shared_preferences` guarda apenas o histórico de ingressos (`id`, filme, poltrona, data) no dispositivo.
- Para as próximas etapas, com backend JWT, o token deverá ser armazenado em local seguro (por exemplo, `flutter_secure_storage`), nunca em `shared_preferences`.

---

## 4. Testes automatizados desenvolvidos

Foram escritos **62 testes**, divididos entre testes de unidade (lógica isolada) e testes de componentes/widgets (interface e interação).

### Testes de unidade

| Arquivo | O que valida |
|---|---|
| `test/unit/movie_test.dart` | Conversão do JSON do TMDB, gêneros, valores padrão, URLs HTTPS dos pôsteres e formatação de rótulos. |
| `test/unit/movie_details_test.dart` | Extração do trailer do YouTube e do elenco, incluindo o caso sem dados. |
| `test/unit/ticket_test.dart` | Serialização/-desserialização, conteúdo do QR Code e validação de poltrona. |
| `test/unit/ticket_service_test.dart` | CRUD local com `SharedPreferences` mockado (salvar, listar, remover, atualizar). |
| `test/unit/ticket_provider_test.dart` | Estado global, contador, notificações e rejeição de poltrona inválida. |
| `test/unit/tmdb_service_test.dart` | Parser da API com `HttpClientAdapter` falso, injeção de `api_key`/`language` e conversão de erros HTTP em `AppException` — sem acessar a internet. |
| `test/unit/env_config_test.dart` | Endpoints HTTPS e comportamento da chave ausente. |
| `test/unit/combo_item_test.dart` | Catálogo de combos, busca por ID, soma de quantidades e formatação de preço. |
| `test/unit/seat_service_test.dart` | Assentos pré-vendidos, assentos comprados para o mesmo filme e cálculo do total. |

### Testes de componentes/widgets

| Arquivo | O que valida |
|---|---|
| `test/widget/movie_card_test.dart` | Renderização do card e navegação para a tela de detalhes. |
| `test/widget/seat_selection_screen_test.dart` | 48 poltronas, assentos ocupados bloqueados, seleção múltipla e avanço para os combos. |
| `test/widget/combos_screen_test.dart` | Total inicial, inclusão/remoção de combos e avanço para o checkout. |
| `test/widget/checkout_screen_test.dart` | Bloqueio sem poltrona, bloqueio de assento já vendido e compra de vários ingressos com combos. |
| `test/widget/tickets_screen_test.dart` | Lista de ingressos, estado vazio e cancelamento. |
| `test/widget/home_screen_test.dart` | Loading, cidade, busca por título, filtro por gênero, erro, catálogo vazio e contador global (serviços injetados). |
| `test/widget/movie_detail_screen_test.dart` | Sessões (dia/horário), trailer, elenco e repasse da sessão escolhida para a tela de assentos. |
| `test/widget/main_screen_test.dart` | Navegação entre as abas "Em Cartaz" e "Ingressos". |

As dependências externas foram isoladas com mocks: `SharedPreferences.setMockInitialValues`, um `HttpClientAdapter` falso no Dio e subclasses `FakeTmdbService`/`FakeLocationService` injetadas na `HomeScreen`. Os testes seguem o padrão **Arrange–Act–Assert**.

---

## 5. Resultado da execução dos testes

Comando: `flutter test --coverage`

Trecho real da saída:

```text
00:20 +61: /home/samuel/CineFacil/src/mobile/test/widget/movie_card_test.dart: tapping the card opens the detail screen
00:20 +62: /home/samuel/CineFacil/src/mobile/test/widget/seat_selection_screen_test.dart: selects several seats and opens the combos screen
00:20 +62: All tests passed!
```

Cobertura calculada a partir de `coverage/lcov.info`: **91,86% das linhas** (621 de 676), acima do mínimo de 70% solicitado.

| Arquivo | Linhas cobertas | Cobertura |
|---|---:|---:|
| `lib/core/config/env_config.dart` | 3/4 | 75,0% |
| `lib/core/errors/app_exception.dart` | 3/3 | 100,0% |
| `lib/features/location/services/location_service.dart` | 2/3 | 66,7% |
| `lib/features/movies/models/genre.dart` | 4/4 | 100,0% |
| `lib/features/movies/models/movie.dart` | 24/24 | 100,0% |
| `lib/features/movies/models/movie_details.dart` | 21/22 | 95,5% |
| `lib/features/movies/screens/home_screen.dart` | 72/74 | 97,3% |
| `lib/features/movies/screens/movie_detail_screen.dart` | 89/101 | 88,1% |
| `lib/features/movies/services/tmdb_service.dart` | 29/40 | 72,5% |
| `lib/features/movies/widgets/movie_card.dart` | 15/17 | 88,2% |
| `lib/features/tickets/models/combo_item.dart` | 10/10 | 100,0% |
| `lib/features/tickets/models/ticket.dart` | 25/26 | 96,2% |
| `lib/features/tickets/providers/ticket_provider.dart` | 22/22 | 100,0% |
| `lib/features/tickets/screens/checkout_screen.dart` | 73/82 | 89,0% |
| `lib/features/tickets/screens/combos_screen.dart` | 68/68 | 100,0% |
| `lib/features/tickets/screens/seat_selection_screen.dart` | 78/79 | 98,7% |
| `lib/features/tickets/screens/tickets_screen.dart` | 31/43 | 72,1% |
| `lib/features/tickets/services/seat_service.dart` | 8/9 | 88,9% |
| `lib/features/tickets/services/ticket_service.dart` | 30/31 | 96,8% |
| `lib/navigation/main_screen.dart` | 14/14 | 100,0% |
| **Total** | **621/676** | **91,86%** |

O contrato de localização tem a menor cobertura porque a implementação real depende de permissões e sensores do dispositivo; ela fica isolada em `device_location_service.dart` e é substituída por um dublê nos testes de widget da tela inicial.

---

## 6. Mecanismo de lint e análise estática

- `analysis_options.yaml` na raiz de `src/mobile`.
- `include: package:flutter_lints/flutter.yaml` (pacote `flutter_lints: ^4.0.0`).
- Regras adicionais: `always_declare_return_types`, `avoid_print` e `prefer_single_quotes`.
- Comando: `flutter analyze`.

Resultado real:

```text
Analyzing mobile...
No issues found! (ran in 3.2s)
```

---

## 7. Organização e separação de responsabilidades

- Código reorganizado por **funcionalidade** em `lib/features/`:
  - `features/movies/{models,services,screens,widgets}`
  - `features/tickets/{models,services,providers,screens}`
  - `features/location/services`
- `lib/core/` concentra infraestrutura transversal: `config/env_config.dart` (credenciais/URLs) e `errors/app_exception.dart` (erros de domínio).
- `lib/navigation/main_screen.dart` isola a navegação em abas.
- Modelos tipados (`Movie`, `Ticket`) retiram das telas a conversão de JSON e as verificações de nulidade.
- Serviços e provider recebem dependências por construtor, permitindo testes sem rede, GPS ou banco real.
- Remoção de código morto (`lib/mocks/movies_mock.dart`) e de imports não utilizados.
- Isolamento do plugin de localização: a interface `LocationService` não importa plugins, e a implementação real (`DeviceLocationService`) fica em arquivo separado, carregado apenas pelo `main.dart`.
- Compatibilidade Android: `geolocator_android` fixado em `4.6.1` e `package_info_plus` em `8.3.1` via `dependency_overrides`. As versões mais novas exigem Flutter 3.27+ (`Color.toARGB32` e propriedades do Gradle), enquanto o projeto usa Flutter 3.24.4.

---

## 8. Instruções para executar testes e ferramentas de qualidade

```sh
cd src/mobile

# 1. Instalar dependências
flutter pub get

# 2. Executar todos os testes
flutter test

# 3. Gerar cobertura (arquivo coverage/lcov.info)
flutter test --coverage

# 4. Análise estática
flutter analyze

# 5. Executar o aplicativo (informando a credencial do TMDB)
flutter run --dart-define=TMDB_API_KEY=SUA_CHAVE_DO_TMDB
```

Para gerar um relatório HTML da cobertura (opcional, requer `lcov`/`genhtml`):

```sh
genhtml coverage/lcov.info -o coverage/html
```

---

## 9. Entrega

- Repositório: https://github.com/samuelmportela/CineFacil
- Tag desta etapa: `etapa-08`
- A avaliação pode reproduzir todos os resultados acima executando os comandos da seção 8.
