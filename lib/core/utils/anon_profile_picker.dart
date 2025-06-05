import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart' show rootBundle;

class AnonProfilePicker {
  static List<String>? _displayNames;
  static List<String>? _avatars;
  static bool _loaded = false;

  static Future<void> _loadPresets() async {
    if (_loaded) return;
    final jsonString = await rootBundle.loadString('assets/data/anon_profiles.json');
    final data = json.decode(jsonString);
    _displayNames = List<String>.from(data['displayNames']);
    _avatars = List<String>.from(data['avatars']);
    _loaded = true;
  }

  static Future<Map<String, String>> getRandomProfile() async {
    await _loadPresets();
    final rand = Random();
    final index = rand.nextInt(_displayNames!.length);
    return {
      'displayName': _displayNames![index],
      'avatarUrl': _avatars![index],
    };
  }
} 