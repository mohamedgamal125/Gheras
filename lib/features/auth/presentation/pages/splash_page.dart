import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const double _logoBox = 176;
  static const double _logoSize = 104;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  Animation<double> _iv(double a, double b, [Curve curve = Curves.easeOut]) =>
      CurvedAnimation(parent: _c, curve: Interval(a, b, curve: curve));

  late final Animation<double> _bg = _iv(0.0, 0.40);
  late final Animation<double> _ring = _iv(0.0, 0.55, Curves.easeInOut);
  late final Animation<double> _pop = _iv(0.10, 0.50, Curves.easeOutBack);
  late final Animation<double> _star = _iv(0.15, 0.55);
  late final Animation<double> _icon = _iv(0.35, 0.60);
  late final Animation<double> _title = _iv(0.50, 0.80);
  late final Animation<double> _tag = _iv(0.65, 0.95);

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _logo() {
    return SizedBox(
      width: _logoBox,
      height: _logoBox,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: _star.value,
            child: Transform.rotate(
              angle: _c.value * math.pi / 4,
              child: CustomPaint(
                size: const Size(_logoBox, _logoBox),
                painter: _StarPainter(
                  color: AppColors.gold500.withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
          Transform.scale(
            scale: 0.7 + 0.3 * _pop.value,
            child: Container(
              width: _logoSize,
              height: _logoSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
              child: CustomPaint(
                painter: _RingPainter(progress: _ring.value),
                child: Center(
                  child: Opacity(
                    opacity: _icon.value,
                    child: const Icon(
                      Icons.auto_stories_rounded,
                      size: _logoSize * 0.5,
                      color: AppColors.gold500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.emerald900,
        body: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            return Stack(
              fit: StackFit.expand,
              children: [
                Opacity(
                  opacity: _bg.value,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0, -0.2),
                        radius: 1.1,
                        colors: [AppColors.emerald700, AppColors.emerald900],
                      ),
                    ),
                  ),
                ),
                Opacity(
                  opacity: _bg.value,
                  child: CustomPaint(
                    painter: IslamicPatternPainter(
                      color: AppColors.gold500.withValues(alpha: 0.10),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      const Spacer(flex: 5),
                      _logo(),
                      const SizedBox(height: 24),
                      Opacity(
                        opacity: _title.value,
                        child: Transform.translate(
                          offset: Offset(0, 16 * (1 - _title.value)),
                          child: Text(
                            'رَفِيقُ الْحِفْظِ',
                            style: GoogleFonts.amiri(
                              fontSize: 46,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ivory,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 64 * _title.value,
                        height: 2,
                        decoration: BoxDecoration(
                          color: AppColors.gold500,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Opacity(
                        opacity: _tag.value,
                        child: Text(
                          'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ.',
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            color: AppColors.gold100,
                          ),
                        ),
                      ),
                      const Spacer(flex: 6),
                      Opacity(
                        opacity: _tag.value,
                        child: const SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.gold500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Gold ring that draws itself clockwise.
class _RingPainter extends CustomPainter {
  final double progress;
  const _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold500
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final rect = (Offset.zero & size).deflate(1);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

/// 8-pointed star outline (two overlapping squares).
class _StarPainter extends CustomPainter {
  final Color color;
  const _StarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final center = size.center(Offset.zero);
    final r = size.width / 2 - 2;

    for (final rot in [math.pi / 4, 0.0]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = rot + i * math.pi / 2;
        final p = center + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.color != color;
}