# BetPot Source of Truth (v1.0)

## App Overview

**BetPot** is a social goal-setting app where users create challenges ("bets") for themselves or others. **Each bet can be set as either public (visible to all) or private (visible only to the creator/participant).** Each bet has a pot of rewards. Progress is tracked through check-ins, and other users can boost motivation by adding rewards. If the challenge is completed, the participant wins the pot. (Rewards are symbolic in v1.0; TODO: implement notifications and reward redemption in a future version.)

### ⚠️ CRITICAL ARCHITECTURE WARNING ⚠️
**State Management:**
- The app uses Provider (provider package) for ALL state management
- DO NOT introduce other state management solutions (like Riverpod, Bloc, etc.)
- DO NOT mix different state management approaches
- Provider is used consistently throughout the app for:
  - Service injection
  - Repository access
  - State management
  - UI updates
- Violating this will break the app's architecture and cause cascading failures
- If you need to add new state management, discuss with the team first

---

## Directory Structure (Flutter)

```
lib/
├── core/                    # Truly shared, domain-agnostic code
│   ├── config/             # App configuration
│   │   └── app_config.dart # App-wide configuration and constants
│   ├── network/            # Network handling
│   │   ├── api_client.dart # Base API client for Firebase
│   │   └── interceptors/   # Request/response interceptors
│   ├── storage/            # Local storage
│   │   ├── secure_storage.dart # Secure storage for sensitive data
│   │   └── shared_prefs.dart   # Shared preferences for app settings
│   └── utils/              # Shared utilities
│       ├── date_utils.dart     # UTC date handling
│       ├── validation.dart     # Input validation
│       └── error_handling.dart # Error handling and custom errors
│
├── domain/                 # Business logic and models
│   ├── bet/               # Bet domain
│   │   ├── models/        # Immutable domain models
│   │   │   ├── bet.dart       # Bet model with lifecycle
│   │   │   ├── reward.dart    # Reward model
│   │   │   └── check_in.dart  # Check-in model
│   │   ├── repositories/  # Data access layer
│   │   │   ├── bet_repository.dart
│   │   │   └── firestore_bet_repository.dart # Bet operations implementation
│   │   └── services/      # Business logic
│   │       ├── reward_service.dart
│   │       ├── window_manager.dart
│   │       └── lifecycle_service.dart # Bet state management
│   ├── auth/              # Auth domain
│   │   ├── models/
│   │   │   └── auth_state.dart # Authentication state model
│   │   ├── repositories/
│   │   │   ├── auth_repository.dart # Auth operations interface
│   │   │   └── firestore_auth_repository.dart # Firebase auth implementation
│   │   └── services/
│   │       └── auth_service.dart # Auth business logic
│   └── user/              # User domain
│       ├── models/
│       │   ├── user.dart      # User profile model (single source of truth)
│       │   └── friend.dart    # Friendship model
│       ├── repositories/
│       │   ├── user_repository.dart # User operations interface
│       │   └── firestore_user_repository.dart # Firebase user implementation
│       └── services/
│           └── friend_service.dart # Friend management logic
│
├── features/              # Atomic feature modules
│   ├── create_bet/        # Create a new bet
│   │   ├── data/
│   │   │   └── create_bet_state.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── create_bet_screen.dart
│   │       └── widgets/
│   │           ├── challenge_form.dart
│   │           ├── reward_input.dart
│   │           ├── step_indicator.dart
│   │           ├── invite_code_dialog.dart
│   │           └── participant_selector.dart
│   │
│   ├── join_bet/         # Join with invite code
│   │   ├── data/
│   │   │   └── join_bet_state.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── join_bet_screen.dart
│   │       └── widgets/
│   │           ├── code_input.dart
│   │           └── join_confirmation.dart
│   │
│   ├── check_in/         # Perform a check-in
│   │   ├── data/
│   │   │   └── check_in_state.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── check_in_screen.dart
│   │       └── widgets/
│   │           └── check_in_button.dart
│   │
│   ├── add_reward/       # Add a reward to a bet
│   │   ├── data/
│   │   │   └── add_reward_state.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── add_reward_screen.dart
│   │       └── widgets/
│   │           └── reward_form.dart
│   │
│   └── view_progress/    # View bet progress
│       ├── data/
│       │   └── view_progress_state.dart
│       └── presentation/
│           ├── screens/
│           │   └── view_progress_screen.dart
│           └── widgets/
│               ├── progress_bar.dart
│               ├── bet_details.dart
│               ├── reward_list.dart
│               └── streak_counter.dart
│
└── presentation/         # App-wide UI
    ├── app/             # App-wide setup
    │   ├── app_router.dart    # Navigation (GoRouter with ShellRoute)
    │   └── app_theme.dart     # Theme + Colors (single file)
    │
    ├── screens/         # Main screens
    │   ├── explore/     # Explore screen and its widgets
    │   │   ├── explore_screen.dart    # Composes: View Progress + Add Reward
    │   │   └── widgets/              # Screen-specific widgets
    │   ├── track/      # Track screen and its widgets
    │   │   ├── track_screen.dart      # Composes: View Progress + Check In
    │   │   └── widgets/              # Screen-specific widgets
    │   ├── friends/    # Friends screen and its widgets
    │   │   ├── friends_screen.dart    # Uses: User domain services
    │   │   └── widgets/              # Screen-specific widgets
    │   └── profile/    # Profile screen and its widgets
    │       ├── profile_screen.dart    # Uses: Auth domain services
    │       └── widgets/              # Screen-specific widgets
    │
    └── shared/         # Truly shared components
        ├── buttons.dart     # All button variants (primary, secondary, text)
        ├── cards.dart       # All card variants (bet, reward, etc.)
        ├── forms.dart       # All form components (text field, dropdown, etc.)
        └── common.dart      # Other shared widgets (loading, avatar, etc.)
```

Key aspects of this structure:

1. **App Setup (`app/`)**
   - Navigation and theme configuration in one place
   - Single theme file that includes colors
   - Clear app-wide configuration

2. **Screens (`screens/`)**
   - Each screen has its own directory
   - Screen-specific widgets live with their screen
   - Clear ownership and boundaries
   - Better code splitting potential
   - Easier maintenance and refactoring

3. **Shared Components (`shared/`)**
   - Only truly shared components
   - Related widgets grouped in single files
   - Reduces file count and import complexity
   - Clear what's actually shared

This structure enables:
- Clear separation of concerns
- Easy code navigation
- Better maintainability
- Scalable development
- Minimal yet solid foundation

---

## Features & Flows

### Atomic Features Overview

Each feature is a single, focused user action that can be composed together in the UI:

1. **Create Bet**
   - **User Story:** "I want to create a new challenge."
   - Single, focused action
   - Clear start (FAB) and end (bet created)
   - Independent of other features

2. **Join Bet**
   - **User Story:** "I want to join a challenge using a code."
   - Single, focused action
   - Clear input (code) and output (joined)
   - Independent of other features

3. **Check In**
   - **User Story:** "I want to check in to my bet."
   - Single, discrete action
   - Clear time window
   - Independent of other features

4. **Add Reward**
   - **User Story:** "I want to add a reward to a bet."
   - Single contribution
   - Clear input and output
   - Independent of other features

5. **View Progress**
   - **User Story:** "I want to view my bet's progress."
   - Single, focused view
   - No state modification
   - Independent of other features
   - Includes:
     - Bet details display (challenge, status, duration)
     - Progress indicators (streak, jokers, rewards)
     - Reward list viewing
   - Uses `BetRepository` and `BetLifecycleService` for data
   - State class holds bet, streak, joker count, window times, and progress
   - All time calculations use UTC via `DateUtils`
   - UI components:
     - `BetDetails` widget for displaying bet information
     - `RewardList` widget for displaying bet rewards
     - `ProgressBar` widget for visual progress
     - `StreakCounter` widget for streak display
   - Handles bet completion, failure, and window transitions
   - Real-time updates for bet and check-in state

### Feature Composition

Features are composed in the UI to create complete user experiences:

1. **Explore Screen** (`presentation/screens/explore_screen.dart`)
   - Composes: View Progress + Add Reward
   - Shows:
     - Public bets
     - Progress indicators
     - Add reward buttons
     - Copy challenge option
   - Uses atomic features through their public APIs

2. **Track Screen** (`presentation/screens/track_screen.dart`)
   - Composes: View Progress + Check In
   - Shows active bets with:
     - Progress bar
     - Streak counter
     - Check-in button
     - Time window info
   - Uses atomic features through their public APIs

3. **Friends Screen** (`presentation/screens/friends_screen.dart`)
   - Uses User domain services
   - Shows friend list and their bets
   - Composes View Progress feature for friend bets

4. **Profile Screen** (`presentation/screens/profile_screen.dart`)
   - Uses Auth domain services
   - Shows user profile and settings
   - Composes View Progress for user's bets

### Implementation Details

1. **Create Bet Feature**
   - Entry: FAB on Explore tab or Copy Challenge button.
   - 3-step flow:
     1. **Challenge Step:**
        - Select category (BetCategory enum)
        - Enter challenge text (3-100 chars, 2 lines max)
        - Pick frequency (daily/weekly)
        - Choose duration (1-7 weeks)
        - Validation via `ValidationUtils.validateChallengeText()`
     2. **Reward Step:**
        - Add initial reward (required)
        - Select reward category (RewardCategory enum)
        - Validation via `ValidationUtils.validateRewardTitle()`
     3. **Participant Step:**
        - Choose "Bet on myself" or "Invite a friend"
        - Toggle bet visibility (public/private)
        - If inviting, generates invite code (ADJECTIVE-NOUN-999, 48h expiry)
        - Invite code stored in bet document with expiry

   - Uses `BetLifecycleService` for creation:
     ```dart
     Future<Bet> createBet({
       required String creatorId,
       required String challengeText,
       required BetCategory category,
       required BetFrequency frequency,
       required int durationInWeeks,
       required String initialRewardTitle,
       required RewardCategory initialRewardCategory,
       required BetVisibility visibility,
       String? participantId,
     }) async {
       // Validate inputs
       Bet.validate(
         challengeText: challengeText,
         category: category,
         frequency: frequency,
         durationInWeeks: durationInWeeks,
         visibility: visibility,
       );

       // Calculate time windows in local time
       final now = DateTime.now();
       // For daily bets, window starts at midnight of the current day
       final windowStart = DateTime(now.year, now.month, now.day);
       // Window ends at midnight of the next day
       final windowEnd = windowStart.add(const Duration(days: 1));
       // Next window starts at midnight of the next day
       final nextWindowStart = windowEnd;

       // Generate invite code if needed
       final String? inviteCode = participantId == null ? _generateInviteCode() : null;
       final DateTime? inviteCodeExpiry = inviteCode != null 
           ? now.add(const Duration(hours: 48))
           : null;

       // Create bet
       final bet = Bet(
         id: const Uuid().v4(),
         creatorId: creatorId,
         participantId: participantId ?? creatorId,  // Self-bet if no participant
         challengeText: challengeText,
         category: category,
         frequency: frequency,
         durationInWeeks: durationInWeeks,
         status: participantId == null ? BetStatus.pending : BetStatus.active,  // CRITICAL: Active when participant is set
         visibility: visibility,
         activatedAt: now,
         createdAt: now,
         streakCount: 0,
         jokerCount: 0,  // Start with 0 jokers
         rewardCount: 1,  // Initial reward
         isJoined: participantId != null,
         windowStart: windowStart,
         windowEnd: windowEnd,
         nextWindowStart: nextWindowStart,
         inviteCode: inviteCode,
         inviteCodeExpiry: inviteCodeExpiry,
       );

       // Create initial reward
       final reward = Reward(
         id: const Uuid().v4(),
         betId: bet.id,
         userId: creatorId,
         title: initialRewardTitle,
         category: initialRewardCategory,
         createdAt: now,
       );

       // Save to Firestore
       await _repository.createBet(bet);
       await _repository.addReward(bet.id, reward);

       return bet;
     }
     ```
   - **CRITICAL: Bet Status and Participant Relationship**
     - The bet's status is determined by whether a participant is set:
       1. **Self-Bets:**
          - `participantId` is set to `creatorId` (not null)
          - `status` is `active` (because participant is set)
          - No invite code is generated
          - Windows start immediately
       2. **Invite Bets:**
          - Initially:
            - `participantId` is null (no participant yet)
            - `status` is `pending` (because participant is null)
            - Invite code is generated
            - Windows are set to far future
          - After joining:
            - `participantId` is set to joining user's ID
            - `status` becomes `active` (because participant is set)
            - Invite code is cleared
            - Windows start from join time
     - This relationship is FUNDAMENTAL to the app's behavior
     - NEVER modify this logic without thorough testing
     - The status is ALWAYS determined by participant presence:
       - `participantId != null` → `BetStatus.active`
       - `participantId == null` → `BetStatus.pending`

   - Uses `BetRepository` for data access:
     ```dart
     Future<Bet> createBet(Bet bet);
     Future<void> updateBet(Bet bet);
     ```
   - Invite code generation in `BetLifecycleService`:
     ```dart
     String _generateInviteCode();
     ```

   - Validation and error handling:
     - Challenge validation:
       ```dart
       static String? validateChallengeText(String? value) {
         if (value == null || value.isEmpty) return 'Challenge text is required';
         if (value.length < 3) return 'Challenge text must be at least 3 characters';
         if (value.length > 100) return 'Challenge text must be at most 100 characters';
         if (value.split('\n').length > 2) return 'Challenge text must be at most 2 lines';
         return null;
       }
       ```
     - Duration validation:
       ```dart
       static String? validateDuration(int? value) {
         if (value == null) return 'Duration is required';
         if (value < 1 || value > 7) return 'Duration must be between 1 and 7 weeks';
         return null;
       }
       ```
     - Error handling via `AppError` with specific error types:
       - `ErrorType.validation`
       - `ErrorType.network`
       - `ErrorType.permission`
       - `ErrorType.state`

   - Offline support via `SecureStorage`:
     ```dart
     Future<void> queueOfflineAction(String action, Map<String, dynamic> data);
     Future<void> syncOfflineActions();
     ```
   - Invite code collision handling in `BetLifecycleService`
   - Time window calculation in UTC via `DateUtils`
   - No draft saving in v1.0 (explicitly not supported)

2. **Join Bet Feature**
   - Entry: Join tab with invite code input
   - Real-time validation via `Validation.validateInviteCode()`
   - Shows bet preview with:
     - Challenge details
     - Creator info
     - Reward pot
   - Confirmation step before joining

   - Uses `BetLifecycleService` directly for joining:
     ```dart
     Future<Bet> joinBet(String inviteCode, String userId) async {
       // Validate invite code
       final validationError = Validation.validateInviteCode(inviteCode);
       if (validationError != null) {
         throw AppError.validation(validationError);
       }

       // Get bet by invite code
       final bet = await _repository.getBetByInviteCode(inviteCode);
       if (bet == null) {
         throw AppError.notFound('Bet not found or invite code expired');
       }
       if (bet.isJoined) {
         throw AppError.state('Bet already joined');
       }

       // Update bet
       final updatedBet = bet.copyWith(
         participantId: userId,
         isJoined: true,
         inviteCode: null,
         inviteCodeExpiry: null,
       );

       // Save to Firestore
       await _repository.updateBet(updatedBet);

       return updatedBet;
     }
     ```
   - State management via `JoinBetState`

   - Feature module structure:
     ```
     join_bet/
     ├── data/
     │   └── join_bet_state.dart     # State management
     ├── presentation/
     │   ├── screens/
     │   │   └── join_bet_screen.dart # Main screen
     │   └── widgets/
     │       ├── code_input.dart      # Invite code input
     │       └── join_confirmation.dart # Confirmation dialog
     └── join_bet.dart               # Public API
     ```

   - Future enhancements:
     - Offline queue support via `SecureStorage`
     - Automatic friendship creation between bet creator and participant
     - Additional validation steps (e.g., checking bet status, invite code expiry)
     - Repository layer for additional data access patterns

3. **Check-in Feature**
   - Entry: Track tab or Bet Details
   - Real-time window status
   - Streak and joker tracking
   - Uses `BetLifecycleService` for check-ins:
     ```dart
     Future<CheckIn> performCheckIn(String betId, String userId) async {
       // Get and validate bet
       final bet = await _repository.getBet(betId);
       if (bet == null) {
         throw AppError.notFound('Bet not found');
       }
       if (bet.status != BetStatus.active) {
         throw AppError.state('Can only check in to active bets');
       }
       if (bet.participantId != userId) {
         throw AppError.permission('Only the participant can check in');
       }

       final now = DateTime.now();
       // For daily bets, check if within today's window (midnight to midnight)
       final isWithinWindow = now.isAfter(bet.windowStart) && 
                             now.isBefore(bet.windowEnd);

       // Create check-in
       final checkIn = CheckIn(
         id: const Uuid().v4(),
         betId: betId,
         userId: userId,
         timestamp: now,
         status: isWithinWindow ? CheckInStatus.success : CheckInStatus.joker,
         windowStart: bet.windowStart,
         windowEnd: bet.windowEnd,
       );

       // Calculate new streak and completion counts
       // Streak resets to 0 if using joker, completion only increases on successful check-ins
       final newStreakCount = isWithinWindow ? bet.streakCount + 1 : 0;
       final newCompletionCount = isWithinWindow ? bet.completionCount + 1 : bet.completionCount;
       final jokersToAward = isWithinWindow ? _getJokersToAward(newStreakCount) : 0;
       final newJokerCount = isWithinWindow 
           ? min(3, bet.jokerCount + jokersToAward)  // Cap at 3 jokers
           : bet.jokerCount;  // Joker was already used if needed

       // Update bet
       final updatedBet = bet.copyWith(
         lastCheckIn: now,
         streakCount: newStreakCount,
         completionCount: newCompletionCount,
         jokerCount: newJokerCount,
         windowStart: bet.windowStart,
         windowEnd: bet.windowEnd,
       );

       // Check if bet is complete or failed
       final finalBet = _updateBetStatus(updatedBet);

       // Save updates
       await _repository.updateBet(finalBet);
       return checkIn;
     }
     ```

   - **Joker System:**
     - Jokers are a safety net that prevents bet failure but don't count towards completion
     - When a joker is used:
       - Streak resets to 0 (to maintain motivation to not miss check-ins)
       - Completion count stays the same (jokers don't count as successful check-ins)
       - Joker count decreases by 1
     - Example: For a 14-day challenge:
       - Each successful check-in counts as 1/14 completed
       - Using a joker saves you from failing but doesn't count as 1/14 completed
       - You still need to do all 14 days to complete the challenge
       - The streak is purely motivational and resets when you use a joker

   - **Completion vs Streak:**
     - `completionCount`: Tracks actual successful check-ins (excluding jokers)
     - `streakCount`: Motivational counter that resets to 0 when using a joker
     - Bet completion is determined by `completionCount >= totalWindows`
     - Streak is used for:
       - Visual feedback (🔥 counter)
       - Joker awards (1 joker every 7 successful check-ins)
       - Motivation to maintain consistency

   - **Window Handling:**
     - When a window expires:
       - If no check-in and no jokers: Bet fails
       - If no check-in but has jokers: Uses joker, resets streak, keeps completion count
       - If check-in within window: Increases both streak and completion count
     - Jokers can only be used for missed windows
     - Maximum of 3 jokers at any time
     - Jokers are awarded every 7 successful check-ins

   - Batch Operations
     ```dart
     Future<void> addReward(String betId, Reward reward) async {
       final batch = _firestore.batch();
       batch.set(_rewards.doc(reward.id), reward.toFirestore());
       batch.update(_bets.doc(betId), {'rewardCount': FieldValue.increment(1)});
       await batch.commit();
     }
     ```

   - Offline queue
     ```dart
     Future<void> queueOfflineAction(String action, Map<String, dynamic> data) async {
       final queue = _prefs.getStringList('offline_queue') ?? [];
       queue.add(jsonEncode({
         'action': action,
         'data': data,
         'timestamp': DateTime.now().toIso8601String(),
       }));
       await _prefs.setStringList('offline_queue', queue);
     }
     ```

4. **Add Reward Feature**
   - Entry: Add Reward button on bet card/details
   - Reward input with validation
   - Category selection
   - Uses `BetLifecycleService` for rewards
   - Real-time reward list updates
   - Any user (including the participant) can add rewards to active bets
   - Rewards can be added by:
     - The bet creator
     - The bet participant
     - Other users (for public bets)
   - Offline queue support

5. **View Progress Feature**
   - Entry: Track tab or Bet Details
   - Progress bar shows percentage of completed check-ins
   - Streak counter (🔥) and joker display (🃏) are visible
   - Time window info shows current and next check-in windows
   - Check-in button is enabled only within the window; joker button is enabled if outside the window and jokers remain
   - Uses `BetRepository` and `BetLifecycleService` for data and check-ins
   - State class holds bet, streak, joker count, window times, and progress
   - All time calculations use UTC via `DateUtils`
   - Check-in only allowed within window or with available jokers
   - Error handling via `AppError`
   - UI disables actions and shows errors as needed
   - Handles bet completion, failure, and window transitions
   - Real-time updates for bet and check-in state

### Feature Integration

Features are integrated through:

1. **Navigation**
   ```dart
   final appRouter = GoRouter(
     routes: [
       GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
       GoRoute(path: '/create-bet', builder: (_, __) => const CreateBetScreen()),
       GoRoute(path: '/join-bet', builder: (_, __) => const JoinBetScreen()),
       GoRoute(path: '/bet/:id', builder: (_, state) => BetDetailsScreen(
         betId: state.pathParameters['id']!,
       )),
     ],
   );
   ```

2. **Dependency Injection**
   ```dart
   final createBetFeatureProvider = Provider<CreateBetFeature>((ref) {
     return CreateBetFeature(
       lifecycleService: ref.watch(betLifecycleServiceProvider),
       repository: ref.watch(createBetRepositoryProvider),
     );
   });
   ```

3. **State Management**
   ```dart
   class FeatureState {
     final bool isLoading;
     final String? error;
     final dynamic data;
     
     const FeatureState({
       this.isLoading = false,
       this.error,
       this.data,
     });
     
     FeatureState copyWith({/* ... */});
   }
   ```

4. **Error Handling**
   ```dart
   try {
     await feature.performAction();
   } on AppError catch (e) {
     setState(() => _state.error = e.message);
   }
   ```

### Key Implementation Aspects

1. **Clean Architecture**
   - Clear separation of concerns
   - Domain-driven design
   - Dependency injection
   - Feature independence

2. **State Management**
   - Immutable state objects
   - State notifiers for updates
   - Proper error handling
   - Loading states

3. **UI Components**
   - Reusable widgets
   - Form validation
   - Error display
   - Loading indicators

4. **Navigation**
   - GoRouter for routing
   - Deep linking support
   - Route parameters
   - Navigation guards

5. **Testing**
   - Unit tests for features
   - Widget tests for UI
   - Integration tests
   - Mock repositories

6. **Error Handling**
   - Consistent error types
   - User-friendly messages
   - Proper error display
   - Recovery options

7. **Performance**
   - Efficient state updates
   - Proper widget rebuilds
   - Image caching
   - Lazy loading

8. **Accessibility**
   - Semantic labels
   - Screen reader support
   - Color contrast
   - Keyboard navigation

## Testing Strategy

BetPot uses a comprehensive testing strategy that covers all layers of the application. Tests are organized to match the project structure and follow best practices for Flutter testing.

### Test User Switching System

For development and testing purposes, BetPot includes a simple test user switching system that allows developers to quickly switch between different user accounts using email/password authentication.

#### How It Works

1. **Test User Accounts**: Pre-configured test users with email/password authentication
2. **Simple Switching**: Direct sign out and sign in with email/password
3. **Automatic Profile Management**: User profiles are created/updated automatically
4. **Development Only**: Only available in debug builds

#### Available Test Users

- **Donut** (`donut@test.com` / `testpassword`)
  - Username: `donut`
  - Display Name: `Donut`
  - Account Type: Google

- **Caramelo** (`caramelo@test.com` / `testpassword`)
  - Username: `caramelo`
  - Display Name: `Caramelo`
  - Account Type: Google

- **Waffle** (`waffle@test.com` / `testpassword`)
  - Username: `waffle`
  - Display Name: `Waffle`
  - Account Type: Google

#### Usage

1. **Access**: Go to Settings → Development section (debug builds only)
2. **Switch User**: Tap "Switch" next to any test user
3. **Switch Back**: Tap "Switch to Anonymous" to return to anonymous mode
4. **Profile View**: Test users can view their profiles normally

#### Technical Implementation

- **TestUserSwitcher**: Simple email/password authentication
- **Firebase Auth**: Uses standard email/password sign-in
- **Profile Management**: Automatically creates/updates user profiles in Firestore
- **No Complex Persistence**: Relies on Firebase Auth's built-in persistence

#### Important Notes

- Test users must be created in Firebase Auth before use
- Profiles are automatically created on first switch
- Switching preserves all user data (bets, rewards, friendships)
- Simple and reliable - no custom persistence logic
- No impact on production builds or user experience

### Test Organization

```
test/
├── core/                    # Core layer tests
│   ├── utils/              # Utility tests
│   │   ├── date_utils_test.dart
│   │   ├── validation_test.dart
│   │   └── error_handling_test.dart
│   └── storage/            # Storage tests
│       ├── secure_storage_test.dart
│       └── shared_prefs_test.dart
│
├── domain/                 # Domain layer tests
│   ├── bet/               # Bet domain tests
│   │   ├── models/        # Model tests
│   │   │   ├── bet_test.dart
│   │   │   ├── reward_test.dart
│   │   │   └── check_in_test.dart
│   │   └── services/      # Service tests
│   │       └── lifecycle_service_test.dart
│   └── repositories/      # Repository tests
│       └── bet_repository_test.dart
│
├── features/              # Feature tests
│   ├── create_bet/        # Create bet feature tests
│   │   ├── create_bet_test.dart
│   │   └── widgets/       # Widget tests
│   │       ├── challenge_form_test.dart
│   │       └── reward_input_test.dart
│   ├── join_bet/         # Join bet feature tests
│   │   ├── join_bet_test.dart
│   │   └── widgets/
│   │       └── code_input_test.dart
│   ├── check_in/         # Check-in feature tests
│   │   ├── check_in_test.dart
│   │   └── widgets/
│   │       └── check_in_button_test.dart
│   ├── view_progress/     # View Progress feature tests
│   │   ├── view_progress_test.dart
│   │   └── widgets/
│   │       ├── progress_bar_test.dart
│   │       └── streak_counter_test.dart
│   └── [other_features]/ # Other features follow same pattern
│
└── integration/          # Integration tests
    ├── app_test.dart     # Full app flow tests
    └── offline_test.dart # Offline functionality tests
```

### Test Types

1. **Unit Tests**
   - Test individual classes and functions
   - Use mocks for dependencies
   - Focus on business logic
   - Example:
     ```dart
     void main() {
       group('BetLifecycleService', () {
         late MockBetRepository mockRepository;
         late BetLifecycleService service;

         setUp(() {
           mockRepository = MockBetRepository();
           service = BetLifecycleService(repository: mockRepository);
         });

         test('createBet validates inputs', () async {
           expect(
             () => service.createBet(
               creatorId: 'user1',
               challengeText: '',  // Invalid
               category: BetCategory.routine,
               frequency: BetFrequency.daily,
               durationInWeeks: 1,
               initialRewardTitle: 'Reward',
               initialRewardCategory: RewardCategory.selfCare,
             ),
             throwsA(isA<AppError>().having(
               (e) => e.type,
               'error type',
               ErrorType.validation,
             )),
           );
         });
       });
     }
     ```

2. **Widget Tests**
   - Test UI components
   - Use `tester` for interactions
   - Mock providers
   - Example:
     ```dart
     void main() {
       testWidgets('CheckInButton shows streak and jokers', (tester) async {
         final mockState = CheckInState(
           streakCount: 5,
           jokerCount: 2,
           canCheckIn: true,
         );

         await tester.pumpWidget(
           ProviderScope(
             overrides: [
               checkInStateProvider.overrideWithValue(mockState),
             ],
             child: const MaterialApp(
               home: CheckInButton(betId: 'bet1'),
             ),
           ),
         );

         expect(find.text('🔥 5'), findsOneWidget);
         expect(find.text('🃏 2'), findsOneWidget);
       });
     }
     ```

3. **Integration Tests**
   - Test feature flows
   - Use real repositories
   - Test offline behavior
   - Example:
     ```dart
     void main() {
       IntegrationTestWidgetsFlutterBinding.ensureInitialized();

       testWidgets('Create and join bet flow', (tester) async {
         // Start app
         await tester.pumpWidget(const BetPotApp());
         await tester.pumpAndSettle();

         // Create bet
         await tester.tap(find.byIcon(Icons.add));
         await tester.pumpAndSettle();
         await tester.enterText(
           find.byType(ChallengeForm),
           'Test challenge',
         );
         // ... complete bet creation

         // Verify bet created
         expect(find.text('Test challenge'), findsOneWidget);

         // Join bet
         await tester.tap(find.byIcon(Icons.person_add));
         await tester.pumpAndSettle();
         await tester.enterText(
           find.byType(CodeInput),
           'HAPPY-PANDA-123',
         );
         // ... complete bet joining

         // Verify bet joined
         expect(find.text('Active'), findsOneWidget);
       });
     }
     ```

### Test Coverage

1. **Core Layer**
   - Utility functions: 100% coverage
   - Storage operations: 100% coverage
   - Error handling: 100% coverage
   - Date handling: 100% coverage

2. **Domain Layer**
   - Models: 100% coverage
     - Constructor validation
     - Firestore serialization
     - Equality and hashCode
     - copyWith methods
   - Services: 100% coverage
     - Business logic
     - State transitions
     - Error handling
   - Repositories: 100% coverage
     - CRUD operations
     - Query patterns
     - Error handling

3. **Feature Layer**
   - Feature logic: 100% coverage
   - State management: 100% coverage
   - Widgets: 90% coverage
     - User interactions
     - Error states
     - Loading states
   - Navigation: 100% coverage

4. **Integration**
   - Critical flows: 100% coverage
     - Bet creation
     - Bet joining
     - Check-ins
     - Rewards
   - Offline behavior: 100% coverage
   - Error recovery: 100% coverage

### Mocking Strategy

1. **Repository Mocks**
   ```dart
   @GenerateMocks([BetRepository])
   void main() {
     late MockBetRepository mockRepository;

     setUp(() {
       mockRepository = MockBetRepository();
       when(mockRepository.getBet(any)).thenAnswer(
         (_) async => Bet(/* ... */),
       );
     });
   }
   ```

2. **Service Mocks**
   ```dart
   @GenerateMocks([BetLifecycleService])
   void main() {
     late MockBetLifecycleService mockService;

     setUp(() {
       mockService = MockBetLifecycleService();
       when(mockService.createBet(any)).thenAnswer(
         (_) async => Bet(/* ... */),
       );
     });
   }
   ```

3. **Provider Mocks**
   ```dart
   void main() {
     testWidgets('Feature with mocked provider', (tester) async {
       await tester.pumpWidget(
         ProviderScope(
           overrides: [
             featureProvider.overrideWithValue(mockFeature),
           ],
           child: const MaterialApp(
             home: FeatureScreen(),
           ),
         ),
       );
     });
   }
   ```

### Test Data

1. **Test Fixtures**
   ```dart
   class TestFixtures {
     static Bet createTestBet({
       String? id,
       String? creatorId,
       BetStatus? status,
     }) {
       return Bet(
         id: id ?? 'test_bet_1',
         creatorId: creatorId ?? 'test_user_1',
         // ... other fields with test values
       );
     }

     static Reward createTestReward({
       String? id,
       String? betId,
       String? userId,
     }) {
       return Reward(
         id: id ?? 'test_reward_1',
         betId: betId ?? 'test_bet_1',
         userId: userId ?? 'test_user_1',
         // ... other fields with test values
       );
     }
   }
   ```

2. **Firestore Test Data**
   ```dart
   class FirestoreTestData {
     static Future<void> seedTestData(FirebaseFirestore firestore) async {
       final batch = firestore.batch();
       
       // Add test bets
       batch.set(
         firestore.collection('bets').doc('test_bet_1'),
         TestFixtures.createTestBet().toFirestore(),
       );
       
       // Add test rewards
       batch.set(
         firestore.collection('rewards').doc('test_reward_1'),
         TestFixtures.createTestReward().toFirestore(),
       );
       
       await batch.commit();
     }
   }
   ```

### CI/CD Integration

1. **GitHub Actions**
   ```yaml
   name: Tests
   on: [push, pull_request]
   jobs:
     test:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v2
         - uses: subosito/flutter-action@v2
         - run: flutter test --coverage
         - uses: codecov/codecov-action@v2
   ```

2. **Coverage Requirements**
   - Minimum coverage: 90%
   - Critical paths: 100%
   - Failing tests block PR merge
   - Coverage reports in PR comments

### Best Practices

1. **Test Organization**
   - One test file per class
   - Group related tests
   - Clear test names
   - Proper setup/teardown

2. **Test Quality**
   - Independent tests
   - No test interdependence
   - Clear assertions
   - Proper error messages

3. **Performance**
   - Fast test execution
   - Minimal setup
   - Efficient mocks
   - Proper cleanup

4. **Maintenance**
   - Regular test updates
   - Remove obsolete tests
   - Update test data
   - Review coverage reports

## Deployment Strategy

BetPot uses a streamlined deployment process for both Android and iOS platforms, with automated builds and releases through GitHub Actions.

### Build Configuration

1. **Android (`android/app/build.gradle`)**
   ```gradle
   android {
     defaultConfig {
       applicationId "com.betpot.app"
       minSdkVersion 21
       targetSdkVersion 33
       versionCode 1
       versionName "1.0.0"
     }

     buildTypes {
       release {
         signingConfig signingConfigs.release
         minifyEnabled true
         shrinkResources true
         proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
       }
     }
   }
   ```

2. **iOS (`ios/Runner.xcodeproj`)**
   ```ruby
   # Podfile
   platform :ios, '12.0'
   target 'Runner' do
     use_frameworks!
     use_modular_headers!
     flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
   end
   ```

### Release Process

1. **Version Management**
   - Semantic versioning (MAJOR.MINOR.PATCH)
   - Version bump via GitHub Actions
   - Changelog generation
   - Release notes automation

2. **Build Pipeline**
   ```yaml
   name: Release
   on:
     push:
       tags:
         - 'v*'

   jobs:
     build:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v2
         - uses: subosito/flutter-action@v2
         
         # Android build
         - name: Build Android APK
           run: flutter build apk --release
         
         # iOS build
         - name: Build iOS IPA
           run: flutter build ipa --release
         
         # Upload artifacts
         - name: Upload Android APK
           uses: actions/upload-artifact@v2
           with:
             name: app-release.apk
             path: build/app/outputs/flutter-apk/app-release.apk
         
         - name: Upload iOS IPA
           uses: actions/upload-artifact@v2
           with:
             name: Runner.ipa
             path: build/ios/ipa/Runner.ipa
   ```

3. **Release Steps**
   - Tag release in GitHub
   - Trigger build pipeline
   - Run automated tests
   - Generate release notes
   - Upload to stores
   - Notify team

### Store Deployment

1. **Google Play Store**
   - Production track
   - Beta testing track
   - Internal testing track
   - Staged rollouts
   - Release checklist:
     ```markdown
     - [ ] Version code updated
     - [ ] Release notes prepared
     - [ ] Screenshots updated
     - [ ] Content rating verified
     - [ ] Privacy policy updated
     - [ ] Store listing reviewed
     - [ ] Beta testing completed
     - [ ] Production rollout planned
     ```

2. **Apple App Store**
   - App Store Connect setup
   - TestFlight distribution
   - Production release
   - Release checklist:
     ```markdown
     - [ ] Version number updated
     - [ ] Release notes prepared
     - [ ] Screenshots updated
     - [ ] App privacy details verified
     - [ ] App Store listing reviewed
     - [ ] TestFlight testing completed
     - [ ] Production release approved
     ```

### Environment Configuration

1. **Environment Variables**
   ```dart
   // lib/core/config/app_config.dart
   class AppConfig {
     static const String firebaseProjectId = String.fromEnvironment(
       'FIREBASE_PROJECT_ID',
       defaultValue: 'betpot-dev',
     );
     
     static const String apiBaseUrl = String.fromEnvironment(
       'API_BASE_URL',
       defaultValue: 'https://api.betpot.app',
     );
     
     // ... other config values
   }
   ```

2. **Build Flavors**
   ```yaml
   # android/app/build.gradle
   flavorDimensions "environment"
   productFlavors {
     dev {
       dimension "environment"
       applicationIdSuffix ".dev"
       resValue "string", "app_name", "BetPot Dev"
     }
     prod {
       dimension "environment"
       resValue "string", "app_name", "BetPot"
     }
   }
   ```

### Security Measures

1. **Code Signing**
   - Android keystore management
   - iOS certificates and profiles
   - Secure key storage
   - Automated signing in CI

2. **App Security**
   - ProGuard/R8 for Android
   - App Transport Security for iOS
   - Secure storage for sensitive data
   - Certificate pinning

3. **Firebase Security**
   - Security rules enforcement
   - API key restrictions
   - Authentication rules
   - Database access control

### Monitoring & Analytics

1. **Crash Reporting**
   ```dart
   // lib/core/utils/error_reporting.dart
   class ErrorReporting {
     static Future<void> initialize() async {
       await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
       FlutterError.onError = (FlutterErrorDetails details) {
         FirebaseCrashlytics.instance.recordFlutterError(details);
       };
     }
   }
   ```

2. **Analytics**
   ```dart
   // lib/core/utils/analytics.dart
   class Analytics {
     static Future<void> logEvent({
       required String name,
       Map<String, dynamic>? parameters,
     }) async {
       await FirebaseAnalytics.instance.logEvent(
         name: name,
         parameters: parameters,
       );
     }
   }
   ```

3. **Performance Monitoring**
   ```dart
   // lib/core/utils/performance.dart
   class Performance {
     static Future<void> startTrace(String name) async {
       final trace = FirebasePerformance.instance.newTrace(name);
       await trace.start();
       return trace;
     }
   }
   ```

### Rollback Strategy

1. **Emergency Rollback**
   - Quick version revert
   - Store listing update
   - User notification
   - Root cause analysis

2. **Staged Rollout**
   - 10% → 50% → 100%
   - Monitoring at each stage
   - Automated rollback triggers
   - User feedback collection

### Post-Deployment

1. **Monitoring**
   - Crash reports
   - User feedback
   - Performance metrics
   - Error rates

2. **Support**
   - Issue tracking
   - User support
   - Bug fixes
   - Hot fixes

3. **Documentation**
   - Release notes
   - API documentation
   - User guides
   - Developer docs

### Future Improvements

1. **Automation**
   - Automated store submissions
   - Automated changelog generation
   - Automated screenshot updates
   - Automated translation management

2. **Testing**
   - Automated UI testing
   - Performance testing
   - Security scanning
   - Accessibility testing

3. **Monitoring**
   - Real-time analytics
   - Custom dashboards
   - Alert systems
   - User behavior tracking

## Maintenance & Support

### Issue Tracking & Triage

- **Issue Tracking:**  
  – Use a centralized issue tracker (e.g., GitHub Issues) to log bugs, feature requests, and enhancements.  
  – Label issues (e.g., "bug", "enhancement", "documentation") and assign them to team members.  
  – Triage incoming issues promptly (e.g., daily or weekly) to decide on priority and next steps.

- **Bug Reporting & Hotfix Workflow:**  
  – Encourage detailed bug reports (steps to reproduce, expected vs. actual behavior, logs, screenshots).  
  – For critical bugs, follow a hotfix workflow (e.g., branch off master, fix, test, merge, and deploy a patch release).  
  – Automate regression tests (unit, widget, and integration) to catch regressions early.

### Dependency Management & Upgrades

- **Dependency Management:**  
  – Regularly audit and upgrade dependencies (Flutter, Dart, Firebase, etc.) to patch security vulnerabilities and adopt new features.  
  – Pin dependency versions (e.g., in pubspec.yaml) and document upgrade decisions (e.g., in a changelog or upgrade guide).  
  – Use automated dependency update tools (e.g., Dependabot) to notify the team of available upgrades.

- **Upgrade Workflow:**  
  – Test upgrades in a staging (or dev) environment before rolling out to production.  
  – Document breaking changes and migration steps (e.g., in a "migration guide" or release notes).  
  – Schedule periodic dependency reviews (e.g., monthly or quarterly) to ensure the project remains up-to-date.

### Documentation Maintenance

- **Internal Documentation:**  
  – Keep internal documentation (e.g., BetPot_Source_of_Truth.md, inline code comments, READMEs) up-to-date.  
  – Document architectural decisions, design patterns, and coding standards (e.g., via ADRs or a "docs" folder).  
  – Encourage team members to update docs as they modify or refactor code.

- **User & Community Documentation:**  
  – Maintain (or plan) user guides, FAQs, and onboarding docs (e.g., via a wiki or a "docs" site).  
  – Gather and incorporate user feedback (e.g., via surveys, support tickets, or community forums) to improve docs.

### Community Support & Feedback

- **Community Engagement:**  
  – Engage with users (e.g., via a community forum, Discord, or social media) to gather feedback, answer questions, and foster a community.  
  – Consider a "beta" or "early access" program to involve power users in testing and feature planning.

- **Feedback Loop:**  
  – Regularly review and act on user feedback (e.g., via surveys, support tickets, or community discussions).  
  – Use analytics (e.g., Firebase Analytics) to monitor user behavior and identify pain points.

### Long-Term Maintenance Strategy

- **Code Health & Refactoring:**  
  – Conduct periodic code reviews and refactoring sessions (e.g., quarterly) to remove technical debt, improve readability, and ensure adherence to best practices.  
  – Use static analysis (e.g., Dart's linter, Flutter's "flutter analyze") and automated tests (unit, widget, integration) to maintain code quality.

- **Monitoring & Observability:**  
  – Monitor app performance (e.g., via Firebase Performance Monitoring) and crash reports (e.g., via Firebase Crashlytics) to proactively address issues.  
  – Set up alerts (e.g., via Slack or email) for critical errors or performance degradations.

- **Future Roadmap & Iteration:**  
  – Maintain a roadmap (e.g., via a project board or roadmap document) outlining upcoming features, improvements, and milestones.  
  – Iterate on the roadmap based on user feedback, analytics, and team priorities.

## SoT Maintenance
- This document is a living source of truth. Update it whenever you:
  - Add or reorganize features
  - Change model fields
  - Update validation or error handling patterns
  - Adopt new architectural conventions
- Regularly review the SoT to ensure it matches the codebase and team practices.

## Navigation (Updated)

BetPot uses GoRouter for all navigation, with a persistent bottom navigation bar (tabs) implemented using a ShellRoute. The app follows an anonymous-first authentication approach, where users are automatically signed in anonymously when they first open the app. The settings screen (accessible via the app bar) provides options for signing in with Google and managing the user's account.

### Main Navigation Structure

- **ShellRoute** provides the bottom navigation bar and hosts the main tabs:
  - `/` → Explore (home screen)
  - `/track` → Track (active bets)
  - `/join` → Join (join with invite code)
  - `/friends` → Friends (social features)
- **App Bar** provides global actions:
  - Settings icon → Opens settings screen
- **Floating Action Button (FAB)**
  - Appears only on the Explore tab
  - Positioned above bottom navigation bar
  - Launches create bet flow
  - Uses standard Material Design elevation
  - Includes tooltip for accessibility
  - Rationale: Explore tab is the natural place for bet creation as it's where users discover bets

### Friends Screen Functionality

The Friends screen (`/friends`) is a view-only screen with specific limitations:

**What it DOES:**
- Shows your list of friends
- For each friend, allows you to:
  - View their profile
  - See their bets (active/completed/failed)
- Displays bet visibility:
  - Public bets are visible to everyone
  - Private bets are only visible to creator and participant

**What it does NOT:**
- No messaging functionality
- No direct bet joining (joining is ONLY through invite codes)
- No public bet discovery/joining
- No bet creation
- No manual friend requests (friendships are created automatically)

**Friendship System Rules:**
1. **Automatic Creation:**
   - Friendships are created automatically when a user joins another user's bet
   - This happens in two scenarios:
     - When User A creates a bet and User B joins it
     - When User B creates a bet and User A joins it
   - The friendship is created immediately upon joining the bet
   - Only one friendship record exists per user pair

2. **Permanent Relationships:**
   - Friendships are permanent and cannot be manually removed
   - Friendships are only deleted when a user's account is deleted
   - No manual friend requests or friend removal functionality

3. **Friendship Storage:**
   - Each friendship is stored as a single record in the `friends` collection
   - Records contain:
     - `id`: Unique friendship ID
     - `userId1`: First user's ID (lexicographically smaller)
     - `userId2`: Second user's ID (lexicographically larger)
     - `createdAt`: When the friendship was created
   - User IDs are stored in lexicographical order for consistency

**Bet Joining Rules:**
- Bet joining is EXCLUSIVELY through invite codes
- The Join tab (`/join`) is the only way to join bets
- Public/private visibility only affects what you can see, not how you join
- No "Join" buttons or direct joining from the Friends screen
- Joining a bet automatically creates a friendship between the creator and participant

### Authentication Flow

1. **Anonymous-First Authentication**
   - Users are automatically signed in anonymously when they first open the app
   - The `AuthWrapper` widget handles this in its `initState`:
     ```dart
     @override
     void initState() {
       super.initState();
       _attemptAnonymousSignIn();
     }

     Future<void> _attemptAnonymousSignIn() async {
       final authState = await authService.getAuthState();
       if (!authState.isAuthenticated) {
         await authService.signInAnonymously();
       }
     }
     ```

2. **Sign In Options**
   - Available in the Settings screen
   - For anonymous users:
     - "Sign in with Google" option
   - For signed-in users:
     - "View Profile" option
     - "Sign Out" option

3. **Auth State Management**
   - `AuthState` model tracks:
     - Current user (Firebase User)
     - Auth provider (anonymous, google)
     - Authentication status
     - Loading state
     - Error state
   - `AuthService` coordinates:
     - Anonymous sign-in
     - Google sign-in
     - Sign out
     - Profile management

### Settings Screen

The settings screen (`SettingsScreen`) provides a centralized location for account management and app configuration:

1. **Account Section**
   - For anonymous users:
     - Sign in with Google option
   - For signed-in users:
     - View Profile option
     - Sign Out option

2. **App Settings Section**
   - Notifications settings
   - Theme settings (light/dark mode)

3. **About Section**
   - About BetPot
   - Privacy Policy
   - Terms of Service

The settings screen is accessible via the app bar's settings icon and uses the `AuthWrapper` to ensure proper authentication state handling.

This approach ensures deep linking, state preservation, and a modern, scalable navigation structure for BetPot.

### Domain Models & Repositories

#### Auth Domain

The auth domain handles authentication state and operations, focusing solely on auth concerns:

1. **AuthState Model** (`auth/models/auth_state.dart`)
   - Represents the current authentication state
   - Fields:
     - `firebaseUser`: The Firebase Auth user (if authenticated)
     - `provider`: Auth provider (anonymous, google)
     - `isAuthenticated`: Whether user is signed in
     - `isLoading`: Loading state for auth operations
     - `error`: Any auth-related error
   - Constructors:
     - `AuthState.unauthenticated()`: Initial state
     - `AuthState.loading()`: During auth operations
     - `AuthState.error(String message)`: Auth error state
     - `AuthState.authenticated(firebase_auth.User user, AuthProvider provider)`: Signed in state

2. **AuthRepository** (`auth/repositories/auth_repository.dart`)
   - Interface for auth operations
   - Methods:
     - `getAuthState()`: Get current auth state
     - `signInAnonymously()`: Sign in as guest
     - `signInWithGoogle()`: Sign in with Google
     - `signOut()`: Sign out current user

3. **FirestoreAuthRepository** (`auth/repositories/firestore_auth_repository.dart`)
   - Firebase implementation of AuthRepository
   - Coordinates with UserRepository for profile management
   - Handles auth state transitions
   - Creates/updates user profiles during sign-in

4. **AuthService** (`auth/services/auth_service.dart`)
   - Business logic for auth operations
   - Coordinates between auth and user domains
   - Ensures user profiles are created during sign-in
   - Provides methods for UI layer:
     - `getAuthState()`
     - `signInAnonymously()`
     - `signInWithGoogle()`
     - `signOut()`
     - `getCurrentUserProfile()`

#### User Domain

The user domain manages user profiles and social features, serving as the single source of truth for user data:

1. **User Model** (`user/models/user.dart`)
   - Single source of truth for user data
   - Fields:
     - `id`: Firebase Auth UID
     - `username`: Unique username (3-15 chars)
     - `displayName`: Display name (3-20 chars)
     - `photoUrl`: Profile photo URL
     - `accountType`: Account type (guest, google)
     - `createdAt`: Account creation timestamp
     - `updatedAt`: Last update timestamp
   - Methods:
     - `fromFirestore()`: Create from Firestore document
     - `toFirestore()`: Convert to Firestore data
     - `copyWith()`: Create modified copy

2. **Friend Model** (`user/models/friend.dart`)
   - Represents a permanent friendship between two users
   - Fields:
     - `id`: Unique friendship ID
     - `userId1`: First user's ID (lexicographically smaller)
     - `userId2`: Second user's ID (lexicographically larger)
     - `createdAt`: When the friendship was created
   - Methods:
     - `fromFirestore()`: Create from Firestore document
     - `toFirestore()`: Convert to Firestore data
     - `copyWith()`: Create modified copy
   - No status or request fields (friendships are permanent)

3. **UserRepository** (`user/repositories/user_repository.dart`)
   - Interface for user operations
   - Methods:
     - User Profile Operations:
       - `createUser(User user)`
       - `getUser(String userId)`
       - `getUsers(List<String> userIds)`
       - `updateUser(String userId, {displayName, photoUrl})`
       - `deleteUser(String userId)`
       - `searchUsers(String query)`
     - Friend Operations:
       - `getFriends()`: Get all friendships for current user
       - `createFriendship(String userId1, String userId2)`: Create permanent friendship
       - `areFriends(String userId1, String userId2)`: Check if users are friends
     - Bet Operations:
       - `getUserBets(String userId)`
     - Validation Methods:
       - `validateDisplayName(String? displayName)`
       - `validateUsername(String? username)`

4. **FirestoreUserRepository** (`user/repositories/firestore_user_repository.dart`)
   - Firebase implementation of UserRepository
   - Handles all user data operations
   - Implements validation rules
   - Manages friendships in Firestore:
     - Stores friendships with consistent user ID ordering
     - Checks for existing friendships before creating new ones
     - Handles friendship creation during bet joining
   - Error handling via AppError types
   - Batch operations for data consistency

### Domain Relationships

1. **Auth-User Coordination**
   - Auth domain handles sign-in/out
   - User domain manages profiles
   - AuthService coordinates between domains
   - Flow:
     1. User signs in via AuthService
     2. AuthService gets AuthState
     3. If authenticated, creates/updates user profile
     4. UI layer uses AuthService for auth and UserRepository for profile

2. **Data Flow**
   - Auth domain: Firebase Auth state
   - User domain: Firestore user profiles
   - Bet domain: Firestore bets and rewards
   - Clear separation of concerns
   - Single source of truth for user data

3. **Error Handling**
   - Consistent error types via AppError
   - Validation errors for user input
   - Network errors for Firebase operations
   - Permission errors for unauthorized actions
   - State errors for invalid operations

### Bet Visibility System

The app uses a flexible visibility system for bets that adapts based on the bet type:

1. **Self-Bets**
   - **Public**
     - Visible to all users
     - Can be discovered in the Explore tab
     - Can be joined by any user
     - Show up in public feeds
     - Can receive rewards from any user
   - **Private**
     - Only visible to the creator
     - Not discoverable in public feeds
     - Cannot be joined by others
     - Only visible in creator's Track tab
     - Can only receive rewards from creator

2. **Invite Bets**
   - **Public**
     - Visible to all users
     - Can be discovered in the Explore tab
     - Can only be joined via invite code
     - Show up in public feeds
     - Can receive rewards from any user
   - **Private**
     - Only visible to creator and participant
     - Not discoverable in public feeds
     - Can only be joined via invite code
     - Only visible to involved users in their Track tab
     - Can only receive rewards from involved users

Visibility Rules:
- When creating a bet, users can toggle between public and private
- Private bets are automatically created when using invite codes
- Public bets can be discovered by anyone
- Users can always see their own bets (both public and private)
- The visibility setting cannot be changed after bet creation
- For invite bets, private visibility ensures only the creator and participant can see the bet

## UX Principles

BetPot follows these core UX principles to ensure a clean, intuitive, and powerful user experience:

1. **Progressive Disclosure**
   - Show only essential information by default
   - Use tooltips for additional context
   - Reveal complex details only when relevant
   - Keep the interface uncluttered while maintaining functionality
   - Example: Participant selector shows main options with tooltips for details

2. **Visual Hierarchy**
   - Clear section titles with tooltips for context
   - Card-based layout for distinct sections
   - Visual feedback for selected options
   - Icons to reinforce meaning
   - Consistent spacing and typography
   - Example: Create bet flow uses cards with clear titles and visual feedback

3. **Minimal but Powerful**
   - Focus on essential actions
   - Provide clear, concise options
   - Use visual feedback for selections
   - Maintain a clean, uncluttered interface
   - Example: Participant selector uses tappable cards with clear visual feedback

4. **Contextual Information**
   - Show relevant information based on user choices
   - Use tooltips for additional context
   - Provide clear, concise explanations
   - Example: Visibility options show different messaging for self-bets vs invite bets

5. **Consistent Design Language**
   - Reusable components
   - Material Design 3 color system
   - Clear visual hierarchy
   - Consistent spacing and typography
   - Example: Shared option components (_ParticipantOption, _VisibilityOption)

6. **UI Component Development Rules**
   - ALWAYS review existing implementations first
   - Understand current UI patterns and components
   - Only suggest improvements if needed
   - Never propose new layouts without reviewing existing code
   - Follow established patterns in the codebase
   - Example: ActiveBetCard follows established patterns for bet cards

### Track Screen Bet Card UI Specification

The bet card in the track screen MUST follow this exact layout:

1. **Header Row**
   - Left: Bet Category (e.g., "Fitness", "Health", "Learning", "Productivity")
   - Right: Info icon (ℹ️) - Opens bet progress view
   - Full width, proper padding

2. **Title Row**
   - Challenge text
   - Full width, proper padding
   - Clear typography

3. **Frequency Row**
   - Bet frequency ("Daily" or "Weekly")
   - Full width, proper padding
   - Distinct typography from title

4. **Progress Row**
   - Progress bar taking full width
   - Distinct visual design for filled/unfilled portions
   - Proper padding

5. **Stats Row**
   - Left to right:
     - Completion ratio (e.g., "7/14")
     - Streak icon (🔥) and value
     - Joker icon (🃏) and value
   - Proper spacing between elements

6. **Rewards Row**
   - Left: Gift icon (🎁) and reward count
   - Right: Plus icon (➕) - Opens add reward
   - Both icons are interactable
   - Proper spacing

7. **Check-in Button Row**
   - Full width button
   - "CHECK IN NOW" text
   - Proper padding and elevation
   - IMPORTANT: There is ONLY ONE button for check-ins
   - The button automatically handles both regular check-ins and joker usage:
     * Within window: Performs regular check-in
     * Outside window with jokers: Automatically uses a joker
     * Outside window without jokers: Button is disabled
   - NO separate "USE JOKER" button should ever be implemented
   - This is a critical UI requirement that must never be violated

8. **Time Window Row**
   - Next check-in window information
   - Clear typography
   - Proper padding

This layout MUST be maintained consistently across all bet cards in the track screen. Any deviations from this specification require explicit approval and documentation.

### Window System (CRITICAL)

1. **Window Activation:**
   - Window starts exactly when bet becomes active
   - For self-bets: When created (participantId = creatorId)
   - For invite bets: When joined (participantId filled with joiner's ID)
   - No windows exist before activation

2. **Window Duration:**
   - Daily frequency: Exactly 24 hours from window start
   - Weekly frequency: Exactly 7 days from window start
   - No gaps between windows
   - Next window starts immediately after previous window ends

3. **Window Status Messages:**
   - If check-in not done:
     - Show when current window ends
     - Format: "Window ends at [time] [today/tomorrow/date]"
   - If check-in done:
     - Show when next window opens
     - Format: "Next window opens at [time] [today/tomorrow/date]"

4. **Check-in Button:**
   - Single button for all check-in actions
   - States:
     - Active window, not checked in:
       - Text: "Check in"
       - Enabled: true
     - Active window, checked in:
       - Text: "Done"
       - Enabled: false
     - Outside window:
       - Button not shown
   - No separate joker button or UI
   - Jokers are handled automatically by the system

5. **Window Transitions:**
   - When window ends:
     - If check-in done: Start next window immediately
     - If no check-in and no jokers: Bet fails
     - If no check-in but has jokers: System automatically uses joker

### ⚠️ CRITICAL: lastCheckIn Behavior ⚠️

**IMPORTANT**: The `lastCheckIn` field represents the **last successful check-in timestamp** and does NOT change when windows transition.

**Example:**
- Window 1: 15:11:09 to 15:12:09
- User checks in at: 15:11:30
- `lastCheckIn` = 15:11:30
- Window 2: 15:12:09 to 15:13:09
- `lastCheckIn` still = 15:11:30 (unchanged)

**Window Check-in Detection:**
To determine if there's a check-in in the current window, compare `lastCheckIn` with current window boundaries:
- If `lastCheckIn` is within current window: ✅ Check-in exists
- If `lastCheckIn` is before current window: ❌ No check-in in current window

**UI Behavior:**
- When Window 2 starts, check-in button becomes interactive again
- Button state is determined by current window, not previous windows
- `lastCheckIn` time is only updated when a new check-in is performed

**NEVER** update `lastCheckIn` during window transitions - this field should only change when a user actually performs a check-in.

## Wishlist System

BetPot includes a simple wishlist system that allows users to save reward ideas they see in public bets and friends' bets for future use.

### Core Concept

1. **Wishlist Scope:**
   - Users can add rewards from public bets in the Explore screen
   - Users can add rewards from friends' bets
   - Users cannot add rewards from their own bets
   - Wishlists are public and visible to all users

2. **Wishlist Item Structure:**
   - Reward title (text only)
   - Reward category (RewardCategory enum)
   - Timestamp when added
   - No source bet information stored (minimal data)

3. **Wishlist Display:**
   - Simple chronological list (newest first)
   - Filterable by category (default: "All")
   - Paginated for performance (not infinite scroll)
   - No search functionality in v1.0

### User Experience

1. **Heart Icon Behavior:**
   - Unfilled heart (♡) when not in wishlist
   - Filled heart (♥) when in wishlist
   - Instant add/remove with minimal visual feedback
   - Positioned naturally to the right of reward text

2. **Wishlist Management:**
   - Users can remove items with tap on dismiss cross (×)
   - Permanent deletion (no undo)
   - No editing of wishlist items
   - No "clear all" option
   - Add new items similar to adding rewards to bet pots

3. **Privacy:**
   - Wishlists are public only
   - All users can view any user's wishlist
   - No private wishlist option in v1.0

### Technical Implementation

1. **Data Storage:**
   - Separate `wishlists` collection in Firestore
   - Document structure:
     ```dart
     {
       "id": "wishlist_item_id",
       "userId": "user_id",
       "title": "Reward title",
       "category": "RewardCategory enum value",
       "createdAt": "timestamp"
     }
     ```

2. **Performance Optimization:**
   - Paginated loading (20 items per page)
   - Lazy loading of wishlist status
   - Minimal data transfer
   - Efficient queries with indexes

3. **Integration Points:**
   - Available when creating bets
   - Available when adding rewards to bet pots
   - Accessible from user profile
   - Modal presentation with context-aware UI

### Data Models

#### WishlistItem Model
```dart
class WishlistItem {
  final String id;
  final String userId;
  final String title;
  final RewardCategory category;
  final DateTime createdAt;

  const WishlistItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.createdAt,
  });

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'userId': userId,
    'title': title,
    'category': category.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory WishlistItem.fromFirestore(Map<String, dynamic> data) {
    return WishlistItem(
      id: data['id'],
      userId: data['userId'],
      title: data['title'],
      category: RewardCategory.values.firstWhere(
        (e) => e.name == data['category'],
      ),
      createdAt: DateTime.parse(data['createdAt']),
    );
  }

  WishlistItem copyWith({
    String? id,
    String? userId,
    String? title,
    RewardCategory? category,
    DateTime? createdAt,
  }) {
    return WishlistItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
```

### Services

#### WishlistService
Handles all wishlist operations:
- `addToWishlist(String userId, String title, RewardCategory category)` - Add item
- `removeFromWishlist(String itemId)` - Remove item
- `getUserWishlist(String userId, {int page = 0, RewardCategory? filter})` - Get paginated list
- `isInWishlist(String userId, String title, RewardCategory category)` - Check if item exists
- `getWishlistCount(String userId)` - Get total count for pagination

### UI Integration

#### Wishlist Icon Component
Reusable heart icon component:
- Shows filled/unfilled based on wishlist status
- Handles tap events for add/remove
- Minimal visual feedback
- Positioned naturally in reward displays

#### Wishlist Modal
Context-aware modal for viewing wishlist:
- Profile context: Shows user's own wishlist
- Bet creation context: Shows user's wishlist for selection
- Reward addition context: Shows user's wishlist for selection
- Filter by category
- Paginated display
- Remove functionality

### Database Collections

#### New Collection: wishlists
Stores all wishlist items with fields:
- `id` - Unique wishlist item ID
- `userId` - User who owns the wishlist
- `title` - Reward title
- `category` - Reward category
- `createdAt` - When item was added

### Error Handling

The wishlist system includes robust error handling:
- Network failures don't break bet creation
- Invalid operations throw appropriate `AppError` types
- Graceful degradation when wishlist service is unavailable
- Data consistency through atomic operations

### Future Enhancements

Potential future improvements:
- Private wishlists
- Wishlist sharing
- Wishlist templates
- Import/export functionality
- Wishlist analytics

## Karma Points System

BetPot includes a Karma Points system that rewards users for fulfilling rewards they added to other users' bets. This system encourages community engagement and accountability.

### Core Concept

1. **Earning Karma Points:**
   - Users earn 1 karma point (KP) for each reward they fulfill for another user
   - Karma points are only awarded when the rewarded user confirms they received the reward
   - Karma points are NOT awarded when the rewarder marks the reward as fulfilled
   - Karma points are only earned by users other than the bet participant (the rewarded user)
   - If a participant adds a reward to their own bet, they won't earn karma points
   - If a bet fails, no rewards need to be fulfilled, so no karma points are earned
   - Maximum karma points: 9999 per user
   - Minimum karma points: 0
   - If users were created before the karma system and karma value is null, null becomes 0
   - Karma points are not meant to decrease or be lost
   - No karma point expiration

2. **Reward Fulfillment Flow:**
   - When a bet is completed, all rewarders (users who added rewards) are notified
   - Rewarders must mark their rewards as "fulfilled" 
   - The rewarded user (bet participant) must confirm they received the reward
   - Only after confirmation does the rewarder earn 1 karma point
   - When a participant user completes a bet, they receive a notification for every reward in the pot asking to confirm receipt
   - Meanwhile, other users who added rewards to that pot receive 1 notification per reward they added asking them to fulfill the specific reward

3. **Key Rules:**
   - Users cannot earn karma from rewards they added to their own bets
   - If a bet fails, no rewards need to be fulfilled
   - If a rewarded user never confirms, the rewarder loses their chance to earn karma
   - Karma points are permanent and cumulative
   - It should not be possible to confirm the same reward multiple times
   - Users who added rewards to their own bets should not receive notifications about those in the first place

### Data Models

#### User Model Updates
The `User` model now includes:
```dart
/// Karma points earned from fulfilled rewards (default: 0, max: 9999)
/// If null (users created before karma system), treat as 0
final int karmaPoints;
```

#### RewardFulfillment Model
New model to track the fulfillment process:
```dart
class RewardFulfillment {
  final String id;
  final String betId;
  final String rewardId;
  final String rewarderId;      // User who added the reward
  final String rewardedId;      // User who should receive the reward
  final String rewardTitle;
  final FulfillmentStatus status;
  final DateTime createdAt;
  final DateTime? fulfilledAt;  // When rewarder marked as fulfilled
  final DateTime? confirmedAt;  // When rewarded confirmed receipt
  final DateTime? cancelledAt;  // When bet failed
}
```

#### FulfillmentStatus Enum
```dart
enum FulfillmentStatus {
  pending,    // Reward needs to be fulfilled by rewarder
  fulfilled,  // Reward has been marked as fulfilled by rewarder
  confirmed,  // Reward has been confirmed as received by rewarded
  cancelled,  // Reward fulfillment was cancelled (bet failed)
}
```

### Notification Types

The notification system includes new types for reward fulfillment:
```dart
enum NotificationType {
  checkInReminder,
  rewardAdded,        // Ephemeral notification
  rewardToFulfill,    // For rewarder to fulfill
  rewardFulfilled,    // For rewarded to confirm
  karmaEarned,        // Ephemeral notification for rewarded user
}
```

### Services

#### KarmaService
Handles all karma-related operations:
- `createRewardFulfillments(String betId)` - Called when bet is completed
- `markRewardAsFulfilled(String fulfillmentId, String rewarderId)` - Rewarder marks as done
- `confirmRewardReceived(String fulfillmentId, String rewardedId)` - Rewarded confirms receipt
- `cancelRewardFulfillments(String betId)` - Called when bet fails
- `getPendingFulfillments(String userId)` - Get rewards user needs to fulfill
- `getFulfillmentsToConfirm(String userId)` - Get rewards user needs to confirm

### Integration Points

#### Bet Lifecycle Service
The `BetLifecycleService` integrates with the karma system:
- When a bet is completed: Calls `KarmaService.createRewardFulfillments()`
- When a bet fails: Calls `KarmaService.cancelRewardFulfillments()`

#### User Repository
Updated to support karma points:
```dart
Future<User> updateUser(
  String userId, {
  required String? displayName,
  String? photoUrl,
  int? karmaPoints,  // New parameter
});
```

### UI Integration

#### Karma Display
Karma points are displayed:
- On user avatars (bottom-right corner) as a simple total
- Updates as soon as possible but optimized for data consumption
- Simple total display only, no history or transaction logs

#### Notification Integration
- Rewarders receive "Reward to Fulfill!" notifications
- Rewarded users receive "Reward Fulfilled!" notifications
- Both include action buttons for fulfillment/confirmation
- Rewarders are notified when the rewarded confirms their reward (which makes the rewarder earn karma)

### Database Collections

#### New Collection: reward_fulfillments
Stores all reward fulfillment records with fields:
- `id` - Unique fulfillment ID
- `betId` - Associated bet
- `rewardId` - Associated reward
- `rewarderId` - User who needs to fulfill
- `rewardedId` - User who needs to confirm
- `rewardTitle` - Title of the reward
- `status` - Current fulfillment status
- `createdAt` - When fulfillment was created
- `fulfilledAt` - When marked as fulfilled
- `confirmedAt` - When confirmed as received
- `cancelledAt` - When cancelled

### Error Handling

The karma system includes robust error handling:
- Network failures don't break bet completion
- Invalid operations throw appropriate `AppError` types
- Graceful degradation when karma service is unavailable
- Basic retry system for failed karma point updates
- Data consistency through atomic operations where possible

### Future Enhancements

Potential future improvements:
- Karma point history/transactions
- Karma-based user levels or badges
- Karma point spending system
- Community leaderboards
- Karma point expiration policies

---

# Debug Test Mode

BetPot includes a debug test mode that converts time windows from days to minutes for faster testing during development.

## Default Behavior

By default, debug test mode is **disabled**. When you run:
```bash
flutter run
```

The app will use normal time windows:
- Daily bets: 24-hour windows
- Weekly bets: 7-day windows

## Enabling Debug Test Mode

To enable debug test mode go like:

flutter run --dart-define=ENABLE_TEST_MODE=true
```

## Social Feed System

BetPot includes a robust, lightweight, and scalable social feed system that displays public bets in the explore screen. The feed system is designed for optimal performance and user experience.

### Core Concept

The social feed displays public bets from other users in a chronological, paginated format. Each bet is divided into 3 cards with a specific layout:

1. **Challenge Card (Column A)**: Takes the full height and displays the bet's challenge information
2. **Pot Card (Column B, Top)**: Shows the reward pot count and "View" button
3. **Initial Reward Card (Column B, Bottom)**: Shows the creator's initial reward with wishlist functionality

### Feed Algorithm

1. **Bet Selection**:
   - Only shows public, active bets
   - Excludes bets from the current user
   - Excludes failed/completed bets

2. **Ordering**:
   - Simple chronological ordering (newest first)
   - No complex randomization for v1.0
   - Efficient and predictable for users

3. **Infinite Scroll**:
   - Lightweight loading: 3 bets per batch initially
   - True infinite scroll: Automatically loads more bets when user scrolls near the bottom
   - True cursor-based pagination using DocumentSnapshot for efficiency
   - No visible pagination controls or page numbers
   - Seamless continuous scrolling experience

4. **Duplicate Prevention**:
   - Tracks loaded bet IDs in memory to prevent duplicates
   - Filters out duplicate bets at both repository and UI layers
   - Robust cursor-based pagination prevents data overlap
   - Debug logging for monitoring duplicate detection
   - Graceful handling of edge cases where duplicates might occur

### Data Models

#### FeedBetPreview Model
A lightweight model for feed display that contains only essential data:
```dart
class FeedBetPreview {
  final String id;
  final String challengeText;
  final BetCategory category;
  final BetFrequency frequency;
  final int durationInWeeks;
  final int rewardCount;
  final String creatorId;
  final DateTime createdAt;
  final double visibilityScore;
  final String location;
}
```

#### Bet Model Updates
The `Bet` model includes fields for the feed system:
```dart
/// Visibility score for feed algorithm (default: 1)
/// Higher scores increase probability of appearing in feeds
final double visibilityScore;

/// Location for feed filtering (default: "world")
/// Used for future location-based feed filtering
final String location;
```

#### User Model Updates
The `User` model includes location for future filtering:
```dart
/// User's location for feed filtering (default: "world")
/// Used for future location-based feed filtering
final String location;
```

### Feed Layout

#### Optimized Single Card Design
Each bet in the feed uses a modern, compact single card layout:

**Header Row:**
- Left: Category chip with compact styling
- Right: Reward count with gift icon (tappable to view rewards)

**Challenge Section:**
- Challenge text with improved line height (max 3 lines for better readability)
- Frequency and duration info with compact typography

**Bottom Row:**
- Left: Initial reward with star icon, title, category badge, and wishlist functionality
- Right: Compact "Try it" button for creating similar bet

#### Design Improvements
- **Reduced spacing**: 8px between cards, 12px internal padding (vs 16px previously)
- **Better text handling**: 3 lines max for challenge text with improved line height
- **Compact elements**: Smaller icons, reduced font sizes, tighter spacing
- **Improved visual hierarchy**: Clear information grouping and priority
- **Mobile optimization**: Responsive design that works well on all screen sizes

### User Interactions

#### "Try it" Button
- Prefills all challenge fields in create bet screen:
  - Challenge text
  - Category
  - Frequency
  - Duration
- Navigates to create bet screen with prefilled data
- Allows users to create similar challenges

#### "View" Button (Pot Card)
- Opens reward list modal
- Shows all rewards in the bet's pot
- Users can add rewards from this view
- Uses existing `RewardList` widget

#### Wishlist Icon (Initial Reward Card)
- Shows filled/unfilled based on wishlist status
- Taps add/remove the initial reward from user's wishlist
- Uses lightweight wishlist service integration
- Minimal visual feedback

### Technical Implementation

#### Repository Layer
```dart
/// Get social feed bets for infinite scroll
/// Returns lightweight FeedBetPreview objects for efficient data transfer
Future<Map<String, dynamic>> getSocialFeedInfinite({
  required String userId,
  int limit = 3,
  dynamic lastDocument, // DocumentSnapshot for true cursor-based pagination
  String userLocation = 'world',
});
```

#### True Cursor-Based Pagination
```dart
// Build query with proper Firestore cursor
Query query = _firestore
    .collection(_collection)
    .where('visibility', isEqualTo: BetVisibility.public.toString().split('.').last)
    .where('status', isEqualTo: BetStatus.active.toString().split('.').last)
    .where('creatorId', isNotEqualTo: userId)
    .orderBy('creatorId') // Required for isNotEqualTo
    .orderBy('createdAt', descending: true)
    .limit(limit);

// Add cursor for pagination
if (lastDocument != null) {
  query = query.startAfterDocument(lastDocument);
}

// Additional safeguard: ensure no duplicate bet IDs in the result
final uniqueBets = <FeedBetPreview>[];
final seenIds = <String>{};

for (final bet in bets) {
  if (!seenIds.contains(bet.id)) {
    uniqueBets.add(bet);
    seenIds.add(bet.id);
  }
}
```

#### UI Components
- `SocialFeedBetCard`: Optimized single card design with improved UX
- `ExploreScreen`: Updated to use true infinite scroll with DocumentSnapshot cursors
- True cursor-based loading with DocumentSnapshot tracking
- Loading states and error handling
- Seamless scroll experience
- Duplicate prevention with bet ID tracking in memory
- Debug logging for monitoring feed loading and duplicate detection
- **UX Optimizations**: Reduced spacing, better text handling, compact design

### Performance Optimizations

1. **Lightweight Data Transfer**:
   - Uses `FeedBetPreview` model with only essential fields
   - Reduces data transfer by ~70% compared to full Bet objects
   - 3 bets per batch for fast initial load
   - True cursor-based pagination with DocumentSnapshot

2. **Memory Management**:
   - Minimal data transfer with lightweight models
   - Efficient state management
   - Proper disposal of controllers
   - No memory explosion from loading all bets at once

3. **Network Efficiency**:
   - Single query for bet data with proper Firestore cursors
   - Lazy loading of rewards only when needed
   - Cached wishlist status
   - True infinite scroll without fake pagination

### Future Enhancements

1. **Location-Based Filtering**:
   - User location detection
   - Location-based bet filtering
   - Geographic feed personalization

2. **Advanced Visibility Scores**:
   - Dynamic visibility based on engagement
   - Creator reputation scoring
   - Content quality metrics

3. **Feed Personalization**:
   - User preference learning
   - Category-based filtering
   - Friend activity integration

### Integration Points

#### Create Bet Feature
- "Try it" button prefills create bet form
- Seamless navigation to bet creation
- Maintains user context

#### Wishlist System
- Direct integration with wishlist service
- Real-time wishlist status updates
- Efficient add/remove operations

#### Reward System
- Modal integration for reward viewing
- Add reward functionality from feed
- Consistent reward display

### Error Handling

1. **Network Failures**:
   - Graceful degradation
   - Retry mechanisms
   - User-friendly error messages

2. **Data Consistency**:
   - Fallback to default values
   - Null safety throughout
   - Robust error recovery

3. **User Experience**:
   - Loading indicators
   - Empty state handling
   - Smooth error recovery

This social feed system provides a lightweight, scalable foundation for bet discovery while maintaining excellent performance and user experience.