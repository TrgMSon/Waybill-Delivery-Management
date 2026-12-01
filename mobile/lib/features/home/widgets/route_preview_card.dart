import 'package:flutter/material.dart';

import 'home_colors.dart';

class RoutePreviewCard extends StatelessWidget {
  const RoutePreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFE8EEF3),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _MapPatternPainter()),
          ),
          const Positioned(
            left: 18,
            top: 17,
            child: _MapLabel(text: 'Điểm lấy hàng', color: HomeColors.blue),
          ),
          const Positioned(
            right: 16,
            bottom: 17,
            child: _MapLabel(text: 'Điểm giao hàng', color: Color(0xFFFF6B6B)),
          ),
          Positioned(
            left: 78,
            top: 67,
            child: Transform.rotate(
              angle: 0.45,
              child: Container(
                width: 90,
                height: 3,
                decoration: BoxDecoration(
                  color: HomeColors.blue,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          Positioned(
            left: 112,
            top: 57,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(color: Color(0x1A172B4D), blurRadius: 8),
                ],
              ),
              child: const Icon(
                Icons.two_wheeler,
                color: HomeColors.blue,
                size: 20,
              ),
            ),
          ),
          Positioned(
            right: 13,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                '2.4 km  •  12 phút',
                style: TextStyle(
                  color: HomeColors.navy,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapLabel extends StatelessWidget {
  const _MapLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        boxShadow: const [BoxShadow(color: Color(0x12172B4D), blurRadius: 8)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on, color: color, size: 13),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: HomeColors.navy,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPatternPainter extends CustomPainter {
  const _MapPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final narrowRoadPaint = Paint()
      ..color = const Color(0xFFD7E1E9)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final roads = [
      Path()
        ..moveTo(-15, size.height * 0.75)
        ..quadraticBezierTo(
          size.width * 0.28,
          size.height * 0.58,
          size.width * 0.42,
          size.height * 0.72,
        )
        ..quadraticBezierTo(
          size.width * 0.68,
          size.height * 0.92,
          size.width + 15,
          size.height * 0.42,
        ),
      Path()
        ..moveTo(size.width * 0.28, -10)
        ..quadraticBezierTo(
          size.width * 0.38,
          size.height * 0.38,
          size.width * 0.22,
          size.height + 10,
        ),
      Path()
        ..moveTo(size.width * 0.72, -10)
        ..quadraticBezierTo(
          size.width * 0.55,
          size.height * 0.45,
          size.width * 0.76,
          size.height + 10,
        ),
    ];

    for (final road in roads) {
      canvas.drawPath(road, roadPaint);
      canvas.drawPath(road, narrowRoadPaint);
    }

    final blockPaint = Paint()..color = const Color(0xFFDDE8DF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.48, 12, 42, 20),
        const Radius.circular(5),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.48, size.height - 34, 52, 18),
        const Radius.circular(5),
      ),
      blockPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MapPatternPainter oldDelegate) => false;
}
