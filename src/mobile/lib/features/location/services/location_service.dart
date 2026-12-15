/// Contrato de localização usado pela interface.
///
/// A implementação que acessa o GPS fica em `device_location_service.dart`,
/// para que telas e testes não precisem carregar plugins nativos.
abstract class LocationService {
  const LocationService();

  Future<String> obterCidadeAtual();
}

/// Implementação neutra, usada quando nenhum serviço é injetado.
class FallbackLocationService extends LocationService {
  const FallbackLocationService();

  @override
  Future<String> obterCidadeAtual() async => 'Goiânia (Padrão)';
}
