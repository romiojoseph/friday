import 'package:material_ui/material_ui.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const StatusBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: AppSpacing.xxs),
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
