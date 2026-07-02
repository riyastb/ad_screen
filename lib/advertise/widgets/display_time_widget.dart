import 'dart:async';

import 'package:advertisment_screen/core/responsive/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class DateTimeDisplay extends StatefulWidget {
  final String branchName;
  final Color? headerBackgroundColor;
  final List<Color>? headerBackgroundGradient;
  final Color? branchNameTextColor;
  final Color? clockTextColor;
  final Color? calendarTextColor;
  final String? branchImageAsset;
  final double? branchNameFontSize;
  final double? dateFontSize;
  final double? timeFontSize;

  const DateTimeDisplay({
    super.key,
    this.branchName = 'LARI EXCHANGE',
    this.headerBackgroundColor,
    this.headerBackgroundGradient,
    this.branchNameTextColor,
    this.clockTextColor,
    this.calendarTextColor,
    this.branchImageAsset,
    this.branchNameFontSize,
    this.dateFontSize,
    this.timeFontSize,
  });

  @override
  State<DateTimeDisplay> createState() => _DateTimeDisplayState();
}

class _DateTimeDisplayState extends State<DateTimeDisplay> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final date = DateFormat('dd MMM yyyy').format(_now).toUpperCase();
    final time = DateFormat('hh:mm a').format(_now);
    const navy = Color(0xFF001D3D);
    const deepNavy = Color(0xFF001128);
    const orange = Color(0xFFFF7900);

    return SizedBox(
      height: responsive.getHeight(responsive.isLandscape ? 0.2 : 0.185),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.white,
                    Colors.white.withValues(alpha: 0.94),
                    navy,
                    deepNavy,
                  ],
                  stops: const [0, 0.35, 0.58, 1],
                ),
              ),
            ),
          ),
          CustomPaint(
            painter: _LariHeaderPainter(),
          ),
          Positioned(
            left: responsive.getPadding(24),
            top: responsive.getPadding(20),
            bottom: responsive.getPadding(24),
            width: responsive.width * 0.46,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/lari_big.png',
                  height: responsive.getHeight(0.105),
                  fit: BoxFit.contain,
                  alignment: Alignment.centerLeft,
                ),
                SizedBox(height: responsive.getSpacing(8)),
                Padding(
                  padding: EdgeInsets.only(left: responsive.getPadding(126)),
                  child: Text.rich(
                    TextSpan(
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF07143A),
                        fontSize: responsive.getFontSize(15),
                        fontWeight: FontWeight.w500,
                      ),
                      children: const [
                        TextSpan(text: 'Your '),
                        TextSpan(
                          text: 'Trust.',
                          style: TextStyle(color: orange),
                        ),
                        TextSpan(text: ' Our '),
                        TextSpan(
                          text: 'Priority.',
                          style: TextStyle(color: orange),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: responsive.getPadding(24),
            top: responsive.getPadding(20),
            bottom: responsive.getPadding(18),
            width: responsive.width * 0.43,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DottedMapPainter(),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _DateTimeChip(
                        icon: Icons.calendar_month,
                        label: 'DATE',
                        value: date,
                        valueFontSize: widget.dateFontSize,
                      ),
                      SizedBox(width: responsive.getSpacing(12)),
                      _DateTimeChip(
                        icon: Icons.access_time,
                        label: 'TIME',
                        value: time,
                        valueFontSize: widget.timeFontSize,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateTimeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final double? valueFontSize;

  const _DateTimeChip({
    required this.icon,
    required this.label,
    required this.value,
    this.valueFontSize,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Container(
      width: responsive.width * 0.18,
      padding: EdgeInsets.symmetric(
        horizontal: responsive.getPadding(12),
        vertical: responsive.getPadding(7),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF001128).withValues(alpha: 0.84),
        border: Border.all(color: const Color(0xFFFF7900), width: 1),
        borderRadius: BorderRadius.circular(responsive.getBorderRadius(8)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: responsive.getIconSize(13)),
              SizedBox(width: responsive.getSpacing(4)),
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: responsive.getFontSize(9),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(2)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.robotoMono(
                color: const Color(0xFFFF7900),
                fontSize: valueFontSize ?? responsive.getFontSize(22),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LariHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final orange = Paint()
      ..color = const Color(0xFFFF7900)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final white = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final curve = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.9,
        size.width * 0.62,
        size.height * 0.42,
      );
    canvas.drawPath(curve, orange);

    final whiteSweep = Path()
      ..moveTo(0, size.height * 0.74)
      ..quadraticBezierTo(
        size.width * 0.31,
        size.height * 0.88,
        size.width * 0.58,
        size.height * 0.52,
      )
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(whiteSweep, white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DottedMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = const Color(0xFFFF9700);
    final linePaint = Paint()
      ..color = const Color(0xFFFF7900).withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final clusters = [
      Rect.fromLTWH(size.width * 0.08, size.height * 0.12, size.width * 0.2,
          size.height * 0.28),
      Rect.fromLTWH(size.width * 0.34, size.height * 0.18, size.width * 0.15,
          size.height * 0.22),
      Rect.fromLTWH(size.width * 0.5, size.height * 0.12, size.width * 0.28,
          size.height * 0.25),
      Rect.fromLTWH(size.width * 0.7, size.height * 0.3, size.width * 0.18,
          size.height * 0.22),
      Rect.fromLTWH(size.width * 0.26, size.height * 0.42, size.width * 0.14,
          size.height * 0.26),
    ];

    for (final cluster in clusters) {
      for (double x = cluster.left; x < cluster.right; x += 7) {
        for (double y = cluster.top; y < cluster.bottom; y += 7) {
          final nx = (x - cluster.left) / cluster.width - 0.5;
          final ny = (y - cluster.top) / cluster.height - 0.5;
          if ((nx * nx * 1.7 + ny * ny) < 0.24) {
            canvas.drawCircle(Offset(x, y), 1.6, dotPaint);
          }
        }
      }
    }

    final arcs = [
      Path()
        ..moveTo(size.width * 0.2, size.height * 0.35)
        ..quadraticBezierTo(
          size.width * 0.5,
          0,
          size.width * 0.86,
          size.height * 0.36,
        ),
      Path()
        ..moveTo(size.width * 0.36, size.height * 0.52)
        ..quadraticBezierTo(
          size.width * 0.55,
          size.height * 0.26,
          size.width * 0.77,
          size.height * 0.22,
        ),
    ];
    for (final arc in arcs) {
      canvas.drawPath(arc, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
