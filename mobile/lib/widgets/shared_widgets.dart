// ============================================================
// QBCRP Mobile App - Shared Widgets
// ============================================================

import 'package:flutter/material.dart';
import '../core/theme.dart';

// ---- Q Card ----
class QCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final Gradient? gradient;
  final VoidCallback? onTap;

  const QCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
    this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(QSpacing.md),
        decoration: BoxDecoration(
          color: gradient == null ? QColors.bgCard : null,
          gradient: gradient,
          borderRadius: QRadius.lg_,
          border: Border.all(color: borderColor ?? QColors.border, width: 1),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        child: child,
      ),
    );
  }
}

// ---- Q Gradient Card ----
class QGradientCard extends StatelessWidget {
  final Widget child;
  final List<Color> colors;
  final EdgeInsetsGeometry? padding;

  const QGradientCard({super.key, required this.child, required this.colors, this.padding});

  @override
  Widget build(BuildContext context) {
    return QCard(
      padding: padding,
      gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderColor: colors.first.withOpacity(0.3),
      child: child,
    );
  }
}

// ---- Risk Badge ----
class QRiskBadge extends StatelessWidget {
  final String level;
  final bool showDot;

  const QRiskBadge({super.key, required this.level, this.showDot = true});

  Color get _color {
    switch (level.toLowerCase()) {
      case 'critical': return QColors.riskCritical;
      case 'high':     return QColors.riskHigh;
      case 'moderate': return QColors.riskModerate;
      default:         return QColors.riskLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: QRadius.full_,
        border: Border.all(color: _color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(width: 6, height: 6, decoration: BoxDecoration(color: _color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Text(level.toUpperCase(), style: QTextStyles.caption.copyWith(color: _color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ---- Metric Tile ----
class QMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final IconData icon;
  final Color color;

  const QMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return QCard(
      padding: const EdgeInsets.all(QSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: QRadius.sm_),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
              Icon(Icons.trending_up, color: QColors.textMuted, size: 14),
            ],
          ),
          const SizedBox(height: QSpacing.md),
          RichText(
            text: TextSpan(
              text: value,
              style: QTextStyles.h2.copyWith(color: color),
              children: unit != null
                  ? [TextSpan(text: unit, style: QTextStyles.small.copyWith(color: QColors.textSecondary))]
                  : [],
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: QTextStyles.small),
        ],
      ),
    );
  }
}

// ---- Section Header ----
class QSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const QSectionHeader({super.key, required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: QTextStyles.h4),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: QTextStyles.small),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

// ---- Q AppBar ----
class QAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBack;
  final Widget? leading;

  const QAppBar({super.key, required this.title, this.actions, this.showBack = false, this.leading});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: QColors.bgCard,
        border: Border(bottom: BorderSide(color: QColors.border, width: 1)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (showBack)
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: QColors.bgCardLight, borderRadius: QRadius.sm_),
                    child: const Icon(Icons.arrow_back_ios_new, color: QColors.textPrimary, size: 16),
                  ),
                )
              else if (leading != null)
                leading!,
              if (showBack || leading != null) const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: QTextStyles.h3),
              ),
              if (actions != null) ...actions!,
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Loading Shimmer ----
class QShimmerCard extends StatefulWidget {
  final double height;
  const QShimmerCard({super.key, this.height = 120});

  @override
  State<QShimmerCard> createState() => _QShimmerCardState();
}

class _QShimmerCardState extends State<QShimmerCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
    _anim = Tween<double>(begin: -1, end: 2).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (ctx, _) {
        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: QRadius.lg_,
            gradient: LinearGradient(
              begin: Alignment(_anim.value - 1, 0),
              end: Alignment(_anim.value + 1, 0),
              colors: [QColors.bgCard, QColors.bgCardLight, QColors.bgCard],
            ),
            border: Border.all(color: QColors.border),
          ),
        );
      },
    );
  }
}

// ---- Progress Bar ----
class QProgressBar extends StatelessWidget {
  final double value; // 0.0 - 1.0
  final Color? color;
  final double height;

  const QProgressBar({super.key, required this.value, this.color, this.height = 6});

  @override
  Widget build(BuildContext context) {
    final c = color ?? QColors.primary;
    return Container(
      height: height,
      decoration: BoxDecoration(color: QColors.bgCardLight, borderRadius: BorderRadius.circular(height)),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [c.withOpacity(0.7), c]),
            borderRadius: BorderRadius.circular(height),
          ),
        ),
      ),
    );
  }
}

// ---- Alert Severity Icon ----
class QAlertIcon extends StatelessWidget {
  final String severity;
  final double size;

  const QAlertIcon({super.key, required this.severity, this.size = 20});

  Color get _color {
    switch (severity.toLowerCase()) {
      case 'critical': return QColors.riskCritical;
      case 'high':     return QColors.riskHigh;
      case 'moderate': return QColors.riskModerate;
      default:         return QColors.riskLow;
    }
  }

  IconData get _icon {
    switch (severity.toLowerCase()) {
      case 'critical': return Icons.dangerous_outlined;
      case 'high':     return Icons.warning_amber_outlined;
      case 'moderate': return Icons.info_outline;
      default:         return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(size * 0.4),
      decoration: BoxDecoration(color: _color.withOpacity(0.15), shape: BoxShape.circle),
      child: Icon(_icon, color: _color, size: size),
    );
  }
}
