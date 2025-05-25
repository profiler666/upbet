import 'dart:math';

class InviteCodeGenerator {
  static final List<String> _adjectives = [
    'dramatic', 'sinister', 'awkward', 'ominous', 'absurd', 'mysterious', 'creepy', 'chaotic', 'bizarre', 'eerie',
    'peculiar', 'grim', 'zany', 'haunted', 'cryptic', 'freaky', 'unhinged', 'deranged', 'spooky', 'wild',
  ];

  static final List<String> _nouns = [
    'cookie', 'pizza', 'sushi', 'burrito', 'waffle', 'donut', 'taco', 'noodle', 'cheesecake', 'pickle',
    'bagel', 'pancake', 'sausage', 'muffin', 'bacon', 'cabbage', 'eggplant', 'meatball', 'turnip', 'tofu',
  ];

  static String generate() {
    final rand = Random();
    final adjective = _adjectives[rand.nextInt(_adjectives.length)];
    final noun = _nouns[rand.nextInt(_nouns.length)];
    final number = rand.nextInt(900) + 100; // 100-999
    return '$adjective-$noun-$number';
  }
} 