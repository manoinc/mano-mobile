import 'package:flutter/material.dart';

import '../theme/mano_motion.dart';
import '../theme/mano_theme.dart';

/// One of the ordinary destinations on [ManoBottomNavBar].
///
/// Just an icon and a label -- the bar decides colour and position, and the
/// screen decides what the tap means.
@immutable
class ManoNavItem {
  const ManoNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// The app's bottom bar: destinations spread evenly.
class ManoBottomNavBar extends StatelessWidget {
  const ManoBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final List<ManoNavItem> items;

  /// Index into [items].
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _item(context, i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int index) {
    final item = items[index];
    final selected = index == currentIndex;
    final color = selected ? ManoColors.flame : context.palette.faint;

    return _TappableNavItem(
      onTap: () => onTap(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, color: color),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// An item's hit area: a ripple that spreads and fades like a drop
/// landing on still water -- rather than the
/// platform's own ink splash, which reads as a hard-edged square once it hits
/// the narrow column each item sits in.
class _TappableNavItem extends StatefulWidget {
  const _TappableNavItem({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_TappableNavItem> createState() => _TappableNavItemState();
}

class _TappableNavItemState extends State<_TappableNavItem>
    with TickerProviderStateMixin {
  bool _down = false;

  late final AnimationController _rippleController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  void _handleTap() {
    _rippleController.forward(from: 0);
    widget.onTap();
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: ManoMotion.quick,
          curve: ManoMotion.entrance,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ManoSpacing.sm),
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                AnimatedBuilder(
                  animation: _rippleController,
                  builder: (context, _) {
                    final t = _rippleController.value;
                    if (t <= 0 || t >= 1) return const SizedBox.shrink();
                    final eased = Curves.easeOut.transform(t);
                    final diameter = 12 + eased * 44;
                    return Opacity(
                      opacity: (1 - t).clamp(0.0, 1.0),
                      child: Container(
                        key: const Key('mano-nav-item-ripple'),
                        width: diameter,
                        height: diameter,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ManoColors.flame.withValues(alpha: 0.18),
                        ),
                      ),
                    );
                  },
                ),
                widget.child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
