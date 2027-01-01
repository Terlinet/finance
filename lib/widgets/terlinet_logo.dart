import 'dart:math' as math;
import 'package:flutter/material.dart';

class TerlineTLogoWidget extends StatefulWidget {
  const TerlineTLogoWidget({super.key, this.scale = 0.75});
  final double scale;

  @override
  State<TerlineTLogoWidget> createState() => _TerlineTLogoWidgetState();
}

class _TerlineTLogoWidgetState extends State<TerlineTLogoWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _logoController;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _logoController,
      builder: (context, child) => _TerlineTLogo(
        width: 180 * widget.scale,
        progress: _logoController.value,
        scale: widget.scale,
      ),
    );
  }
}

class _TerlineTLogo extends StatelessWidget {
  const _TerlineTLogo({
    required this.width,
    required this.progress,
    required this.scale,
  });

  final double width;
  final double progress;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Logo TerlineT',
      child: SizedBox(
        width: width,
        height: 56 * scale,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _MurmurationPainter(progress, scale)),
            ),
            Positioned.fill(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'T',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34 * scale,
                          fontWeight: FontWeight.w100,
                          height: 1,
                        ),
                      ),
                      SizedBox(width: 6 * scale),
                      Text(
                        'E R L I N E',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12 * scale,
                          fontWeight: FontWeight.w200,
                          letterSpacing: 4 * scale,
                        ),
                      ),
                      SizedBox(width: 6 * scale),
                      Text(
                        'T',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34 * scale,
                          fontWeight: FontWeight.w100,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MurmurationPainter extends CustomPainter {
  const _MurmurationPainter(this.progress, this.scale);

  final double progress;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final time = progress * math.pi * 2;
    for (var i = 0; i < 50; i++) {
      final position =
          center +
          Offset(
            math.sin(time + i * 0.4) * math.min(110 * scale, size.width * 0.42),
            math.cos(time + i * 0.6) * math.min(40 * scale, size.height * 0.62),
          );
      final alpha = 0.25 + math.sin(time + i).abs() * 0.3;
      canvas.drawCircle(
        position,
        1.2 * scale,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_MurmurationPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.scale != scale;
}
