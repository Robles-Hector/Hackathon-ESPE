import '../models/official_alert_model.dart';

/// Servicio de referencia para fuentes oficiales ecuatorianas (INAMHI y SNGR).
///
/// Principio de transparencia del MVP:
/// No se asume que la existencia de un visor web implique una API pública
/// automatizada. Mientras no exista un feed oficial validado, este servicio
/// devuelve una lista vacía de alertas automatizadas y presenta los enlaces
/// directos a los portales institucionales sin fabricar alertas.
class OfficialSourcesService {
  const OfficialSourcesService();

  bool get hasLiveOfficialFeed => false;

  List<OfficialSourceReference> get officialReferences => const [
        OfficialSourceReference(
          name: 'Instituto Nacional de Meteorología e Hidrología',
          acronym: 'INAMHI',
          description:
              'Boletines meteorológicos, advertencias oficiales y monitoreo hidrometeorológico del Ecuador.',
          portalUrl: 'https://servicios.inamhi.gob.ec/',
          hasAutomatedApiFeed: false,
        ),
        OfficialSourceReference(
          name: 'Secretaría Nacional de Gestión de Riesgos',
          acronym: 'SNGR',
          description:
              'Mapas de monitoreo de amenaza por inundaciones, niveles de alerta cantonal y recomendaciones oficiales.',
          portalUrl:
              'https://www.gestionderiesgos.gob.ec/monitoreo-de-inundaciones/',
          hasAutomatedApiFeed: false,
        ),
      ];

  /// Retorna las alertas oficiales vigentes cuando se integre un feed validado.
  Future<List<OfficialAlert>> fetchActiveOfficialAlerts() async {
    return const [];
  }
}
