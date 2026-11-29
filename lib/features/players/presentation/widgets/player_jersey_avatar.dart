import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/app_theme.dart';

class PlayerJerseyAvatar extends StatelessWidget {
  const PlayerJerseyAvatar({
    super.key,
    required this.width,
    required this.height,
    this.photoUrl,
    this.teamName,
    this.teamLogoUrl,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
  });

  final double width;
  final double height;
  final String? photoUrl;
  final String? teamName;
  final String? teamLogoUrl;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final imageUrl = photoUrl?.trim();
    final placeholder = _JerseyPlaceholder(
      width: width,
      height: height,
      teamName: teamName,
      teamLogoUrl: teamLogoUrl,
      borderRadius: borderRadius,
    );
    if (imageUrl == null || imageUrl.isEmpty) return placeholder;

    return ClipRRect(
      borderRadius: borderRadius,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        placeholder: (_, _) => placeholder,
        errorWidget: (_, _, _) => placeholder,
      ),
    );
  }
}

class _JerseyPlaceholder extends StatelessWidget {
  const _JerseyPlaceholder({
    required this.width,
    required this.height,
    required this.teamName,
    required this.teamLogoUrl,
    required this.borderRadius,
  });

  final double width;
  final double height;
  final String? teamName;
  final String? teamLogoUrl;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final name = teamName?.trim() ?? '';
    final logo = teamLogoUrl?.trim() ?? '';
    final color = _teamColor(name);
    final badgeSize = math.min(width, height) * 0.3;

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.52),
                AppColors.surface,
                const Color(0xFF10111C),
              ],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _JerseyPainter(color)),
              Positioned(
                left: width * 0.35,
                top: height * 0.4,
                width: badgeSize,
                height: badgeSize,
                child: _TeamBadge(
                  logoUrl: logo,
                  label: _teamLabel(name),
                  size: badgeSize,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Color _teamColor(String teamName) {
    if (teamName.isEmpty) return AppColors.primary;
    var hash = 0;
    for (final unit in teamName.toLowerCase().codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    final hue = (hash % 360).toDouble();
    return HSLColor.fromAHSL(1, hue, 0.68, 0.47).toColor();
  }

  static String _teamLabel(String name) {
    if (name.isEmpty) return 'MPL';
    final words = name
        .split(RegExp(r'[\s-]+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.length > 1) {
      return words.take(3).map((word) => word[0]).join().toUpperCase();
    }
    return String.fromCharCodes(name.runes.take(3)).toUpperCase();
  }
}

class _TeamBadge extends StatelessWidget {
  const _TeamBadge({
    required this.logoUrl,
    required this.label,
    required this.size,
    required this.color,
  });

  final String logoUrl;
  final String label;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textSize = (size * 0.38).clamp(7.0, 18.0);
    final fallback = Center(
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.clip,
        style: TextStyle(
          color: Colors.white,
          fontSize: textSize,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
        borderRadius: BorderRadius.circular(size * 0.16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: size * 0.2,
          ),
        ],
      ),
      child: logoUrl.isEmpty
          ? fallback
          : CachedNetworkImage(
              imageUrl: logoUrl,
              fit: BoxFit.contain,
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}

class _JerseyPainter extends CustomPainter {
  const _JerseyPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final jersey = Path()
      ..moveTo(width * 0.36, height * 0.07)
      ..lineTo(width * 0.44, height * 0.035)
      ..lineTo(width * 0.56, height * 0.035)
      ..lineTo(width * 0.64, height * 0.07)
      ..lineTo(width * 0.81, height * 0.12)
      ..lineTo(width * 0.99, height * 0.28)
      ..lineTo(width * 0.84, height * 0.49)
      ..lineTo(width * 0.71, height * 0.4)
      ..lineTo(width * 0.71, height * 0.96)
      ..lineTo(width * 0.29, height * 0.96)
      ..lineTo(width * 0.29, height * 0.4)
      ..lineTo(width * 0.16, height * 0.49)
      ..lineTo(width * 0.01, height * 0.28)
      ..lineTo(width * 0.19, height * 0.12)
      ..close();

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.34)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(
      jersey.shift(Offset(width * 0.015, height * 0.025)),
      shadowPaint,
    );

    final jerseyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color.withValues(alpha: 0.98), color.withValues(alpha: 0.52)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(jersey, jerseyPaint);

    canvas.save();
    canvas.clipPath(jersey);
    final stripePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(width * 0.33, 0, width * 0.045, height),
      stripePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(width * 0.625, 0, width * 0.045, height),
      stripePaint,
    );
    final trimPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..strokeWidth = math.max(1, width * 0.018)
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(width * 0.3, height * 0.88),
      Offset(width * 0.7, height * 0.88),
      trimPaint,
    );
    canvas.restore();

    final outlinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = math.max(1, width * 0.012)
      ..style = PaintingStyle.stroke;
    canvas.drawPath(jersey, outlinePaint);

    final collarPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.86)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, width * 0.035);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(width * 0.5, height * 0.09),
        width: width * 0.2,
        height: height * 0.1,
      ),
      0.15,
      math.pi - 0.3,
      false,
      collarPaint,
    );
  }

  @override
  bool shouldRepaint(_JerseyPainter oldDelegate) => oldDelegate.color != color;
}
