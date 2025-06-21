import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';

/// Service for handling web-based bet invitations
class WebInvitationService {
  const WebInvitationService._();
  
  /// Generate a web invitation URL for a given invite code
  static String generateInviteUrl(String inviteCode) {
    return '${AppConfig.webInviteBaseUrl}?code=$inviteCode';
  }
  
  /// Generate a deep link URL for the app
  static String generateAppDeepLink(String inviteCode) {
    return '${AppConfig.appScheme}://${AppConfig.appJoinPath}?code=$inviteCode';
  }
  
  /// Copy the invitation URL to clipboard
  static Future<void> copyInviteUrl(String inviteCode) async {
    final url = generateInviteUrl(inviteCode);
    // Note: We'll use the clipboard functionality from the dialog
    // This method is for future use if needed
  }
  
  /// Open the invitation URL in a browser
  static Future<bool> openInviteUrl(String inviteCode) async {
    final url = generateInviteUrl(inviteCode);
    final uri = Uri.parse(url);
    
    if (await canLaunchUrl(uri)) {
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
    
    return false;
  }
  
  /// Share the invitation URL using the system share sheet
  static Future<void> shareInviteUrl(String inviteCode) async {
    final url = generateInviteUrl(inviteCode);
    final uri = Uri.parse(url);
    
    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
  }
} 