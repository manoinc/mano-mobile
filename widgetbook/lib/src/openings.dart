import 'package:flutter/material.dart';
import 'package:mano_ui/mano_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import 'sample.dart';

typedef _Opening = Widget Function({
  required Widget child,
  required bool ready,
  String? descriptor,
});

// Every splash direction side by side, to compare on a phone; "Repetir" replays it.
WidgetbookCategory openings() => WidgetbookCategory(
  name: 'Splash directions',
  children: [
    _direction(
      '01 La puerta',
      ({required child, required ready, descriptor}) =>
          ManoOpening(ready: ready, descriptor: descriptor, child: child),
    ),
    _direction(
      '02 El arco que sube',
      ({required child, required ready, descriptor}) =>
          ManoOpeningArco(ready: ready, descriptor: descriptor, child: child),
    ),
    _direction(
      '03 Se prende la luz',
      ({required child, required ready, descriptor}) =>
          ManoOpeningLuz(ready: ready, descriptor: descriptor, child: child),
    ),
    _direction(
      '04 De la esquina',
      ({required child, required ready, descriptor}) => ManoOpeningEsquina(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    _direction(
      '05 Toc, toc',
      ({required child, required ready, descriptor}) =>
          ManoOpeningToc(ready: ready, descriptor: descriptor, child: child),
    ),
    _direction(
      '06 Cortina',
      ({required child, required ready, descriptor}) => ManoOpeningCortina(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    _direction(
      '07 Bloque a bloque',
      ({required child, required ready, descriptor}) => ManoOpeningBloques(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    _direction(
      '08 La fachada',
      ({required child, required ready, descriptor}) => ManoOpeningFachada(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    _direction(
      '09 Trazo',
      ({required child, required ready, descriptor}) =>
          ManoOpeningTrazo(ready: ready, descriptor: descriptor, child: child),
    ),
    _direction(
      '10 El timbre',
      ({required child, required ready, descriptor}) =>
          ManoOpeningTimbre(ready: ready, descriptor: descriptor, child: child),
    ),
    _direction(
      '11 Baldosas',
      ({required child, required ready, descriptor}) => ManoOpeningBaldosas(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
    _direction(
      '12 Mano a mano',
      ({required child, required ready, descriptor}) => ManoOpeningManoAMano(
        ready: ready,
        descriptor: descriptor,
        child: child,
      ),
    ),
  ],
);

WidgetbookComponent _direction(String name, _Opening build) => component(name, {
  'Mano': (context) => _Replay(
    builder: (key) => KeyedSubtree(
      key: key,
      child: build(
        ready: context.knobs.boolean(label: 'Ready', initialValue: true),
        child: const Center(child: Text('Inicio')),
      ),
    ),
  ),
  'Mano Profesionales': (context) => _Replay(
    builder: (key) => KeyedSubtree(
      key: key,
      child: build(
        ready: context.knobs.boolean(label: 'Ready', initialValue: true),
        descriptor: 'Profesionales',
        child: const Center(child: Text('Inicio')),
      ),
    ),
  ),
});

class _Replay extends StatefulWidget {
  const _Replay({required this.builder});

  final Widget Function(Key key) builder;

  @override
  State<_Replay> createState() => _ReplayState();
}

class _ReplayState extends State<_Replay> {
  int _run = 0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: widget.builder(ValueKey(_run))),
      Positioned(
        right: 16,
        bottom: 16,
        child: SafeArea(
          child: TextButton(
            onPressed: () => setState(() => _run++),
            child: const Text('Repetir'),
          ),
        ),
      ),
    ],
  );
}
