import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A widget for entering and validating bet invite codes
class CodeInput extends StatefulWidget {
  /// The current invite code value
  final String value;
  
  /// Called when the invite code changes
  final ValueChanged<String> onChanged;
  
  /// Whether the input is currently being validated
  final bool isProcessing;
  
  /// Any error message to display
  final String? errorText;

  const CodeInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.isProcessing = false,
    this.errorText,
  });

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(CodeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          'Enter Invite Code',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        
        // Input field
        TextFormField(
          controller: _controller,
          onChanged: widget.onChanged,
          enabled: !widget.isProcessing,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            // Format as ADJECTIVE-NOUN-999
            FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9-]')),
            _InviteCodeFormatter(),
          ],
          decoration: InputDecoration(
            hintText: 'HAPPY-PANDA-123',
            errorText: widget.errorText,
            suffixIcon: widget.isProcessing 
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
          ),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            letterSpacing: 1.2,
          ),
        ),
        
        // Help text
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'Enter the invite code you received (e.g. HAPPY-PANDA-123)',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// A text input formatter that enforces the ADJECTIVE-NOUN-999 format
class _InviteCodeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // If deleting, allow it
    if (newValue.text.length < oldValue.text.length) {
      return newValue;
    }

    final text = newValue.text.toUpperCase();
    final buffer = StringBuffer();
    
    // Add each character with proper formatting
    for (int i = 0; i < text.length; i++) {
      // Add hyphen after first word (ADJECTIVE-)
      if (i == 5 && text.length > 5) {
        buffer.write('-');
      }
      // Add hyphen after second word (ADJECTIVE-NOUN-)
      if (i == 10 && text.length > 10) {
        buffer.write('-');
      }
      // Only allow 3 digits after second hyphen
      if (i >= 12 && !RegExp(r'[0-9]').hasMatch(text[i])) {
        continue;
      }
      buffer.write(text[i]);
    }

    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
} 