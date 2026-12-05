import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/models.dart';

class PaymentMethodPicker extends StatelessWidget {
  const PaymentMethodPicker({super.key, required this.value, required this.onChanged, this.walletBalance});
  final PaymentMethod value;
  final ValueChanged<PaymentMethod> onChanged;
  final String? walletBalance;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final m in PaymentMethod.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: value == m ? AppColors.mint.withValues(alpha: .6) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onChanged(m),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: value == m ? AppColors.primary : AppColors.border),
                    ),
                    child: Row(children: [
                      Icon(m.icon, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          m == PaymentMethod.wallet && walletBalance != null ? '${m.label} · $walletBalance' : m.label,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink),
                        ),
                      ),
                      Icon(value == m ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                          color: value == m ? AppColors.primary : AppColors.muted),
                    ]),
                  ),
                ),
              ),
            ),
        ],
      );
}
