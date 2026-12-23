import 'package:flutter/material.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';

/// A count with its icon and label, on the same white card with a tinted icon
/// tile as the rest of the home screens. Lay out with [StatCardGrid].
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.color,
    required this.background,
    required this.icon,
  });

  final String value;
  final String label;

  /// Icon colour, and [background] its tile's.
  final Color color;
  final Color background;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          IconTile(icon: icon, color: color, background: background),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: c.textPrimary,
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: c.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small rounded square holding a card's icon.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

/// Rows of equal-width cards, all as tall as the tallest (a label may wrap).
class StatCardGrid extends StatelessWidget {
  const StatCardGrid({super.key, required this.rows});

  final List<List<StatCard>> rows;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Column(
        spacing: 10,
        children: [
          for (final row in rows)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [for (final card in row) Expanded(child: card)],
              ),
            ),
        ],
      ),
    );
  }
}
