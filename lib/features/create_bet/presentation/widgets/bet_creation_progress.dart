import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A minimal progress indicator for the bet creation flow
class BetCreationProgress extends StatelessWidget {
  /// The current step (0-2)
  final int currentStep;

  const BetCreationProgress({
    super.key,
    required this.currentStep,
  }) : assert(currentStep >= 0 && currentStep <= 2);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: List.generate(3, (index) {
          final isActive = index == currentStep;
          final isPast = index < currentStep;
          
          return Expanded(
            child: Container(
              height: 2.h,
              margin: EdgeInsets.symmetric(horizontal: 2.w),
              decoration: BoxDecoration(
                color: isActive
                    ? Theme.of(context).colorScheme.primary
                    : isPast
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.5)
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(1.r),
              ),
            ),
          );
        }),
      ),
    );
  }
} 