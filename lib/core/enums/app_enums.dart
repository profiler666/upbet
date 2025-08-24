/// Core enums for Upbet app

/// Challenge categories
enum ChallengeCategory {
  fitness('Fitness', '💪'),
  nutrition('Nutrition', '🥗'),
  detox('Detox', '🧘'),
  creative('Creative', '🎨'),
  learning('Learning', '📚'),
  social('Social', '👥'),
  finance('Finance', '💰');

  const ChallengeCategory(this.displayName, this.emoji);
  
  final String displayName;
  final String emoji;
}

/// Challenge frequency
enum ChallengeFrequency {
  daily('Daily'),
  weekly('Weekly');

  const ChallengeFrequency(this.displayName);
  
  final String displayName;
}

/// Challenge run status
enum ChallengeRunStatus {
  ongoing('Ongoing'),
  completed('Completed');

  const ChallengeRunStatus(this.displayName);
  
  final String displayName;
}

/// Challenge run visibility
enum ChallengeRunVisibility {
  public('Public'),
  private('Private');

  const ChallengeRunVisibility(this.displayName);
  
  final String displayName;
}

/// Stake types
enum StakeType {
  app('App'),
  custom('Custom');

  const StakeType(this.displayName);
  
  final String displayName;
}

/// Stake categories
enum StakeCategory {
  selfCare('Self-care', '🧴'),
  adventure('Adventure', '🏔️'),
  experience('Experience', '🎭'),
  lifestyle('Lifestyle', '🏠'),
  celebration('Celebration', '🎉'),
  cash('Cash', '💵'),
  custom('Custom', '🎁');

  const StakeCategory(this.displayName, this.emoji);
  
  final String displayName;
  final String emoji;
}

/// Bet status
enum BetStatus {
  pending('Pending'),
  won('Won'),
  lost('Lost'),
  fulfilled('Fulfilled'),
  overdue('Overdue');

  const BetStatus(this.displayName);
  
  final String displayName;
}

/// Notification types
enum NotificationType {
  betPlaced('Bet Placed'),
  betWon('Bet Won'),
  reminder('Reminder');

  const NotificationType(this.displayName);
  
  final String displayName;
}

/// Auth provider types
enum AppAuthProvider {
  anonymous('Anonymous'),
  google('Google');

  const AppAuthProvider(this.displayName);
  
  final String displayName;
} 