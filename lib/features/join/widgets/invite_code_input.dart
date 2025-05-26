import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InviteCodeInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmitted;
  final bool isLoading;
  final String? errorText;

  const InviteCodeInput({
    Key? key,
    required this.controller,
    required this.onSubmitted,
    this.isLoading = false,
    this.errorText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Enter Invite Code',
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 16.h),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Enter code',
            errorText: errorText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            prefixIcon: const Icon(Icons.confirmation_number),
            suffixIcon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    icon: const Icon(Icons.check_circle),
                    onPressed: controller.text.isNotEmpty ? onSubmitted : null,
                  ),
          ),
          textCapitalization: TextCapitalization.characters,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
              ),
          maxLength: 8,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
          ],
          onSubmitted: (_) => onSubmitted(),
          enabled: !isLoading,
        ),
        SizedBox(height: 8.h),
        Text(
          'Enter the 8-character code shared with you',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
} 