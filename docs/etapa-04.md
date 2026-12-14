# Relatório da Etapa 4 - Persistência de Dados e Aba de Ingressos

## 1. Objetivo

Permitir que os ingressos comprados continuem disponíveis após o usuário fechar o aplicativo, criando uma aba específica para consultar e cancelar os pedidos.

## 2. Mecanismo de persistência

Foi adotado o pacote **`shared_preferences`**, que armazena pares chave-valor no dispositivo. A lista de ingressos é serializada em JSON e gravada sob a chave `meus_ingressos`.

As operações de persistência ficaram concentradas na camada de serviço (`TicketService`), com quatro operações:

| Operação | Método | Descrição |
|---|---|---|
| Criar | `salvarIngresso` | Adiciona um ingresso serializado à lista local. |
| Ler | `obterIngressos` | Recupera e converte todos os JSONs em objetos. |
| Atualizar | `atualizarIngresso` | Altera a poltrona de um ingresso existente. |
| Excluir | `removerIngresso` | Remove o ingresso pelo ID. |

Na Etapa 4 os ingressos eram representados por `Map<String, dynamic>`. Na Etapa 8 essa responsabilidade foi evoluída para o modelo tipado `Ticket`, mantendo compatibilidade com os dados já salvos.

## 3. Tela "Meus Ingressos"

Foi criada a `TicketsScreen`, exibida na segunda aba da `BottomNavigationBar`. Cada ingresso aparece em um `Card` com:

- nome do filme;
- poltrona escolhida;
- **QR Code** gerado pelo pacote `qr_flutter`;
- botão para cancelar o ingresso.

Quando não há ingressos, a tela exibe o estado vazio: *"Você ainda não possui ingressos."*

## 4. Integração com o Checkout

Ao confirmar a compra, o `CheckoutScreen` passou a montar os dados do ingresso (ID único baseado no timestamp, filme, poltrona e data) e chamá-los serviço de persistência antes de exibir o diálogo de sucesso. Assim, o ingresso já aparece na aba "Meus Ingressos" ao retornar ao início.

## 5. Navegação

A `MainScreen` passou a gerenciar duas abas com `IndexedStack`:

1. **Em Cartaz** (`HomeScreen`);
2. **Ingressos** (`TicketsScreen`).

O uso de `IndexedStack` preserva o estado de cada aba quando o usuário alterna entre elas.

## 6. Mecanismos de feedback

- `SnackBar` confirmando o cancelamento do ingresso;
- atualização imediata da lista após salvar ou remover;
- lista vazia com mensagem informativa.

## 7. Dependências adicionadas

```yaml
shared_preferences: ^2.5.3
qr_flutter: ^4.1.0
```

## 8. Instruções para executar e testar

```sh
cd src/mobile
flutter pub get
flutter run
```

Fluxo de teste: escolha um filme → selecione uma poltrona → confirme a compra → acesse a aba **Ingressos** → confira o QR Code → cancele o ingresso e veja a lista atualizar.

> **Nota:** na Etapa 7 o estado dos ingressos foi elevado para um `TicketProvider` com `provider`, permitindo que o contador da tela inicial reflita as alterações em tempo real.
