import 'package:flutter/material.dart';
import '../theme.dart';

/// Mirrors .box CSS class - a stat card with value/unit/label
class StatBox extends StatelessWidget {
  final String value;
  final String unit;
  final String label;
  final bool accent;
  final bool wide;
  final AppColors colors;

  const StatBox({
    super.key,
    required this.value,
    required this.unit,
    required this.label,
    required this.colors,
    this.accent = false,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              height: 1.05,
              color: accent ? colors.accent : colors.text,
            ),
          ),
          if (unit.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                unit,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.muted,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 0.5,
                color: colors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mirrors .banner CSS class
class InfoBanner extends StatelessWidget {
  final String text;
  final Color? color; // null -> neutral card banner
  final AppColors colors;

  const InfoBanner({
    super.key,
    required this.text,
    required this.colors,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: c != null ? c.withOpacity(0.14) : colors.card,
        border: Border.all(color: c ?? colors.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: c ?? colors.text,
        ),
      ),
    );
  }
}

/// Mirrors .list / .li CSS classes: a card containing key-value rows
class InfoListCard extends StatelessWidget {
  final List<(String, String)> rows;
  final AppColors colors;

  const InfoListCard({super.key, required this.rows, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                border: i < rows.length - 1
                    ? Border(bottom: BorderSide(color: colors.line))
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(rows[i].$1, style: TextStyle(color: colors.muted, fontSize: 15)),
                  Text(rows[i].$2,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: colors.text,
                      )),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
