import 'package:mano_ui/mano_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import 'openings.dart';

// The second round of splash directions (docs/design/splash-directions-v2.md).
WidgetbookCategory openingsV2() => WidgetbookCategory(
  name: 'Splash directions v2',
  children: [
    direction(
      '13 La puerta se vuelve casa',
      ({required child, required ready, descriptor}) => ManoOpeningPuertaCasa(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '14 La llave',
      ({required child, required ready, descriptor}) =>
          ManoOpeningLlave(ready: ready, descriptor: descriptor, child: child),
    ),
    direction(
      '15 Puerta en perspectiva',
      ({required child, required ready, descriptor}) =>
          ManoOpeningPuertaAbierta(
            ready: ready,
            descriptor: descriptor,
            child: child,
          ),
    ),
    direction(
      '16 La mirilla',
      ({required child, required ready, descriptor}) => ManoOpeningMirilla(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '17 Luz por la rendija',
      ({required child, required ready, descriptor}) => ManoOpeningRendija(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '18 Arcos apilados',
      ({required child, required ready, descriptor}) =>
          ManoOpeningArcosApilados(
            ready: ready,
            descriptor: descriptor,
            child: child,
          ),
    ),
    direction(
      '19 Del arco al pin',
      ({required child, required ready, descriptor}) => ManoOpeningArcoPin(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '20 El puente',
      ({required child, required ready, descriptor}) =>
          ManoOpeningPuente(ready: ready, descriptor: descriptor, child: child),
    ),
    direction(
      '21 Amanecer',
      ({required child, required ready, descriptor}) => ManoOpeningAmanecer(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '22 Arco elástico',
      ({required child, required ready, descriptor}) => ManoOpeningArcoElastico(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '23 Toc con ondas',
      ({required child, required ready, descriptor}) =>
          ManoOpeningOndas(ready: ready, descriptor: descriptor, child: child),
    ),
    direction(
      '24 El martillo',
      ({required child, required ready, descriptor}) => ManoOpeningMartillo(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '25 Llave inglesa',
      ({required child, required ready, descriptor}) => ManoOpeningLlaveInglesa(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '26 Rebote',
      ({required child, required ready, descriptor}) =>
          ManoOpeningRebote(ready: ready, descriptor: descriptor, child: child),
    ),
    direction(
      '27 La mano que saluda',
      ({required child, required ready, descriptor}) =>
          ManoOpeningHola(ready: ready, descriptor: descriptor, child: child),
    ),
    direction(
      '28 Del punto a la m',
      ({required child, required ready, descriptor}) =>
          ManoOpeningPuntoM(ready: ready, descriptor: descriptor, child: child),
    ),
    direction(
      '29 Oficio tras oficio',
      ({required child, required ready, descriptor}) => ManoOpeningOficios(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '30 Burbujas',
      ({required child, required ready, descriptor}) => ManoOpeningBurbujas(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '31 La gota',
      ({required child, required ready, descriptor}) =>
          ManoOpeningGota(ready: ready, descriptor: descriptor, child: child),
    ),
    direction(
      '32 Origami',
      ({required child, required ready, descriptor}) => ManoOpeningOrigami(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '33 La cuadra',
      ({required child, required ready, descriptor}) =>
          ManoOpeningCuadra(ready: ready, descriptor: descriptor, child: child),
    ),
    direction(
      '34 Casa por dentro',
      ({required child, required ready, descriptor}) =>
          ManoOpeningCasaIsometrica(
            ready: ready,
            descriptor: descriptor,
            child: child,
          ),
    ),
    direction(
      '35 Caja de herramientas',
      ({required child, required ready, descriptor}) =>
          ManoOpeningCajaHerramientas(
            ready: ready,
            descriptor: descriptor,
            child: child,
          ),
    ),
    direction(
      '36 Ventanas encendidas',
      ({required child, required ready, descriptor}) => ManoOpeningVentanas(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '37 El rodillo',
      ({required child, required ready, descriptor}) => ManoOpeningRodillo(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '38 Palabra por palabra',
      ({required child, required ready, descriptor}) => ManoOpeningPalabras(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '39 Hola, vecino',
      ({required child, required ready, descriptor}) => ManoOpeningHolaVecino(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '40 Hecho a mano',
      ({required child, required ready, descriptor}) => ManoOpeningHechoAMano(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '41 Respiro',
      ({required child, required ready, descriptor}) => ManoOpeningRespiro(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    direction(
      '42 El mapa',
      ({required child, required ready, descriptor}) =>
          ManoOpeningMapa(ready: ready, descriptor: descriptor, child: child),
    ),
  ],
);
