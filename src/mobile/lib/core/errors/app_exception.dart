/// Exceção usada para erros esperados de domínio, rede e configuração.
///
/// Mantém a mensagem amigável para exibição na interface e evita vazar
/// detalhes técnicos (stack traces, URLs com credenciais) para o usuário.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
