import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// CareNear logo: a location pin holding a medical cross.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40, this.light = false});
  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: light ? Colors.white : AppColors.primary,
          borderRadius: BorderRadius.circular(size * .3),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: size * .3, offset: Offset(0, size * .1))],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.location_on_rounded, size: size * .72, color: light ? AppColors.primary : Colors.white),
            Padding(
              padding: EdgeInsets.only(bottom: size * .12),
              child: Icon(Icons.add_rounded, size: size * .3, color: light ? Colors.white : AppColors.primary),
            ),
          ],
        ),
      );
}
