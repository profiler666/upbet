import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A widget for entering and validating bet invite codes
class CodeInput extends StatefulWidget {
  /// The current invite code value
  final String value;
  
  /// Called when the invite code changes
  final ValueChanged<String> onChanged;
  
  /// Called when the validate button is pressed
  final VoidCallback onValidate;
  
  /// Whether the input is currently being validated
  final bool isProcessing;
  
  /// Any error message to display
  final String? errorText;

  const CodeInput({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onValidate,
    this.isProcessing = false,
    this.errorText,
  });

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  late final TextEditingController _controller;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    // Add listener to keep widget state in sync with controller
    _controller.addListener(() {
      if (_controller.text != widget.value) {
        widget.onChanged(_controller.text);
      }
    });
  }

  @override
  void didUpdateWidget(CodeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update controller if the value actually changed
    if (oldWidget.value != widget.value && _controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _handlePaste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      // Clean the pasted text to only allow valid characters
      final cleaned = data!.text!
          .toUpperCase()
          .replaceAll(RegExp(r'[^A-Z0-9-]'), '');
      
      // Format the code if it's in the right format
      if (cleaned.length >= 15) {
        final parts = cleaned.split('-');
        if (parts.length >= 3) {
          final formatted = '${parts[0]}-${parts[1]}-${parts[2].substring(0, 3)}';
          _controller.text = formatted;
          widget.onChanged(formatted);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isValidLength = widget.value.length >= 15;

    // Debug information
    debugPrint('CodeInput - value: "${widget.value}", length: ${widget.value.length}, isValidLength: $isValidLength, isProcessing: ${widget.isProcessing}');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          'Enter Invite Code',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        
        // Input field with paste button
        TextFormField(
          controller: _controller,
          focusNode: _focusNode,
          enabled: !widget.isProcessing,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            // Only allow uppercase letters, numbers, and hyphens
            FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9-]')),
          ],
          decoration: InputDecoration(
            hintText: 'HAPPY-PANDA-123',
            errorText: widget.errorText,
            suffixIcon: widget.isProcessing
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.paste_outlined),
                  onPressed: _handlePaste,
                  tooltip: 'Paste code',
                ),
          ),
          style: theme.textTheme.bodyLarge?.copyWith(
            letterSpacing: 1.2,
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Debug text to show button state
        Text(
          'Button state: ${isValidLength ? "Valid length" : "Invalid length"}, ${widget.isProcessing ? "Processing" : "Not processing"}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
        const SizedBox(height: 8),
        
        // Validate button in its own row
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: isValidLength && !widget.isProcessing 
                ? () {
                    debugPrint('CodeInput - Button pressed with code: "${widget.value}"');
                    widget.onValidate();
                  }
                : null,
            icon: const Icon(Icons.check),
            label: Text(
              isValidLength 
                  ? 'Validate Code' 
                  : 'Enter Valid Code (${widget.value.length}/15)',
            ),
            style: FilledButton.styleFrom(
              // Make the button more obvious when tappable
              backgroundColor: isValidLength && !widget.isProcessing
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surfaceVariant,
              foregroundColor: isValidLength && !widget.isProcessing
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurfaceVariant,
              // Add padding to make the hit area larger
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        
        // Help text
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'Enter or paste the invite code you received (e.g. HAPPY-PANDA-123)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
} 