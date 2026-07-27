import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BlockchainBadge extends StatelessWidget {
  final String label;
  final bool isVerified;
  final Color? customColor;

  const BlockchainBadge({
    super.key,
    required this.label,
    this.isVerified = true,
    this.customColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = customColor ?? (isVerified ? AppColors.blockchain : AppColors.textMuted);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isVerified ? Icons.verified_user_rounded : Icons.link_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
