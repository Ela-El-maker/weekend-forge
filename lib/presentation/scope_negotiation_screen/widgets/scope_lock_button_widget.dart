import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class ScopeLockButtonWidget extends StatelessWidget {
  final double probability;
  final VoidCallback onLock;

  const ScopeLockButtonWidget({
    super.key,
    required this.probability,
    required this.onLock,
  });

  @override
  Widget build(BuildContext context) {
    final isRisky = probability < 0.6;
    final color = isRisky ? AppTheme.amber : AppTheme.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Column(
        children: [
          GestureDetector(
            onTap: onLock,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: color.withAlpha(20),
                border: Border.all(color: color, width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_rounded,
                    size: 16,
                    color: AppTheme.textPrimary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isRisky
                        ? '> SYS.SCOPE_LOCK // ACCEPT_RISK'
                        : '> SYS.SCOPE_LOCK',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: color,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '-- WARNING: ONCE LOCKED, SCOPE CANNOT BE ALTERED --',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
