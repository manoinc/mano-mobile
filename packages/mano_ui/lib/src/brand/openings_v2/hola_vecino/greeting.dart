import 'package:flutter/material.dart';

import '../../../theme/mano_motion.dart';
import '../../../theme/mano_theme.dart';
import '../../mano_doorway.dart';
import '../../mano_logo_paths.g.dart';
import '../../openings/arco/opening_stage.dart';
import 'outline_morph.dart';

/// The `m` ducks, "Hola" is typed in its place, and the `o` becomes its door.
class Greeting extends StatelessWidget {
  const Greeting({required this.clock, super.key});

  final OpeningClock clock;

  /// When the `m` is whole again, and exactly the launch frame.
  static const int wholeAt = 940;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _GreetingPainter(
      clock: clock,
      flame: context.palette.flame,
      style: Theme.of(context).textTheme.displayLarge!
          .copyWith(color: Colors.white, fontSize: _GreetingPainter.fontSize),
    ),
  );
}

class _GreetingPainter extends CustomPainter {
  _GreetingPainter({
    required this.clock,
    required this.flame,
    required this.style,
  });

  final OpeningClock clock;
  final Color flame;
  final TextStyle style;

  /// Big enough for the greeting to weigh what the `m` weighs.
  static const double fontSize = 72;

  /// When the first key is pressed, and the time between keys.
  static const int _typing = 110;
  static const int _key = 75;
  static const int _press = 90;

  /// When the greeting gives way to the door, and the arch around it.
  static const int _leaves = 540;
  static const int _lands = 880;
  static const int _archFrom = 760;

  /// The `o` inside its own advance, in ems: side bearing, height, overshoot.
  static const double _bearing = 0.04;
  static const double _height = 0.585;
  static const double _overshoot = 0.012;

  static const double _caretWidth = 4;
  static const double _caretHeight = 0.74 * fontSize;

  static final Path _door = manoWordmarkDoor();
  static final Path _arch = Path.combine(
    PathOperation.difference,
    manoWordmarkM(),
    _door,
  );
  static final Rect _oBounds = manoWordmarkO().getBounds();
  static final OutlineMorph _morph = OutlineMorph(manoWordmarkO(), _door);
  static final Path _counter =
      manoWordmarkO().computeMetrics().last.extractPath(0, double.infinity)
        ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = flame);
    if (size.isEmpty) return;
    final camera = DoorCamera(screen: size, letters: 0, open: 0);
    final floor = camera.project(Offset.zero & kManoWordmarkSize).bottom;

    final ducked = ManoMotion.exit.transform(clock.arriving(0, _typing));
    if (ducked < 1) {
      _standing(canvas, camera, floor, manoWordmarkM(), 1 - ducked);
      return;
    }

    _greet(canvas, size, camera, floor);
    final arch = ManoMotion.entrance.transform(
      clock.arriving(_archFrom, Greeting.wholeAt),
    );
    if (arch > 0) _standing(canvas, camera, floor, _arch, arch);
  }

  /// [path] of the `m`, only [tall] of its height, with its feet on the floor.
  void _standing(
    Canvas canvas,
    DoorCamera camera,
    double floor,
    Path path,
    double tall,
  ) => canvas
    ..save()
    ..translate(camera.origin.dx, floor)
    ..scale(camera.scale, camera.scale * tall)
    ..translate(0, -kManoWordmarkSize.height)
    ..drawPath(path, Paint()..color = Colors.white)
    ..restore();

  void _greet(Canvas canvas, Size size, DoorCamera camera, double floor) {
    final letters = [for (final letter in 'Hola'.split('')) _type(letter)];
    final width = letters.fold(0.0, (sum, letter) => sum + letter.width);
    final gone = ManoMotion.exit.transform(
      clock.arriving(_leaves, _leaves + 130),
    );

    var x = (size.width - width) / 2;
    var caret = x;
    for (final (i, letter) in letters.indexed) {
      final pressed = clock.arriving(
        _typing + i * _key,
        _typing + i * _key + _press,
      );
      final seat = Offset(x, floor);
      x += letter.width;
      if (pressed <= 0) continue;
      caret = x;

      final settle = ManoMotion.entrance.transform(pressed);
      if (i == 1) {
        _paintO(canvas, camera, seat, letter.width, settle);
      } else if (gone < 1) {
        _paintLetter(canvas, letter, seat, settle * (1 - gone));
      }
    }
    if (clock.arrived < _leaves) {
      canvas.drawRRect(
        RRect.fromLTRBR(
          caret + _caretWidth,
          floor - _caretHeight,
          caret + _caretWidth * 2,
          floor,
          const Radius.circular(_caretWidth / 2),
        ),
        Paint()..color = Colors.white,
      );
    }
    for (final letter in letters) {
      letter.dispose();
    }
  }

  TextPainter _type(String letter) => TextPainter(
    text: TextSpan(text: letter, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  /// A letter growing out of the floor as it is typed, and back into it.
  void _paintLetter(Canvas canvas, TextPainter letter, Offset seat, double up) {
    final baseline = letter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    canvas
      ..save()
      ..translate(seat.dx, seat.dy)
      ..scale(1, up);
    letter.paint(canvas, Offset(0, -baseline));
    canvas.restore();
  }

  /// The logo's own `o`, seated in the word, then on its way to being the door.
  void _paintO(
    Canvas canvas,
    DoorCamera camera,
    Offset seat,
    double advance,
    double up,
  ) {
    final t = ManoMotion.travel.transform(clock.arriving(_leaves, _lands));
    final o = Rect.fromLTRB(
      seat.dx + _bearing * fontSize,
      seat.dy - (_height - _overshoot) * fontSize,
      seat.dx + advance - _bearing * fontSize,
      seat.dy + _overshoot * fontSize,
    );
    final door = camera.project(_door.getBounds());
    final now = Rect.lerp(o, door, t)!;
    final shape = Rect.lerp(_oBounds, _door.getBounds(), t)!;

    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(_morph.at(t), Offset.zero);
    // The hole closes on its own centre well before the door lands.
    final hole = (1 - t * 1.6).clamp(0.0, 1.0);
    if (hole > 0) {
      final from = _counter.getBounds().center;
      final to = shape.center;
      ring.addPath(
        _counter.transform(
          (Matrix4.translationValues(to.dx, to.dy, 0)
                ..scaleByDouble(hole, hole, 1, 1)
                ..translateByDouble(-from.dx, -from.dy, 0, 1))
              .storage,
        ),
        Offset.zero,
      );
    }

    canvas
      ..save()
      ..translate(now.left, seat.dy + (now.bottom - seat.dy) * up)
      ..scale(now.width / shape.width, now.height / shape.height * up)
      ..translate(-shape.left, -shape.bottom)
      ..drawPath(ring, Paint()..color = Colors.white)
      ..restore();
  }

  @override
  bool shouldRepaint(_GreetingPainter old) =>
      old.clock.arrived != clock.arrived ||
      old.flame != flame ||
      old.style != style;
}
