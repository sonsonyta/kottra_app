import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:kottra_app/screens/management/management_widgets.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';

class PillNavItem {
  const PillNavItem({required this.icon, required this.label, this.badge = 0});

  final IconData icon;
  final String label;

  /// Count shown over the icon; hidden when 0.
  final int badge;
}

/// Floating glass bottom navigation in the style of iOS 26 / Telegram. The
/// selected tab sits under a grey pill which, when it moves, lifts into a clear
/// lens that magnifies and tints whatever it passes over. Tap a tab, or drag
/// the lens to it.
///
/// Use with `Scaffold.extendBody: true` so the page scrolls behind it. The
/// Scaffold then reports the bar's height as the body's bottom
/// `MediaQuery.padding`; scrollables must add it to their own padding.
class PillBottomNav extends StatefulWidget {
  const PillBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<PillNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  State<PillBottomNav> createState() => _PillBottomNavState();
}

const double _height = 62;
const double _inset = 4;
const _radius = BorderRadius.all(Radius.circular(_height / 2));

/// Room around the bar for the lifted lens, which is taller than the bar.
const double _overscan = 12;

class _PillBottomNavState extends State<PillBottomNav>
    with TickerProviderStateMixin {
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 320,
    ratio: 0.82,
  );

  static Future<ui.FragmentProgram>? _program;

  /// Lens position in tabs: 0 is over the first, 1 over the second, …
  late final _position = AnimationController.unbounded(
    vsync: this,
    value: widget.currentIndex.toDouble(),
  );

  /// 0 = flat grey pill, 1 = raised glass lens.
  late final _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 130),
    reverseDuration: const Duration(milliseconds: 260),
  );
  late final _motion = Listenable.merge([_position, _lift]);

  final _snapshot = SnapshotController(allowSnapshotting: true);
  ui.FragmentShader? _shader;
  late double _target = widget.currentIndex.toDouble();
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _motion.addListener(_settleOnArrival);
    // iOS only: on Android's OpenGL backend a custom shader can read the
    // snapshot upside down. There the lens still magnifies, without the bend.
    if (defaultTargetPlatform == TargetPlatform.iOS) _loadShader();
  }

  Future<void> _loadShader() async {
    try {
      final program = await (_program ??= ui.FragmentProgram.fromAsset(
        'shaders/glass_lens.frag',
      ));
      if (mounted) setState(() => _shader = program.fragmentShader());
    } catch (e) {
      debugPrint('Glass lens shader unavailable: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _snapshot.clear(); // Theme or text size may have changed.
  }

  @override
  void didUpdateWidget(PillBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    _snapshot.clear();
    if (oldWidget.currentIndex != widget.currentIndex && !_pressed) {
      _moveTo(widget.currentIndex.toDouble());
    }
  }

  @override
  void dispose() {
    _position.dispose();
    _lift.dispose();
    _snapshot.dispose();
    _shader?.dispose();
    super.dispose();
  }

  void _moveTo(double target) {
    if (target == _target && _position.value == target) return;
    _target = target;
    if (MediaQuery.disableAnimationsOf(context)) {
      _position.value = target;
      return;
    }
    _lift.forward();
    _position.animateWith(
      SpringSimulation(_spring, _position.value, target, _position.velocity),
    );
  }

  /// Lowers the lens once it is up, let go of and (nearly) at its tab.
  void _settleOnArrival() {
    if (!_pressed &&
        _lift.isCompleted &&
        (_position.value - _target).abs() < 0.06) {
      _lift.reverse();
    }
  }

  void _press(double target) {
    _pressed = true;
    if (!MediaQuery.disableAnimationsOf(context)) _lift.forward();
    _moveTo(target);
  }

  void _release(int index) {
    _pressed = false;
    _moveTo(index.toDouble());
    _settleOnArrival();
    if (index != widget.currentIndex) widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    // The iOS home indicator only needs part of its inset; Android's may hold
    // real buttons, so stay fully above it.
    final bottom = Theme.of(context).platform == TargetPlatform.iOS
        ? math.max(12.0, inset - 12)
        : inset + 10;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, bottom),
      child: Align(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SizedBox(
            height: _height,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    _buildBar(context, constraints.maxWidth),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBar(BuildContext context, double width) {
    final c = appColors(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final last = widget.items.length - 1;
    final tabWidth = (width - _inset * 2) / widget.items.length;

    double positionAt(double dx) =>
        ((dx - _inset) / tabWidth - 0.5).clamp(0.0, last.toDouble());
    int tabAt(double dx) => positionAt(dx).round();

    _Lens lens() => _Lens.at(
      position: _position.value,
      velocity: _position.velocity,
      lift: _lift.value,
      tabWidth: tabWidth,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true, // Each tab has its own semantics.
      onTapDown: (d) => _press(tabAt(d.localPosition.dx).toDouble()),
      onTapUp: (d) => _release(tabAt(d.localPosition.dx)),
      onTapCancel: () => _release(widget.currentIndex),
      onHorizontalDragStart: (d) => _press(positionAt(d.localPosition.dx)),
      onHorizontalDragUpdate: (d) => _press(positionAt(d.localPosition.dx)),
      onHorizontalDragEnd: (_) => _release(_target.round()),
      onHorizontalDragCancel: () => _release(widget.currentIndex),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: _Glass(colors: c, isDark: isDark)),
          // The tabs, except where the lens is.
          Positioned.fill(
            child: ClipPath(
              clipper: _OutsideLens(lens, _motion),
              child: _buildTabs(c, c.textPrimary),
            ),
          ),
          // The same tabs in the active colour, seen only through the lens.
          Positioned.fill(
            left: -_overscan,
            top: -_overscan,
            right: -_overscan,
            bottom: -_overscan,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: SnapshotWidget(
                  controller: _snapshot,
                  painter: _LensPainter(
                    lens: lens,
                    motion: _motion,
                    shader: _shader,
                    isDark: isDark,
                    restColor: c.textPrimary.withValues(
                      alpha: isDark ? 0.14 : 0.09,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(_overscan),
                    child: _buildTabs(c, c.primary),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(AppColors c, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _inset),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, item) in widget.items.indexed)
            Expanded(
              child: Semantics(
                container: true,
                button: true,
                selected: i == widget.currentIndex,
                onTap: () => widget.onTap(i),
                child: _Tab(item: item, color: color, colors: c),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.color, required this.colors});

  final PillNavItem item;
  final Color color;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(item.icon, size: 26, color: color),
              if (item.badge > 0)
                PositionedDirectional(
                  start: 16,
                  top: -4,
                  child: CountBadge(count: item.badge, color: colors),
                ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              item.label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The bar itself: blurred page, translucent fill, bright rim, soft shadow.
class _Glass extends StatelessWidget {
  const _Glass({required this.colors, required this.isDark});

  final AppColors colors;
  final bool isDark;

  /// Tuned against Telegram's bar.
  static const double _blur = 3;

  /// How far the page's light and dark fade into the bar: 1 hides them.
  static const double _opacity = 0.82;

  /// How much of the page's colour shows through. Well above `1 - _opacity`,
  /// so text behind the bar turns faint while colours stay vivid.
  static const double _vibrancy = 0.78;

  static ColorFilter _tint(Color surface) {
    const r = 0.2126, g = 0.7152, b = 0.0722; // Luminance weights.
    const k = 1 - _opacity - _vibrancy;
    const v = _vibrancy;
    double base(double channel) => channel * _opacity * 255;
    return ColorFilter.matrix([
      k * r + v, k * g, k * b, 0, base(surface.r), //
      k * r, k * g + v, k * b, 0, base(surface.g), //
      k * r, k * g, k * b + v, 0, base(surface.b), //
      0, 0, 0, 1, 0, //
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          // Outer only, so it doesn't darken the see-through bar.
          BoxShadow(
            color: Color(0x29000000),
            blurRadius: 20,
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.compose(
            outer: _tint(colors.surface),
            inner: ui.ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: _radius,
              border: Border.all(
                color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The lens's shape at one moment, in the bar's coordinates.
class _Lens {
  const _Lens(this.shape, this.lift);

  factory _Lens.at({
    required double position,
    required double velocity,
    required double lift,
    required double tabWidth,
  }) {
    final raised = Curves.easeOut.transform(lift);
    // Longer and thinner the faster it goes.
    final stretch = math.min(velocity.abs() * 0.02, 0.2) * raised;
    final rect = Rect.fromCenter(
      center: Offset(_inset + (position + 0.5) * tabWidth, _height / 2),
      width: tabWidth * (1 + stretch) + 18 * raised,
      height: (_height - _inset * 2 + 14 * raised) * (1 - stretch * 0.4),
    );
    return _Lens(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.shortestSide / 2)),
      raised,
    );
  }

  final RRect shape;
  final double lift;

  double get zoom => 1 + 0.12 * lift;
}

class _OutsideLens extends CustomClipper<Path> {
  _OutsideLens(this.lens, Listenable motion) : super(reclip: motion);

  final _Lens Function() lens;

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect((Offset.zero & size).inflate(_overscan))
    ..addRRect(lens().shape);

  @override
  bool shouldReclip(_OutsideLens oldClipper) => true;
}

class _LensPainter extends SnapshotPainter {
  _LensPainter({
    required this.lens,
    required this.motion,
    required this.shader,
    required this.isDark,
    required this.restColor,
  }) {
    motion.addListener(notifyListeners);
  }

  final _Lens Function() lens;
  final Listenable motion;
  final ui.FragmentShader? shader;
  final bool isDark;
  final Color restColor;

  @override
  void dispose() {
    motion.removeListener(notifyListeners);
    super.dispose();
  }

  @override
  void paintSnapshot(
    PaintingContext context,
    Offset offset,
    Size size,
    ui.Image image,
    Size sourceSize,
    double pixelRatio,
  ) {
    final lens = this.lens();
    final shape = lens.shape.shift(const Offset(_overscan, _overscan));
    final canvas = context.canvas
      ..save()
      ..translate(offset.dx, offset.dy);

    _paintBody(canvas, shape, lens.lift);

    canvas
      ..save()
      ..clipRRect(shape);
    final shader = this.shader;
    if (shader != null) {
      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, shape.center.dx)
        ..setFloat(3, shape.center.dy)
        ..setFloat(4, shape.width / 2)
        ..setFloat(5, shape.height / 2)
        ..setFloat(6, lens.lift)
        ..setFloat(7, lens.zoom)
        ..setImageSampler(0, image, filterQuality: FilterQuality.medium);
      canvas.drawRect(shape.outerRect, Paint()..shader = shader);
    } else {
      canvas
        ..translate(shape.center.dx, shape.center.dy)
        ..scale(lens.zoom)
        ..translate(-shape.center.dx, -shape.center.dy)
        ..drawImageRect(
          image,
          Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
          Offset.zero & size,
          Paint()..filterQuality = FilterQuality.medium,
        );
    }
    canvas.restore();

    if (lens.lift > 0) _paintRim(canvas, shape, lens.lift);
    canvas.restore();
  }

  /// Grey pill at rest, fading to clear glass with a shadow when raised.
  void _paintBody(Canvas canvas, RRect shape, double lift) {
    if (lift > 0) {
      canvas.drawRRect(
        shape,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.16 * lift)
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 5),
      );
    }
    final glass = Colors.white.withValues(alpha: isDark ? 0.07 : 0.4);
    canvas.drawRRect(
      shape,
      Paint()..color = Color.lerp(restColor, glass, lift)!,
    );
  }

  void _paintRim(Canvas canvas, RRect shape, double lift) {
    final rect = shape.outerRect;
    Color white(double a) => Colors.white.withValues(alpha: a * lift);
    Color black(double a) => Colors.black.withValues(alpha: a * lift);
    // Shade just inside the edge gives the glass its thickness …
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = black(isDark ? 0.3 : 0.13)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      )
      ..restore()
      // … and light catches two opposite corners of the rim.
      ..drawRRect(
        shape.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [white(0.6), white(0.12), white(0.12), white(0.45)]
                : [white(1), white(0.5), white(0.5), white(1)],
            stops: const [0, 0.35, 0.65, 1],
          ).createShader(rect),
      );
  }

  /// Only used where snapshots are unavailable: the tabs, unmagnified.
  @override
  void paint(
    PaintingContext context,
    Offset offset,
    Size size,
    PaintingContextCallback painter,
  ) {
    final shape = lens().shape.shift(const Offset(_overscan, _overscan));
    context.canvas.drawRRect(shape.shift(offset), Paint()..color = restColor);
    context.pushClipRRect(
      true,
      offset,
      Offset.zero & size,
      shape,
      painter,
    );
  }

  @override
  bool shouldRepaint(_LensPainter oldPainter) => true;
}
