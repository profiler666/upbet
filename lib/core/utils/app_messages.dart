import 'package:flutter/material.dart';

/// Domain-specific message categories
enum MessageDomain {
  bet,
  validation,
  error,
  network,
  time,
  user,
}

/// Message severity levels
enum MessageSeverity {
  info,
  warning,
  error,
}

/// A centralized message system for consistent messaging across the app
class AppMessages {
  /// Gets a formatted message for the given domain and key
  static String getMessage(
    MessageDomain domain,
    String key, {
    Map<String, String>? params,
    MessageSeverity severity = MessageSeverity.info,
  }) {
    final message = _getMessageText(domain, key);
    return _formatMessage(message, params, severity);
  }

  /// Gets a formatted error message
  static String getErrorMessage(
    MessageDomain domain,
    String key, {
    Map<String, String>? params,
    String? recoverySuggestion,
  }) {
    final message = _getMessageText(domain, key);
    final formatted = _formatMessage(message, params, MessageSeverity.error);
    if (recoverySuggestion != null) {
      return '$formatted\n\n$recoverySuggestion';
    }
    return formatted;
  }

  /// Gets a SnackBar for displaying a message
  static SnackBar getSnackBar(
    MessageDomain domain,
    String key, {
    Map<String, String>? params,
    MessageSeverity severity = MessageSeverity.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final message = getMessage(domain, key, params: params, severity: severity);
    return SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: _getSeverityColor(severity),
      duration: const Duration(seconds: 4),
      action: actionLabel != null && onAction != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: Colors.white,
              onPressed: onAction,
            )
          : null,
    );
  }

  /// Gets a formatted error SnackBar
  static SnackBar getErrorSnackBar(
    MessageDomain domain,
    String key, {
    Map<String, String>? params,
    String? recoverySuggestion,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final message = getErrorMessage(
      domain,
      key,
      params: params,
      recoverySuggestion: recoverySuggestion,
    );
    return SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: _getSeverityColor(MessageSeverity.error),
      duration: const Duration(seconds: 4),
      action: actionLabel != null && onAction != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: Colors.white,
              onPressed: onAction,
            )
          : null,
    );
  }

  /// Gets the message text for the given domain and key
  static String _getMessageText(MessageDomain domain, String key) {
    // TODO: Replace with actual localization
    switch (domain) {
      case MessageDomain.bet:
        return _getBetMessage(key);
      case MessageDomain.validation:
        return _getValidationMessage(key);
      case MessageDomain.error:
        return _getErrorMessage(key);
      case MessageDomain.network:
        return _getNetworkMessage(key);
      case MessageDomain.time:
        return _getTimeMessage(key);
      case MessageDomain.user:
        return _getUserMessage(key);
    }
  }

  /// Gets a bet-related message
  static String _getBetMessage(String key) {
    switch (key) {
      case 'created':
        return 'Bet created successfully!';
      case 'copied':
        return 'Bet copied successfully';
      case 'updated':
        return 'Bet updated successfully';
      case 'cancelled':
        return 'Bet cancelled successfully';
      case 'invalid_self_invite':
        return 'Cannot generate invite code for a self-bet';
      case 'invalid_invite':
        return 'Invalid or expired invite code';
      case 'bet_not_found':
        return 'Bet not found';
      case 'bet_already_has_participant':
        return 'Bet already has a participant';
      case 'cannot_accept_own_invite':
        return 'Cannot accept your own invite';
      case 'cannot_update_completed':
        return 'Cannot update a completed bet';
      case 'cannot_cancel_completed':
        return 'Cannot cancel a bet that is already completed, failed, or cancelled';
      case 'invalid_invite_code_format':
        return 'Invalid invite code format. Must be ADJECTIVE-NOUN-999';
      case 'invalid_invite_code_adjective':
        return 'Invalid adjective in invite code';
      case 'invalid_invite_code_noun':
        return 'Invalid noun in invite code';
      case 'invalid_invite_code_number':
        return 'Invalid number in invite code. Must be between 100 and 999';
      case 'invite_code_expired':
        return 'Invite code has expired. Please request a new one';
      case 'invite_code_not_found':
        return 'Invite code not found or already used';
      case 'invite_code_already_used':
        return 'This invite code has already been used';
      case 'invite_code_self_bet':
        return 'Cannot generate invite code for a self-bet';
      default:
        return 'Unknown bet message: $key';
    }
  }

  /// Gets a validation-related message
  static String _getValidationMessage(String key) {
    switch (key) {
      case 'required_challenge':
        return 'Please enter a challenge title';
      case 'required_category':
        return 'Please select a category';
      case 'required_frequency':
        return 'Please select a frequency';
      case 'required_reward':
        return 'Please enter a reward description';
      case 'required_reward_category':
        return 'Please select a reward category';
      case 'required_participant':
        return 'Please select a user to invite';
      case 'invalid_category':
        return 'Invalid category. Must be one of: {categories}';
      case 'invalid_frequency':
        return 'Invalid frequency. Must be one of: {frequencies}';
      case 'invalid_duration':
        return 'Please select a duration between {min} and {max} weeks';
      case 'invalid_reward_category':
        return 'Invalid reward category. Must be one of: {categories}';
      case 'invalid_reward_category_for_challenge':
        return 'Invalid reward category for {challengeCategory}. Must be one of: {validCategories}';
      case 'text_too_long':
        return '{field} must be less than {max} characters';
      case 'required_invite_code':
        return 'Please enter an invite code';
      case 'invalid_invite_code':
        return 'Invalid invite code. Please check and try again';
      case 'invite_code_too_short':
        return 'Invite code must be at least {min} characters';
      case 'invite_code_too_long':
        return 'Invite code must be at most {max} characters';
      default:
        return 'Unknown validation message: $key';
    }
  }

  /// Gets an error-related message
  static String _getErrorMessage(String key) {
    switch (key) {
      case 'unauthorized':
        return 'You must be signed in to perform this action';
      case 'invalid_data':
        return 'Please check your input and try again';
      case 'operation_in_progress':
        return 'Please wait for the current operation to complete';
      case 'unknown':
        return 'An unexpected error occurred. Please try again';
      default:
        return 'Unknown error message: $key';
    }
  }

  /// Gets a network-related message
  static String _getNetworkMessage(String key) {
    switch (key) {
      case 'no_connection':
        return 'No internet connection. Please check your connection and try again';
      case 'connection_lost':
        return 'Connection lost. Please check your internet connection';
      case 'timeout':
        return 'Request timed out. Please try again';
      default:
        return 'Unknown network message: $key';
    }
  }

  /// Gets a time-related message
  static String _getTimeMessage(String key) {
    switch (key) {
      case 'time_sync':
        return 'Device time is significantly off from server time. Please enable automatic time settings on your device';
      case 'expired':
        return 'This action has expired. Please try again';
      default:
        return 'Unknown time message: $key';
    }
  }

  /// Gets a user-related message
  static String _getUserMessage(String key) {
    switch (key) {
      case 'user_not_found':
        return 'User not found';
      case 'user_already_participating':
        return 'User is already participating in this bet';
      case 'user_not_authorized':
        return 'You are not authorized to perform this action';
      case 'user_limit_reached':
        return 'You have reached the maximum number of {type}';
      default:
        return 'Unknown user message: $key';
    }
  }

  /// Formats a message with parameters
  static String _formatMessage(
    String message,
    Map<String, String>? params,
    MessageSeverity severity,
  ) {
    if (params == null) return message;
    var formatted = message;
    params.forEach((key, value) {
      formatted = formatted.replaceAll('{$key}', value);
    });
    return formatted;
  }

  /// Gets the color for a severity level
  static Color _getSeverityColor(MessageSeverity severity) {
    switch (severity) {
      case MessageSeverity.info:
        return Colors.blue;
      case MessageSeverity.warning:
        return Colors.orange;
      case MessageSeverity.error:
        return Colors.red;
    }
  }
} 