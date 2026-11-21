import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/medicine_type.dart';

/// The round photo of a kind of medicine (tablet, capsule, liquid, ...).
///
/// One widget for every place that shows a medicine (Meds list, Home dose
/// cards), so they always look the same. If the photo cannot be loaded the
/// kind's icon is drawn instead.
class MedicinePhoto extends StatelessWidget {
  const MedicinePhoto({
    super.key,
    required this.type,
    this.size = 50,
    this.highlight = false,
  });

  final MedicineType type;
  final double size;

  /// A red ring (low stock).
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final ringColor = highlight ? AppColors.lowBadgeText : Colors.transparent;

    return ExcludeSemantics(
      child: Container(
        key: const Key('medicine-photo'),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.cardFill,
          border: Border.all(color: ringColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.08),
              blurRadius: 5,
            ),
          ],
        ),
        child: ClipOval(
          child: Transform.scale(
            scale: type.photoZoom,
            child: Image.asset(
              type.imageAsset,
              width: size,
              height: size,
              fit: BoxFit.cover,
              // Decode small: the picture is shown at about this size.
              cacheWidth: (size * 3).round(),
              errorBuilder: (context, error, stackTrace) => Center(
                child: Icon(
                  type.icon,
                  color: highlight
                      ? AppColors.lowBadgeText
                      : AppColors.formAccent,
                  size: size / 2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The round picture of a medicine when its kind may not be known yet: the
/// kind's photo, or a plain medicine icon until the kind is known.
class MedicineAvatar extends StatelessWidget {
  const MedicineAvatar({super.key, required this.type, this.size = 46});

  final MedicineType? type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final kind = type;
    if (kind != null) return MedicinePhoto(type: kind, size: size);

    return ExcludeSemantics(
      child: Container(
        key: const Key('medicine-avatar-plain'),
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.cardFill,
        ),
        child: Icon(
          Icons.medication_outlined,
          color: AppColors.formAccent,
          size: size / 2,
        ),
      ),
    );
  }
}
