import 'dart:math';

class AnonProfilePicker {
  static final List<Map<String, String>> _profiles = [
    {
      'displayName': 'Mysterious Panda',
      'avatarUrl': 'https://ui-avatars.com/api/?name=Panda&background=random',
    },
    {
      'displayName': 'Brave Otter',
      'avatarUrl': 'https://ui-avatars.com/api/?name=Otter&background=random',
    },
    {
      'displayName': 'Swift Fox',
      'avatarUrl': 'https://ui-avatars.com/api/?name=Fox&background=random',
    },
    {
      'displayName': 'Wise Owl',
      'avatarUrl': 'https://ui-avatars.com/api/?name=Owl&background=random',
    },
    {
      'displayName': 'Lucky Cat',
      'avatarUrl': 'https://ui-avatars.com/api/?name=Cat&background=random',
    },
    {
      'displayName': 'Bold Bear',
      'avatarUrl': 'https://ui-avatars.com/api/?name=Bear&background=random',
    },
    {
      'displayName': 'Chill Sloth',
      'avatarUrl': 'https://ui-avatars.com/api/?name=Sloth&background=random',
    },
    {
      'displayName': 'Sunny Llama',
      'avatarUrl': 'https://ui-avatars.com/api/?name=Llama&background=random',
    },
  ];

  static Future<Map<String, String>> getRandomProfile() async {
    final random = Random();
    return _profiles[random.nextInt(_profiles.length)];
  }
} 