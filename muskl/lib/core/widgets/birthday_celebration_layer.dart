import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class BirthdayGreeting {
  const BirthdayGreeting({
    required this.title,
    required this.name,
    required this.message,
    this.isBirthday = false,
  });

  final String title;
  final String name;
  final String message;
  final bool isBirthday;
}

class BirthdayGreetingCard extends StatelessWidget {
  const BirthdayGreetingCard({super.key, required this.greeting});

  final BirthdayGreeting greeting;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.textAccent.withValues(alpha: .2),
              AppColors.surface,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.textAccent.withValues(alpha: .6)),
          boxShadow: [
            BoxShadow(
              color: AppColors.textAccent.withValues(alpha: .10),
              blurRadius: 18,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.textAccent.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                greeting.isBirthday ? Icons.cake_rounded : Icons.celebration,
                color: AppColors.textAccent,
                size: 27,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textAccent,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .2,
                        ),
                  ),
                  if (greeting.name.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      greeting.name,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontSize: 27,
                                height: 1.05,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -.6,
                              ),
                    ),
                  ],
                  if (greeting.message.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      greeting.message,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}

/// Brief birthday greeting shown when the client enters the app.
class BirthdayCelebrationLayer extends StatefulWidget {
  const BirthdayCelebrationLayer({
    super.key,
    required this.greeting,
    required this.child,
  });

  final ValueListenable<BirthdayGreeting?> greeting;
  final Widget child;

  @override
  State<BirthdayCelebrationLayer> createState() =>
      _BirthdayCelebrationLayerState();
}

class _BirthdayCelebrationLayerState extends State<BirthdayCelebrationLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  BirthdayGreeting? _activeGreeting;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _activeGreeting = null);
        }
      });
    widget.greeting.addListener(_onGreetingChanged);
    _onGreetingChanged();
  }

  @override
  void didUpdateWidget(covariant BirthdayCelebrationLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.greeting != widget.greeting) {
      oldWidget.greeting.removeListener(_onGreetingChanged);
      widget.greeting.addListener(_onGreetingChanged);
      _onGreetingChanged();
    }
  }

  void _onGreetingChanged() {
    final greeting = widget.greeting.value;
    if (greeting == null) {
      _animation.stop();
      if (mounted && _activeGreeting != null) {
        setState(() => _activeGreeting = null);
      }
      return;
    }
    if (!mounted) {
      _activeGreeting = greeting;
      _animation.forward(from: 0);
      return;
    }
    setState(() => _activeGreeting = greeting);
    _animation.forward(from: 0);
  }

  @override
  void dispose() {
    widget.greeting.removeListener(_onGreetingChanged);
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_activeGreeting != null)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (context, _) => Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _BirthdayConfettiPainter(
                            progress: _animation,
                          ),
                        ),
                      ),
                      SafeArea(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                            child: Opacity(
                              opacity: (1 - _animation.value * 1.25)
                                  .clamp(0.0, 1.0)
                                  .toDouble(),
                              child: Transform.translate(
                                offset: Offset(0, -12 * _animation.value),
                                child: Container(
                                  constraints:
                                      const BoxConstraints(maxWidth: 440),
                                  padding: EdgeInsets.zero,
                                  child: BirthdayGreetingCard(
                                    greeting: _activeGreeting!,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
}

class _BirthdayConfettiPainter extends CustomPainter {
  _BirthdayConfettiPainter({required this.progress}) : super(repaint: progress);

  final Animation<double> progress;
  static const _colors = [
    Color(0xFF0A4FA8),
    Color(0xFF79AEF0),
    Color(0xFF3EC4D8),
    Color(0xFF58D7E8),
    Color(0xFFB78BFA),
    Color(0xFF74D99F),
  ];
  static final _particles = List.generate(82, (index) {
    final random = math.Random(index * 7919 + 41);
    return _ConfettiParticle(
      x: random.nextDouble(),
      delay: random.nextDouble() * .78,
      size: 4 + random.nextDouble() * 6,
      sway: 8 + random.nextDouble() * 22,
      rotation: random.nextDouble() * math.pi,
      color: _colors[random.nextInt(_colors.length)],
      isCircle: random.nextInt(4) == 0,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final particle in _particles) {
      final elapsed = ((progress.value - particle.delay) / (1 - particle.delay))
          .clamp(0.0, 1.0)
          .toDouble();
      if (elapsed <= 0) continue;
      final x = particle.x * size.width +
          math.sin(elapsed * math.pi * 3 + particle.rotation) * particle.sway;
      final y = -particle.size + elapsed * (size.height + particle.size * 2);
      final fade = (1 - elapsed * .72).clamp(0.0, 1.0).toDouble();
      paint.color = particle.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(particle.rotation + elapsed * math.pi * 5);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: particle.size * .72,
        height: particle.size * 1.55,
      );
      if (particle.isCircle) {
        canvas.drawCircle(Offset.zero, particle.size * .45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BirthdayConfettiPainter oldDelegate) => false;
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.x,
    required this.delay,
    required this.size,
    required this.sway,
    required this.rotation,
    required this.color,
    required this.isCircle,
  });

  final double x;
  final double delay;
  final double size;
  final double sway;
  final double rotation;
  final Color color;
  final bool isCircle;
}
