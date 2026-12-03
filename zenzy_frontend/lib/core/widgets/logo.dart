import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ZenzyLogoBadge extends StatelessWidget {
  final double size;
  final bool withWhiteBorder;

  const ZenzyLogoBadge({
    super.key,
    this.size = 56,
    this.withWhiteBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: withWhiteBorder
            ? Border.all(color: Colors.white, width: size * 0.08)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.location_on_outlined,
          color: Colors.white,
          size: size * 0.56,
        ),
      ),
    );
  }
}