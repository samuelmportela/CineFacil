import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Serviço de geolocalização do dispositivo.
///
/// Implementado como instância (e não métodos estáticos) para permitir a
/// injeção de um dublê nos testes de widget da tela inicial.
class LocationService {
  const LocationService();

  Future<String> obterCidadeAtual() async {
    try {
      // 1. Verifica se o hardware de GPS está ligado.
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return 'GPS desativado';

      // 2. Verifica e solicita permissão em tempo de execução.
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return 'Permissão negada';
      }
      if (permission == LocationPermission.deniedForever) {
        return 'Localização bloqueada nos ajustes';
      }

      // 3. Captura as coordenadas via Platform Channel.
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low, // Economiza bateria.
        ),
      );

      // 4. Geocodificação reversa: coordenadas -> nome da cidade.
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        return place.subAdministrativeArea ??
            place.locality ??
            'Sua Região';
      }

      return 'Localização obtida';
    } catch (e) {
      // Degradação graciosa em navegadores ou dispositivos sem GPS.
      return 'Goiânia (Padrão)';
    }
  }
}
