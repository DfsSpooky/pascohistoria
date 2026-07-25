import '../../domain/entities/cultural_item.dart';
import '../../domain/entities/timeline_event.dart';
import '../models/cultural_item_model.dart';
import '../models/timeline_event_model.dart';

class MockCulturalDataSource {
  // Simulates a tiny network/disk latency
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  Future<List<CulturalItemModel>> getCulturalItems() async {
    await _simulateDelay();
    return _mockItems;
  }

  Future<List<TimelineEventModel>> getTimelineEvents() async {
    await _simulateDelay();
    return _mockEvents;
  }

  // Raw mock database data
  static final List<CulturalItemModel> _mockItems = [
    const CulturalItemModel(
      id: 'dance_chonguinada',
      title: 'La Chonguinada Pasqueña',
      subtitle: 'Sátira y Elegancia Colonial',
      description: 'Danza señorial que parodia los bailes de salón de la aristocracia española colonial con gestos burlones y vestimenta recargada.',
      imageUrl: 'https://images.unsplash.com/photo-1582268611958-ebfd161ef9cf?auto=format&fit=crop&q=80&w=800',
      category: 'Danza',
      type: CulturalItemType.dance,
      details: [
        'Orígenes: Surge en la época colonial, mofándose de los bailes señoriales de los colonizadores españoles.',
        'Vestimenta: Los hombres llevan caretas de alambre fino de color rosado que simulan rostros europeos, sombreros de paja con plumas y trajes bordados con hilos de plata. Las mujeres visten faldellines satinados bordados y pesadas alhajas de plata.',
        'Música: Ejecutada con orquestas de vientos (saxos, clarinetes) acompañados de violines y arpa, con un ritmo solemne de compás moderado.'
      ],
      location: 'Distrito de Chaupimarca, Yanacancha',
    ),
    const CulturalItemModel(
      id: 'dance_negritos',
      title: 'Los Negritos de Cerro de Pasco',
      subtitle: 'Fervor Navideño y Tradición Mestiza',
      description: 'Celebración en honor al Niño Jesús donde cuadrillas de danzantes con máscaras negras y vestuarios coloridos recorren las calles con pasos elegantes.',
      imageUrl: 'https://images.unsplash.com/photo-1569336415962-a4bd9f69cd83?w=800',
      category: 'Danza',
      type: CulturalItemType.dance,
      details: [
        'Significado: Rememora la liberación de los esclavos negros y su devoción cristiana al Niño Jesús.',
        'Indumentaria: Sombreros con vistosas plumas, cotones (sacos bordados de terciopelo), campanillas metálicas y máscaras de cuero negro abrillantado.',
        'Coreografía: Desplazamientos coordinados en dos columnas al compás de marchas militares y ritmos andinos tradicionales.'
      ],
      location: 'Todo Cerro de Pasco',
    ),
    const CulturalItemModel(
      id: 'legend_tio',
      title: 'El Tío de la Mina',
      subtitle: 'El Guardián del Socavón',
      description: 'Deidad que habita en las profundidades de la tierra, a quien los mineros rinden culto ofreciendo coca y aguardiente a cambio de protección y mineral.',
      imageUrl: 'https://images.unsplash.com/photo-1518391846015-55a9cc003b25?w=800',
      category: 'Leyenda',
      type: CulturalItemType.legend,
      details: [
        'Mito: El Tío es el dueño del metal y señor de la oscuridad en las minas. Si se le respeta y ofrenda, guiará a los trabajadores hacia las vetas más ricas y evitará derrumbes.',
        'Ritual: El "Challaco" es la ceremonia donde los mineros se sientan alrededor de su estatua de barro cocido para ofrecerle hojas de coca, cigarros encendidos y chicha de jora.',
        'Origen: Sincretismo prehispánico entre el dios Huari (dueño del inframundo) y las representaciones coloniales del diablo.'
      ],
      location: 'Socavones de Chaupimarca',
    ),
    const CulturalItemModel(
      id: 'legend_gringa',
      title: 'La Gringa de la Laguna',
      subtitle: 'El Misterio de Patarcocha',
      description: 'Leyenda urbana de Cerro de Pasco sobre una mujer de cabellos dorados que se aparece en las noches de neblina al borde de la laguna de Patarcocha.',
      imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800',
      category: 'Leyenda',
      type: CulturalItemType.legend,
      details: [
        'El Relato: Se dice que una hermosa extranjera rubia cautivaba a los transeúntes solitarios en las madrugadas gélidas, guiándolos hipnotizados hacia las aguas profundas de la laguna.',
        'Interpretación: Representa el temor ancestral andino a los espíritus del agua y la fascinación mestiza ante la influencia extranjera en la zona minera.',
        'Apariciones: Los pobladores más antiguos afirman que en noches de luna llena, la laguna emite un destello dorado inusual.'
      ],
      location: 'Laguna de Patarcocha',
    ),
    const CulturalItemModel(
      id: 'custom_huayllay',
      title: 'Festival Turístico de Huayllay',
      subtitle: 'Ecoturismo en la Meseta del Collao',
      description: 'Celebración anual que promueve la caminata, escalada y reconocimiento del impresionante santuario geológico del Bosque de Piedras de Huayllay.',
      imageUrl: 'https://images.unsplash.com/photo-1600054800747-be294a6a0d26?w=800',
      category: 'Costumbre',
      type: CulturalItemType.custom,
      details: [
        'Atractivo: Actividades culturales, concursos de danzas locales y rituales de pago a la Pachamama rodeados de formaciones de roca volcánica gigantescas.',
        'Termalismo: Se acompaña de visitas a los baños termales medicinales de Calera, con aguas azufradas a más de 60°C.'
      ],
      location: 'Santuario Nacional de Huayllay',
    ),
    const CulturalItemModel(
      id: 'custom_cruces',
      title: 'Fiesta de las Cruces',
      subtitle: 'Devoción y Pirotecnia en las Alturas',
      description: 'Festividad religiosa andina que viste de gala las capillas de la ciudad con coloridas procesiones, alfombras de flores y espectáculos de fuegos artificiales.',
      imageUrl: 'https://images.unsplash.com/photo-1548625361-155de6c7f54d?w=800',
      category: 'Costumbre',
      type: CulturalItemType.custom,
      details: [
        'Procesiones: Las cruces de los diferentes barrios y minas se bajan en andas adornadas con platería colonial y mantos bordados.',
        'Comida Típica: Compartir del tradicional Caldo de Cabeza, pachamancas comunitarias y la infaltable chicha de jora.'
      ],
      location: 'Parroquia San Miguel y capillas barriales',
    ),
  ];

  static final List<TimelineEventModel> _mockEvents = [
    const TimelineEventModel(
      id: 'event_discovery',
      year: '1630',
      title: 'El Cerro de Pasco',
      description: 'Descubrimiento de ricos yacimientos de plata por Juan de Dios Yauri.',
      chartType: TimelineChartType.line,
      chartData: [0.2, 0.4, 0.35, 0.7, 0.6, 0.9, 0.85],
      historicalContext: 'Juan de Dios Yauri descubrió casualmente minerales de plata en la zona al encender una fogata para protegerse del frío. Al día siguiente descubrió plata fundida entre las cenizas. Esto atrajo a mineros locales y peninsulares, marcando el inicio de la explotación a gran escala y convirtiendo la villa en el centro económico más dinámico de la sierra central.',
    ),
    const TimelineEventModel(
      id: 'event_titingos',
      year: '1785',
      title: 'Hania de tiitiros',
      description: 'Época dorada de las celebraciones y desarrollo cultural andino.',
      chartType: TimelineChartType.bar,
      chartData: [0.3, 0.6, 0.45, 0.8, 0.5, 0.7, 0.95],
      historicalContext: 'El término local "Hania de tiitiros" hace alusión a los festivales de cantos y danzas satíricas tempranas, precursoras de la Chonguinada moderna. En este período, las cofradías locales comenzaron a estructurar los bailes de parodia colonial, integrando la vestimenta barroca española con elementos nativos y rituales agrícolas del ande.',
    ),
    const TimelineEventModel(
      id: 'event_liberation',
      year: '1820',
      title: 'Cilierto de Pasqueñas',
      description: 'Consolidación de las tradiciones locales y gesta independentista.',
      chartType: TimelineChartType.area,
      chartData: [0.4, 0.3, 0.6, 0.5, 0.8, 0.7, 0.9],
      historicalContext: 'Cerro de Pasco se constituyó en escenario clave para las fuerzas del General Arenales. El grito libertario en Chaupimarca consolidó el "Cilierto de Pasqueñas", un acuerdo de lealtad comunal donde los ciudadanos financiaban las expediciones libertadoras a cambio del fin de los trabajos forzados de mita minera de los españoles.',
    ),
  ];
}
