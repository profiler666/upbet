# BetPot Features Folder Organization

This document outlines the folder organization for BetPot's features (under `lib/features/`). The structure is organized around user actions and follows a consistent pattern for each feature.

## Architecture Overview

Each feature folder follows this structure:
```
feature_name/
├── screens/          # Main screens for the feature
├── widgets/          # Reusable UI components specific to this feature
├── models/           # Data models and DTOs
├── providers/        # State management (e.g., Riverpod providers)
├── services/         # Business logic and API calls
└── utils/           # Feature-specific utilities and helpers
```

## Feature Organization (V1 Focus)

### 1. Create Feature (`create/`)
Purpose: Handle bet creation, including both new bets and copying existing bets
```
create/
├── screens/
│   └── place_bet_screen.dart      # Main bet creation flow (handles both new and copy modes)
├── widgets/
│   ├── challenge_card.dart        # Challenge details input
│   ├── reward_pot_card.dart       # Reward pot configuration
│   └── participant_card.dart      # Participant selection
├── models/
│   ├── bet_creation_state.dart    # Creation flow state management
│   └── bet_creation_mode.dart     # Enum: {new, copy}
└── services/
    └── bet_creation_service.dart  # Bet creation business logic
```

### 2. Checkin Feature (`checkin/`)
Purpose: Track and manage bet progress
```
checkin/
├── screens/
│   └── checkin_screen.dart      # Main check-in interface with progress view
├── widgets/
│   ├── checkin_card.dart        # Daily check-in interface
│   └── progress_summary.dart    # Streak and progress visualization
├── models/
│   ├── checkin_record.dart      # Check-in data model
│   └── streak_data.dart         # Streak tracking model
└── services/
    └── checkin_service.dart     # Check-in validation and processing
```

### 3. Join Feature (`join/`)
Purpose: Handle bet participation and invitations
```
join/
├── screens/
│   └── join_screen.dart         # Invite code entry and bet details
├── widgets/
│   ├── invite_code_input.dart   # Code entry widget
│   └── bet_preview_card.dart    # Bet details before joining
├── models/
│   └── invite_data.dart         # Invitation data model
└── services/
    └── join_service.dart        # Join validation and processing
```

### 4. Support Feature (`support/`)
Purpose: Manage social interactions and contributions
```
support/
├── screens/
│   └── support_screen.dart      # Friends' bets and contribution interface
├── widgets/
│   ├── friend_bet_card.dart     # Friend's bet display with quick contribute
│   └── contribution_modal.dart  # Quick contribute interface
├── models/
│   └── contribution_data.dart   # Contribution data model
└── services/
    └── support_service.dart     # Contribution processing
```

### 5. Auth Feature (`auth/`) - Merged signin and profile
Purpose: Handle authentication and basic profile management
```
auth/
├── screens/
│   └── auth_screen.dart         # Combined sign-in and basic profile setup
├── widgets/
│   ├── auth_provider_buttons.dart # Sign-in method buttons
│   └── profile_editor.dart      # Basic profile editing
├── models/
│   └── auth_state.dart         # Authentication and profile state
└── services/
    └── auth_service.dart       # Authentication and profile management
```

### 6. Browse Feature (`browse/`)
Purpose: Discover and view public bets
```
browse/
├── screens/
│   └── browse_screen.dart      # Public bets feed with filters
├── widgets/
│   └── bet_card.dart          # Bet preview card with quick actions
├── models/
│   └── bet_preview.dart       # Bet preview data
└── services/
    └── browse_service.dart    # Feed data management
```

### 7. Settings Feature (`settings/`)
Purpose: Manage app configuration
```
settings/
├── screens/
│   └── settings_screen.dart   # App settings interface
├── widgets/
│   └── setting_tile.dart     # Reusable setting item
├── models/
│   └── app_settings.dart     # Settings data model
└── services/
    └── settings_service.dart # Settings persistence
```

## Key Changes for V1:

1. **Merged Related Screens**:
   - Merged signin and basic profile management into auth
   - Combined friends and contribution interfaces
   - Kept join and check-in as separate features for clear user flows

2. **Simplified Navigation**:
   - Main tabs: Browse, Create, Check-in, Join, Support, Auth, Settings
   - Each feature has a single primary screen
   - Modal dialogs for quick actions (contribute)

3. **Focused Functionality**:
   - Clear separation between joining a bet and tracking progress
   - Kept core social features (contribute, view friends)
   - Streamlined profile management into auth
   - Essential settings only

## Shared Resources

Some resources are shared across features and should be placed in `lib/shared/`:
```
shared/
├── widgets/          # Common UI components
├── models/           # Shared data models
├── services/         # Cross-feature services
├── utils/           # Common utilities
└── constants/       # App-wide constants
```

## Best Practices

1. **Feature Isolation**: Each feature should be self-contained and not directly depend on other features
2. **State Management**: Use providers for state management, keeping it scoped to the feature
3. **Code Organization**: Follow the folder structure consistently across features
4. **Naming Conventions**: Use clear, descriptive names that reflect the feature's purpose
5. **Documentation**: Include README.md in each feature folder explaining its purpose and usage

This V1 structure focuses on essential features while maintaining scalability. Each feature is self-contained but can be extended in future versions.

──────────────────────────────
## Proposed Features Folder Organization (lib/features)

──────────────────────────────
• create  
  – screens  
    – place_bet.dart (the plus button starts the flow with default parameters; while the copy button from other users' bets' starts the flow with pre-filled parameters)  
  – widgets (e.g. step cards, reward pot, etc.)  
  – models (if any)  
  – providers (if any)  
  – (and so on)  

• checkin  
  – screens  
    – checkin_screen.dart (the "check-in" screen, where a user logs progress, views details, etc.)  
  – widgets (e.g. a "check-in" card, progress summary, etc.)  
  – models (if any)  
  – providers (if any)  
  – (and so on)  

• join  
  – screens  
    – join_screen.dart (the "join" screen, where a user enters an invite code and sees the bet's details)  
  – widgets (if any)  
  – models (if any)  
  – providers (if any)  
  – (and so on)  

• support  
  – friends  
    – screens  
      – friends_screen.dart (the "friends" screen, where a user sees friends' bets and can contribute)  
    – widgets (e.g. a "friend's bet" card, contribution modal, etc.)  
    – models (if any)  
    – providers (if any)  
    – (and so on)  
  – (if "contribute" is later added as a separate action, a "contribute" folder can be added here)  

• signin  
  – screens  
    – signin_screen.dart (the "sign in" screen, e.g. for Google Sign-In or anonymous auth)  
  – widgets (if any)  
  – models (if any)  
  – providers (if any)  
  – (and so on)  

• navigate  
  – app_navigation.dart

• settings  
  – screens  
    – settings_screen.dart (the "edit settings" screen, e.g. for updating app settings (not profile))  
  – widgets (if any)  
  – models (if any)  
  – providers (if any)  
  – (and so on)  

• browse  
  – screens  
    – browse_screen.dart (the "browse" (or "home") screen, e.g. a feed of public bets)  
  – widgets (e.g. a "bet" card, "copy" button, etc.)  
  – models (if any)  
  – providers (if any)  
  – (and so on)  

• profile  
  – screens  
    – profile_screen.dart (the "edit profile" screen, e.g. for updating avatar, username, etc.)  
  – widgets (if any)  
  – models (if any)  
  – providers (if any)  
  – (and so on)  

──────────────────────────────
## Summary

──────────────────────────────
• "create" – (place a bet (plus button) and "copy" a bet (from feed or friends))  
• "checkin" – (check-in on bets, view progress, etc.)  
• "join" – (enter an invite code, view bet details, etc.)  
• "support" – (friends' activity, contribute, etc.)  
• "signin" – (sign in (Google, anonymous, etc.))  
• "settings" – (edit app settings (not profile))  
• "browse" – (a "browse" (or "home") screen, e.g. a feed of public bets)  
• "profile" – (a "edit profile" screen, e.g. for updating avatar, username, etc.)

──────────────────────────────
This document is intended as a reference for BetPot's folder organization. (End of file.) 