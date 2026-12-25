import 'package:flutter/material.dart';

import '../../../theme/mano_theme.dart';
import '../../mano_logo_paths.g.dart';
import '../puerta_abierta/door_leaf.dart';
import 'mark_view.dart';
import 'outline_morph.dart';

/// The `m` folding into a house: its arch into the roof, its door into the walls.
class HousePainter extends CustomPainter {
  HousePainter({
    required this.view,
    required this.flame,
    required this.built,
    required this.door,
    required this.swing,
    required this.shade,
  });

  final MarkView view;
  final Color flame;

  /// How much of a house the `m` is, 0 to 1.
  final double built;

  /// How far the house's own door has grown from the floor, 0 to 1.
  final double door;

  /// The angle the house's door has swung by.
  final double swing;

  /// How dark it still is behind the door; without it a white app hides the swing.
  final double shade;

  static const double _middle = 231;
  static const double _floor = 280;

  /// The finished house, roof and all.
  static const Rect house = Rect.fromLTRB(76, -56, 386, _floor);

  static const Rect _doorBounds = Rect.fromLTRB(190, 158, 272, _floor);

  /// The biggest plain rectangle inside the house's door.
  static const Rect doorway = Rect.fromLTRB(191, 192, 271, 279);

  static final Path _door = Path()
    ..addRRect(
      RRect.fromRectAndCorners(
        _doorBounds,
        topLeft: const Radius.circular(41),
        topRight: const Radius.circular(41),
      ),
    );

  static final OutlineMorph _roof = OutlineMorph(
    from: markArch,
    fromMarks: const [
      Offset(1, 279),
      Offset(105, 279),
      Offset(_middle, 146),
      Offset(357, 279),
      Offset(462, 280),
      Offset(_middle, 41),
    ],
    to: softPolygon(const [
      Offset(76, 86),
      Offset(108, 126),
      Offset(_middle, 24),
      Offset(354, 126),
      Offset(386, 86),
      Offset(_middle, -56),
    ], 9),
    toMarks: const [
      Offset(76, 86),
      Offset(108, 126),
      Offset(_middle, 24),
      Offset(354, 126),
      Offset(386, 86),
      Offset(_middle, -56),
    ],
  );

  static final OutlineMorph _walls = OutlineMorph(
    from: manoWordmarkDoor(),
    fromMarks: const [
      Offset(180, 279),
      Offset(282, 280),
      Offset(282, 191),
      Offset(_middle, 185),
      Offset(180, 192),
    ],
    to: softPolygon(_wallCorners, 5),
    toMarks: _wallCorners,
  );

  static const List<Offset> _wallCorners = [
    Offset(134, _floor),
    Offset(328, _floor),
    Offset(328, 138),
    Offset(_middle, 58),
    Offset(134, 138),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final screen = view.visible(size);
    final white = Paint()..color = Colors.white;

    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    view.apply(canvas);

    // Shut: solid, so no hairline of the app shows around the door.
    final ajar = swing > 0;
    if (ajar) {
      canvas.drawRect(
        _doorBounds.inflate(1),
        Paint()..color = ManoColors.scrim.withValues(alpha: shade),
      );
    }
    canvas
      ..drawPath(
        _pierced(Path()..addRect(screen), ajar),
        Paint()..color = flame,
      )
      ..drawPath(_roof.at(built), white)
      // Cut as soon as the door is full size, so no line of wall shows under it.
      ..drawPath(_pierced(_walls.at(built), door >= 1), white);

    if (door > 0) {
      canvas.save();
      if (door < 1) {
        // Grows from the floor, and only ever inside the walls.
        canvas
          ..clipPath(_walls.at(built))
          ..translate(0, (1 - door) * _doorBounds.height);
      }
      DoorLeaf(
        shape: _door,
        bounds: _doorBounds,
        color: flame,
        knobColor: Colors.white,
        crown: 0.34,
      ).paint(canvas, swing);
      canvas.restore();
    }
    canvas.restore();
  }

  /// [path] with the doorway cut out of it, if it is [cut].
  static Path _pierced(Path path, bool cut) =>
      cut ? Path.combine(PathOperation.difference, path, _door) : path;

  @override
  bool shouldRepaint(HousePainter old) =>
      old.view != view ||
      old.flame != flame ||
      old.built != built ||
      old.door != door ||
      old.swing != swing ||
      old.shade != shade;
}
