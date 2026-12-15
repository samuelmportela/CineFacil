# CineFácil

Aplicativo mobile para compra de ingressos de cinema de forma prática e rápida.

## Sobre o projeto

O CineFácil permite consultar filmes em cartaz, visualizar detalhes e lançamentos, escolher assentos e gerar um ingresso digital com QR Code, eliminando filas e trazendo comodidade ao usuário.

## Problema resolvido

Filas nas bilheterias, incerteza sobre disponibilidade de assentos e falta de integração na compra de ingressos.

## Público-alvo

Frequentadores de cinema que buscam agilidade e praticidade.

## Tecnologias utilizadas

- **Mobile:** Flutter 3.24.4 / Dart 3.5.4
- **Backend:** Node.js + Express (planejado para as próximas etapas)
- **API externa:** The Movie Database (TMDB), via HTTPS
- **Persistência local:** `shared_preferences`
- **Estado global:** `provider`
- **HTTP:** `dio` com interceptors
- **Testes:** `flutter_test`
- **Qualidade:** `flutter analyze` + `flutter_lints` (62 testes, ~92% de cobertura)

## Funcionalidades implementadas

- **Home:** filmes em cartaz vindos da API do TMDB, **busca por título**, **filtro por gênero** e cidade detectada por GPS.
- **Detalhes:** sinopse, nota, data de lançamento, classificação, **seleção de sessão (dia/horário)**, **trailer e elenco reais do TMDB**.
- **Seleção de assentos:** mapa interativo com **múltiplas poltronas**; assentos já vendidos ficam cinza e não podem ser comprados.
- **Combos:** pipoca, refrigerante, chocolate, salgadinho e combo casal após escolher os assentos.
- **Checkout:** resumo com vários ingressos + combos e revalidação dos assentos antes de pagar.
- **Ingressos:** um QR Code por poltrona, persistência local e cancelamento.
- **Segurança (Etapa 8):** credencial injetada por `--dart-define`, apenas HTTPS e analyse estática.

## Configuração da chave da API (obrigatório)

A chave do TMDB **não** está no repositório. Informe-a em tempo de compilação:

```sh
cd src/mobile
flutter pub get
flutter run --dart-define=TMDB_API_KEY=SUA_CHAVE_DO_TMDB
```

Para gerar um build de produção:

```sh
flutter build apk --dart-define=TMDB_API_KEY=SUA_CHAVE_DO_TMDB
```

Sem a chave, o aplicativo exibe uma mensagem de erro clara na tela inicial em vez de falhar silenciosamente.

## Executando os testes e verificações de qualidade

```sh
cd src/mobile

# Suíte completa (unitários + widgets)
flutter test

# Com relatório de cobertura em coverage/lcov.info
flutter test --coverage

# Análise estática (lint)
flutter analyze
```

Documentação detalhada da Etapa 8: [docs/etapa-08.md](docs/etapa-08.md).

## Estrutura do projeto

```
CineFacil/
├── README.md
├── docs/
│   ├── proposta.md
│   ├── etapa-02.md ... etapa-08.md
├── src/
│   ├── mobile/
│   │   ├── lib/
│   │   │   ├── main.dart
│   │   │   ├── core/
│   │   │   │   ├── config/env_config.dart
│   │   │   │   └── errors/app_exception.dart
│   │   │   ├── features/
│   │   │   │   ├── movies/{models,services,screens,widgets}/
│   │   │   │   ├── tickets/{models,services,providers,screens}/
│   │   │   │   └── location/services/
│   │   │   └── navigation/main_screen.dart
│   │   └── test/{unit,widget}/
│   └── backend/          # Node.js + Express (planejado)
└── tests/
```

## Repositório

https://github.com/samuelmportela/CineFacil

## Status do projeto

Etapa 8 concluída — segurança, testes automatizados e qualidade de código. Tags `etapa-01` a `etapa-08` no repositório Git.

## Disciplina

Projeto da disciplina Tecnologia de Construção de Software II — PUC GO.
