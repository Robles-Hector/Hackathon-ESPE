import '../models/risk_assessment_model.dart';

/// Bloque temático de recomendaciones preventivas (Antes, Durante, Después).
class PreventionGuideSection {
  final String phase;
  final List<String> items;

  const PreventionGuideSection({
    required this.phase,
    required this.items,
  });
}

/// Proveedor de recomendaciones preventivas contextualizadas para comunidades
/// ecuatorianas ante lluvias intensas e inundaciones.
class PreventionRecommendations {
  PreventionRecommendations._();

  static List<String> immediateActionsFor(RiskLevel level) {
    switch (level) {
      case RiskLevel.officialAlert:
        return const [
          'Siga de inmediato las disposiciones de la Secretaría Nacional de Gestión de Riesgos (SNGR), GAD municipal y ECU 911.',
          'Aléjese de riberas de ríos, quebradas, alcantarillas desbordadas y zonas bajas.',
          'Tenga lista su mochila de emergencia con documentos, agua potable, linterna y botiquín.',
          'Si las autoridades indican evacuación, desplácese hacia zonas seguras previamente identificadas.',
        ];
      case RiskLevel.elevated:
        return const [
          'Revise boletines oficiales del INAMHI y SNGR para confirmar alertas vigentes en su cantón.',
          'Evite cruzar ríos, esteros o calles inundadas a pie o en vehículo.',
          'Mantenga cargados teléfonos celulares y verifique canales de drenaje o sumideros cercanos.',
          'Identifique puntos de encuentro y rutas de evacuación junto a su familia.',
        ];
      case RiskLevel.caution:
        return const [
          'Monitoree la evolución de las lluvias durante las próximas horas.',
          'Limpie canaletas, techos y desagües para prevenir acumulaciones de agua.',
          'Planifique sus traslados considerando posibles vías resbalosas o encharcamientos.',
          'Consulte los reportes oficiales del INAMHI si vive cerca de zonas propensas a deslizamientos o crecidas.',
        ];
      case RiskLevel.normal:
        return const [
          'Aproveche las condiciones estables para revisar su plan familiar de emergencia.',
          'Verifique que los drenajes de su vivienda y barrio estén libres de basura o escombros.',
          'Guarde los contactos de emergencia locales (ECU 911) en un lugar visible.',
        ];
      case RiskLevel.insufficientData:
        return const [
          'No asuma ausencia de riesgo cuando la aplicación no disponga de datos actualizados.',
          'Verifique su conexión a internet y vuelva a consultar el pronóstico.',
          'Consulte directamente los canales oficiales del INAMHI, SNGR y medios locales.',
        ];
    }
  }

  static const List<PreventionGuideSection> fullCommunityGuide = [
    PreventionGuideSection(
      phase: 'Antes de lluvias intensas',
      items: [
        'Identifique si su vivienda se encuentra en una zona propensa a inundaciones o deslizamientos.',
        'Prepare una mochila de emergencia con agua, alimentos no perecibles, linterna, radio, botiquín y copias de documentos.',
        'Mantenga limpios techos, canaletas y alcantarillas cercanas; no arroje basura a quebradas ni ríos.',
        'Acuerde con su familia un punto de encuentro seguro y conozca los albergues habilitados en su localidad.',
      ],
    ),
    PreventionGuideSection(
      phase: 'Durante lluvias fuertes o inundaciones',
      items: [
        'Mantenga la calma y siga exclusivamente fuentes oficiales (INAMHI, SNGR, ECU 911).',
        'No cruce corrientes de agua, pasos deprimidos ni puentes cuya estructura luzca comprometida.',
        'Si el agua ingresa a su vivienda, desconecte el suministro eléctrico si es seguro hacerlo y ubíquese en zonas altas.',
        'En zonas de ladera, esté atento a grietas, ruidos inusuales o caída de material y evacue si percibe peligro.',
      ],
    ),
    PreventionGuideSection(
      phase: 'Después del evento',
      items: [
        'No regrese a viviendas afectadas hasta que las autoridades confirmen que la estructura es segura.',
        'Evite el contacto con agua estancada por posibles riesgos eléctricos y sanitarios.',
        'Hierva o purifique el agua antes de consumirla y reporte daños críticos al ECU 911.',
        'Colabore con su comunidad en la limpieza segura usando protección adecuada.',
      ],
    ),
  ];
}
