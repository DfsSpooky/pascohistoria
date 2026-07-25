from django.core.management.base import BaseCommand
from cultural.models import CulturalItem, TimelineEvent

class Command(BaseCommand):
    help = "Seeds initial cultural items and timeline events data with coordinates, audio guides, and video URLs"

    def handle(self, *args, **options):
        self.stdout.write("Seeding data...")

        # 1. Clear existing data
        CulturalItem.objects.all().delete()
        TimelineEvent.objects.all().delete()

        # 2. Seed Cultural Items
        items = [
            CulturalItem(
                id='dance_chonguinada',
                title='La Chonguinada Pasqueña',
                subtitle='Sátira y Elegancia Colonial',
                description='Danza señorial que parodia los bailes de salón de la aristocracia española colonial con gestos burlones y vestimenta recargada.',
                image_url='https://images.unsplash.com/photo-1582268611958-ebfd161ef9cf?auto=format&fit=crop&q=80&w=800',
                audio_url='https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
                video_url='https://assets.mixkit.co/videos/preview/mixkit-chilean-dance-performance-43407-large.mp4',
                category='Danza',
                type='dance',
                details=[
                    'Orígenes: Surge en la época colonial, mofándose de los bailes señoriales de los colonizadores españoles.',
                    'Vestimenta: Los hombres llevan caretas de alambre fino de color rosado que simulan rostros europeos, sombreros de paja con plumas y trajes bordados con hilos de plata. Las mujeres visten faldellines satinados bordados y pesadas alhajas de plata.',
                    'Música: Ejecutada con orquestas de vientos (saxos, clarinetes) acompañados de violines y arpa, con un ritmo solemne de compás moderado.'
                ],
                location='Distrito de Chaupimarca, Yanacancha',
                latitude=-10.6860,
                longitude=-76.2580
            ),
            CulturalItem(
                id='dance_negritos',
                title='Los Negritos de Cerro de Pasco',
                subtitle='Fervor Navideño y Tradición Mestiza',
                description='Celebración en honor al Niño Jesús donde cuadrillas de danzantes con máscaras negras y vestuarios coloridos recorren las calles con pasos elegantes.',
                image_url='https://images.unsplash.com/photo-1569336415962-a4bd9f69cd83?w=800',
                audio_url='https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
                video_url='https://assets.mixkit.co/videos/preview/mixkit-dancers-performing-choreography-on-stage-41908-large.mp4',
                category='Danza',
                type='dance',
                details=[
                    'Significado: Rememora la liberación de los esclavos negros y su devoción cristiana al Niño Jesús.',
                    'Indumentaria: Sombreros con vistosas plumas, cotones (sacos bordados de terciopelo), campanillas metálicas y máscaras de cuero negro abrillantado.',
                    'Coreografía: Desplazamientos coordinados en dos columnas al compás de marchas militares y ritmos andinos tradicionales.'
                ],
                location='Todo Cerro de Pasco',
                latitude=-10.6845,
                longitude=-76.2565
            ),
            CulturalItem(
                id='legend_tio',
                title='El Tío de la Mina',
                subtitle='El Guardián del Socavón',
                description='En las profundidades más oscuras del Cerro de Pasco, donde el aire escasea y la tierra exhala el frío susurro del metal, habita el Tío de la Mina. No es un dios de los cielos, sino el soberano indiscutible del subsuelo, el señor del inframundo y el celoso guardián de las vetas de plata. Su imagen, esculpida en arcilla y carbón por manos mineras, se asienta en un nicho sombrío del socavón. Tiene cuernos tallados, ojos de cristal relucientes y una boca abierta que aguarda con ansias las ofrendas.\n\nLos mineros saben que no se entra a la mina sin su venia. En la víspera de cada jornada, con paso sigiloso y el corazón lleno de respeto, se reúnen en torno a él. Sacan las hojas de coca seleccionadas, encienden cigarros que colocan entre sus labios de barro cocido, e inclinan sus cabezas ofreciendo chicha de jora. "Tío, haznos el favor y protégenos en esta jornada", susurran en la oscuridad. A cambio de este respeto, el Tío detiene los derrumbes y susurra en sueños el lugar donde la plata brilla con más intensidad. Pero cuidado con aquel que entre con codicia desmedida, pues el socavón se cerrará sobre él para siempre.',
                image_url='https://images.unsplash.com/photo-1518391846015-55a9cc003b25?w=800',
                audio_url='https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
                category='Leyenda',
                type='legend',
                details=[
                    'Mito: El Tío es el señor de la oscuridad y dueño de la riqueza mineral en el subsuelo pasqueño.',
                    'Ritual: El Challaco es la ceremonia tradicional de pago y confraternización con coca, cigarros y aguardiente.',
                    'Origen: Fusión prehispánica de la deidad Huari del inframundo y las leyendas coloniales sobre el demonio protector.'
                ],
                location='Socavones de Chaupimarca',
                latitude=-10.6780,
                longitude=-76.2650
            ),
            CulturalItem(
                id='legend_gringa',
                title='La Gringa de la Laguna',
                subtitle='El Misterio de Patarcocha',
                description='Cuentan los antiguos abuelos que cuando la densa neblina de las alturas andinas desciende y abraza las aguas quietas de la laguna de Patarcocha, el tiempo parece detenerse. En esas madrugadas heladas de Cerro de Pasco, cuando el viento calla, emerge de entre la bruma una figura fantasmal y cautivadora: una hermosa mujer de largos cabellos dorados y vestido blanco brillante, conocida por todos como la Gringa de la Laguna.\n\nSu andar es grácil, flotando casi sobre los pajonales húmedos de la orilla. Los caminantes solitarios y mineros que regresaban de las cantinas, atrapados por su belleza hipnótica y el dulce murmullo que parecía brotar de las aguas, la seguían hipnotizados. Cautivados por su risa cristalina y sus ojos color esmeralda, daban un paso tras otro hacia el abismo acuático. Al despuntar el alba, cuando la neblina se disipaba y el sol revelaba los contornos de la laguna, de la hermosa mujer no quedaba rastro, y los desafortunados caminantes yacían dormidos o perdidos para siempre en los fríos misterios de Patarcocha.',
                image_url='https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800',
                audio_url='https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
                category='Leyenda',
                type='legend',
                details=[
                    'El Relato: Una mujer rubia atrae y cautiva a caminantes solitarios hacia la profundidad de Patarcocha.',
                    'Simbolismo: Representa la fascinación y el recelo andino frente a lo extranjero y el espíritu mágico de las aguas.',
                    'Detalles: La neblina espesa y la medianoche son los elementos que preceden sus míticas apariciones.'
                ],
                location='Laguna de Patarcocha',
                latitude=-10.6820,
                longitude=-76.2515
            ),
            CulturalItem(
                id='custom_huayllay',
                title='Festival Turístico de Huayllay',
                subtitle='Ecoturismo en la Meseta del Collao',
                description='Celebración anual que promueve la caminata, escalada y reconocimiento del impresionante santuario geológico del Bosque de Piedras de Huayllay.',
                image_url='https://images.unsplash.com/photo-1600054800747-be294a6a0d26?w=800',
                audio_url='https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
                category='Costumbre',
                type='custom',
                details=[
                    'Atractivo: Actividades culturales, concursos de danzas locales andinas y rituales de pago a la Pachamama rodeados de formaciones de roca volcánica gigantescas.',
                    'Termalismo: Se acompaña de visitas a los baños termales medicinales de Calera, con aguas azufradas a más de 60°C.'
                ],
                location='Santuario Nacional de Huayllay',
                latitude=-10.9850,
                longitude=-76.3200
            ),
            CulturalItem(
                id='custom_cruces',
                title='Fiesta de las Cruces',
                subtitle='Devoción y Pirotecnia en las Alturas',
                description='Festividad religiosa andina que viste de gala las capillas de la ciudad con coloridas procesiones, alfombras de flores y espectáculos de fuegos artificiales.',
                image_url='https://images.unsplash.com/photo-1548625361-155de6c7f54d?w=800',
                audio_url='https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3',
                category='Costumbre',
                type='custom',
                details=[
                    'Procesiones: Las cruces de los diferentes barrios y minas se bajan en andas adornadas con platería colonial y mantos bordados.',
                    'Comida Típica: Compartir del tradicional Caldo de Cabeza, pachamancas comunitarias y la infaltable chicha de jora.'
                ],
                location='Parroquia San Miguel y capillas barriales',
                latitude=-10.6885,
                longitude=-76.2545
            ),
        ]
        
        for item in items:
            item.save()
            self.stdout.write(f"Created CulturalItem: {item.title}")

        # 3. Seed Timeline Events
        events = [
            TimelineEvent(
                id='event_discovery',
                year='1630',
                title='El Cerro de Pasco',
                description='Descubrimiento de ricos yacimientos de plata por Juan de Dios Yauri.',
                chart_type='line',
                chart_data=[0.2, 0.4, 0.35, 0.7, 0.6, 0.9, 0.85],
                historical_context='Juan de Dios Yauri descubrió casualmente minerales de plata en la zona al encender una fogata para protegerse del frío. Al día siguiente descubrió plata fundida entre las cenizas. Esto atrajo a mineros locales y peninsulares, marcando el inicio de la explotación a gran escala y convirtiendo la villa en el centro económico más dinámico de la sierra central.'
            ),
            TimelineEvent(
                id='event_titingos',
                year='1785',
                title='Hania de tiitiros',
                description='Época dorada de las celebraciones y desarrollo cultural andino.',
                chart_type='bar',
                chart_data=[0.3, 0.6, 0.45, 0.8, 0.5, 0.7, 0.95],
                historical_context='El término local "Hania de tiitiros" hace alusión a los festivales de cantos y danzas satíricas tempranas, precursoras de la Chonguinada moderna. En este período, las cofradías locales comenzaron a estructurar los bailes de parodia colonial, integrando la vestimenta barroca española con elementos nativos y rituales agrícolas del ande.'
            ),
            TimelineEvent(
                id='event_liberation',
                year='1820',
                title='Cilierto de Pasqueñas',
                description='Consolidación de las tradiciones locales y gesta independentista.',
                chart_type='area',
                chart_data=[0.4, 0.3, 0.6, 0.5, 0.8, 0.7, 0.9],
                historical_context='Cerro de Pasco se constituyó en escenario clave para las fuerzas del General Arenales. El grito libertario en Chaupimarca consolidó el "Cilierto de Pasqueñas", un acuerdo de lealtad comunal donde los ciudadanos financiaban las expediciones libertadoras a cambio del fin de los trabajos forzados de mita minera de los españoles.'
            )
        ]

        for event in events:
            event.save()
            self.stdout.write(f"Created TimelineEvent: {event.title}")

        self.stdout.write(self.style.SUCCESS("Database seeded successfully!"))
