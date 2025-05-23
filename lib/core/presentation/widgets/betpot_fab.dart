import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BetpotFloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  const BetpotFloatingActionButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: IconButton(
          icon: Icon(Icons.add, size: 36.sp, color: Theme.of(context).colorScheme.primary),
          onPressed: onPressed,
          padding: EdgeInsets.all(18.w),
          splashRadius: 32.w,
        ),
      ),
    );
  }
} 