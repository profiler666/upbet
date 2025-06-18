import 'package:flutter/foundation.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/core/config/app_config.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


/// Manages bet window calculations and validation
/// This is a new service that will gradually take over window management
/// from BetLifecycleService to improve reliability and maintainability
class WindowManager {
  /// Add static fields for monitoring
  static final Map<String, DateTime> _lastCheckTimes = {};
  static final Map<String, int> _checkCounts = {};
  static DateTime? _lastGlobalCheck;
  static int _totalChecks = 0;
  static int _totalWindowExpirations = 0;
  static int _totalJokersUsed = 0;
  static int _totalBetsFailed = 0;

  /// Get monitoring statistics
  static Map<String, dynamic> getMonitoringStats() {
    return {
      'totalChecks': _totalChecks,
      'totalWindowExpirations': _totalWindowExpirations,
      'totalJokersUsed': _totalJokersUsed,
      'totalBetsFailed': _totalBetsFailed,
      'lastGlobalCheck': _lastGlobalCheck?.toIso8601String(),
      'activeBets': _lastCheckTimes.length,
      'averageChecksPerBet': _checkCounts.isEmpty ? 0 : 
          _checkCounts.values.reduce((a, b) => a + b) / _checkCounts.length,
    };
  }

  /// Log window check with detailed information
  static void _logWindowCheck(String betId, {
    required DateTime now,
    required DateTime windowStart,
    required DateTime windowEnd,
    required bool isExpired,
    required bool hadCheckIn,
    required int jokerCount,
    String? action,
  }) {
    debugPrint('''
📊 Window Check Log for Bet $betId:
  Time: ${now.toIso8601String()}
  Window: ${windowStart.toIso8601String()} to ${windowEnd.toIso8601String()}
  Is Expired: $isExpired
  Had Check-in: $hadCheckIn
  Jokers: $jokerCount
  Action: ${action ?? 'No action needed'}
  Time Since Last Check: ${_lastCheckTimes[betId] != null ? 
      now.difference(_lastCheckTimes[betId]!).inMinutes : 'N/A'} minutes
  Total Checks for Bet: ${_checkCounts[betId] ?? 0}
''');
    
    // Update monitoring stats
    _lastCheckTimes[betId] = now;
    _checkCounts[betId] = (_checkCounts[betId] ?? 0) + 1;
    _totalChecks++;
    
    if (isExpired) _totalWindowExpirations++;
    if (action == 'Used joker') _totalJokersUsed++;
    if (action == 'Marked as failed') _totalBetsFailed++;
  }

  /// Get start of current time window with improved timezone handling
  static DateTime getWindowStart(DateTime now, BetFrequency frequency) {
    // Always work in UTC for consistency
    final utcNow = now.toUtc();
    
    // In test mode, window starts at the current minute
    if (AppConfig.debug.useTestMode) {
      return DateTime.utc(utcNow.year, utcNow.month, utcNow.day, utcNow.hour, utcNow.minute);
    }

    // For both daily and weekly bets, window starts at the provided time
    // This ensures windows start when bets are created or joined
    return utcNow;
  }

  /// Get end of current time window with strict boundaries
  static DateTime getWindowEnd(DateTime windowStart, BetFrequency frequency) {
    // Always work in UTC for consistency
    final utcStart = windowStart.toUtc();
    
    if (AppConfig.debug.useTestMode) {
      // In test mode, window ends exactly 1 minute after start
      return utcStart.add(const Duration(minutes: 1));
    }

    // Calculate window end without overlap
    switch (frequency) {
      case BetFrequency.daily:
        // For daily bets, window ends exactly at midnight UTC of the next day
        return DateTime.utc(utcStart.year, utcStart.month, utcStart.day + 1);
      case BetFrequency.weekly:
        // For weekly bets, window ends exactly 7 days after start
        // This maintains the same day of week as the creation day
        return DateTime.utc(utcStart.year, utcStart.month, utcStart.day + 7);
    }
  }

  /// Get start of next time window
  /// This matches the current behavior in BetLifecycleService
  static DateTime getNextWindowStart(DateTime windowStart, BetFrequency frequency) {
    if (AppConfig.debug.useTestMode) {
      // In test mode, next window starts 1 minute after current window
      return windowStart.add(const Duration(minutes: 1));
    }

    // Always work in UTC for consistency
    final utcStart = windowStart.toUtc();

    switch (frequency) {
      case BetFrequency.daily:
        // For daily bets, next window starts exactly 24 hours after current window
        return utcStart.add(const Duration(days: 1));
      case BetFrequency.weekly:
        // For weekly bets, next window starts exactly 7 days after current window
        return utcStart.add(const Duration(days: 7));
    }
  }

  /// Check if a given time is within a window with strict boundaries
  static bool isWithinWindow(DateTime time, DateTime windowStart, DateTime windowEnd) {
    final utcTime = time.toUtc();
    final utcStart = windowStart.toUtc();
    final utcEnd = windowEnd.toUtc();

    // Strict boundary check: time must be >= start and < end
    // This means a check-in at exactly window end time counts for the next window
    return (utcTime.isAfter(utcStart) || utcTime.isAtSameMomentAs(utcStart)) && 
           utcTime.isBefore(utcEnd);
  }

  /// Check if a window has expired
  /// This is a new helper method that will be used by the UI
  static bool isWindowExpired(DateTime windowEnd) {
    return DateTime.now().toUtc().isAfter(windowEnd);
  }

  /// Check if a window has started
  /// This is a new helper method that will be used by the UI
  static bool isWindowStarted(DateTime windowStart) {
    return DateTime.now().toUtc().isAfter(windowStart);
  }

  /// Check if a window has started but not expired
  /// This is a new helper method that will be used by the UI
  static bool isWindowActive(DateTime windowStart, DateTime windowEnd) {
    final now = DateTime.now().toUtc();
    return now.isAfter(windowStart) && now.isBefore(windowEnd);
  }

  /// Check if a window overlaps with another window
  /// This is a new helper method that will be used by the UI
  static bool hasWindowOverlap(DateTime window1Start, DateTime window1End, 
                             DateTime window2Start, DateTime window2End) {
    return window1Start.isBefore(window2End) && window2Start.isBefore(window1End);
  }

  /// Check if a time is during a daylight savings transition
  /// This is a new helper method that will be used by the UI
  static bool isDaylightSavingsTransition(DateTime time) {
    final utc = time.toUtc();
    final local = time.toLocal();
    return utc.hour != local.hour;
  }

  /// Get the current window state with improved validation
  static WindowState getCurrentWindowStateWithValidation(Bet bet) {
    final now = DateTime.now().toUtc();
    final windowStart = bet.windowStart.toUtc();
    final windowEnd = bet.windowEnd.toUtc();
    
    debugPrint('Window State Debug for Bet ${bet.id}:');
    debugPrint('  Current UTC: $now');
    debugPrint('  Window Start (UTC): $windowStart');
    debugPrint('  Window End (UTC): $windowEnd');
    debugPrint('  Local Time: ${now.toLocal()}');
    debugPrint('  Local Window Start: ${windowStart.toLocal()}');
    debugPrint('  Local Window End: ${windowEnd.toLocal()}');
    
    // Check for daylight savings transition
    final isDaylightSavingsTransition = _isDaylightSavingsTransition(now);
    if (isDaylightSavingsTransition) {
      debugPrint('  ⚠️ DST Transition Detected!');
      debugPrint('    UTC Hour: ${now.hour}');
      debugPrint('    Local Hour: ${now.toLocal().hour}');
    }
    
    // Calculate time differences with improved edge case handling
    final timeUntilStart = windowStart.difference(now);
    final timeUntilEnd = windowEnd.difference(now);
    
    debugPrint('  Time Until Start: ${timeUntilStart.inMinutes}m ${timeUntilStart.inSeconds % 60}s');
    debugPrint('  Time Until End: ${timeUntilEnd.inMinutes}m ${timeUntilEnd.inSeconds % 60}s');
    
    // Ensure timeRemaining is never negative
    final timeRemaining = timeUntilEnd.isNegative ? Duration.zero : timeUntilEnd;
    
    // Determine window state with improved boundary handling
    final isStarted = now.isAfter(windowStart) || now.isAtSameMomentAs(windowStart);
    final isExpired = now.isAfter(windowEnd);
    final isActive = isStarted && !isExpired;

    // Add validation for window consistency
    if (windowEnd.isBefore(windowStart)) {
      throw AppError.state('Invalid window: end time is before start time');
    }

    // Add validation for window duration
    final windowDuration = windowEnd.difference(windowStart);
    final minDuration = AppConfig.debug.useTestMode
        ? const Duration(minutes: 1)
        : const Duration(hours: 23); // Allow for DST transitions
    if (windowDuration < minDuration) {
      throw AppError.state('Invalid window: duration is too short');
    }

    return WindowState(
      isActive: isActive,
      isExpired: isExpired,
      isStarted: isStarted,
      isDaylightSavingsTransition: isDaylightSavingsTransition,
      windowStart: windowStart,
      windowEnd: windowEnd,
      timeUntilStart: timeUntilStart,
      timeUntilEnd: timeUntilEnd,
      timeRemaining: timeRemaining,
    );
  }

  static bool _isDaylightSavingsTransition(DateTime time) {
    // Check if the time is within 3 hours of a DST transition
    // This is a more conservative check to handle edge cases
    final hour = time.hour;
    return hour >= 0 && hour <= 3 || hour >= 21 && hour <= 23;
  }

  /// Handle window expiration and bet status updates
  /// This is the core method for managing window transitions
  /// Returns true if the bet was updated, false otherwise
  /// 
  /// ⚠️ CRITICAL: lastCheckIn Behavior ⚠️
  /// The lastCheckIn field represents the last successful check-in timestamp
  /// and does NOT change when windows transition. It only changes when a user
  /// actually performs a check-in. To determine if there's a check-in in the
  /// current window, compare lastCheckIn with current window boundaries.
  static Future<bool> handleWindowExpiration(
    Bet bet,
    BetRepository repository, {
    DateTime? currentTime,
  }) async {
    debugPrint('''
🔄 Handling window expiration for bet ${bet.id}:
  Current time: ${currentTime?.toIso8601String() ?? DateTime.now().toUtc().toIso8601String()}
  Window: ${bet.windowStart.toIso8601String()} to ${bet.windowEnd.toIso8601String()}
  Last check-in: ${bet.lastCheckIn?.toIso8601String() ?? 'None'}
  Jokers: ${bet.jokerCount}
  Status: ${bet.status}
  Streak: ${bet.streakCount}
  Completion: ${bet.completionCount}
''');
    
    // Use provided time or current UTC time
    final now = currentTime?.toUtc() ?? DateTime.now().toUtc();
    
    // Get window state with validation
    final windowState = getCurrentWindowStateWithValidation(bet);
    debugPrint(windowState.debugMessage);
    
    // Only process if window has expired
    if (!windowState.isExpired) {
      debugPrint('✅ Window is still active, no action needed');
      return false;
    }
    
    debugPrint('⚠️ Window has expired, checking bet state');
    
    // Check if there was a check-in in this window
    final hadCheckIn = bet.lastCheckIn != null && 
                      bet.lastCheckIn!.isAfter(bet.windowStart) && 
                      bet.lastCheckIn!.isBefore(bet.windowEnd);
    
    debugPrint('''
📊 Bet state check:
  Last check-in: ${bet.lastCheckIn?.toIso8601String() ?? 'None'}
  Had check-in in window: $hadCheckIn
  Jokers remaining: ${bet.jokerCount}
  Window start: ${bet.windowStart.toIso8601String()}
  Window end: ${bet.windowEnd.toIso8601String()}
''');
    
    if (!hadCheckIn) {
      if (bet.jokerCount > 0) {
        debugPrint('''
🃏 Using joker for bet ${bet.id}:
  Current jokers: ${bet.jokerCount}
  Current streak: ${bet.streakCount}
  Current completion: ${bet.completionCount}
''');
        
        // Calculate next window
        final nextWindowStart = getNextWindowStart(bet.windowStart, bet.frequency);
        final nextWindowEnd = getWindowEnd(nextWindowStart, bet.frequency);
        
        // Use joker and move to next window
        final updatedBet = bet.copyWith(
          jokerCount: bet.jokerCount - 1,
          streakCount: 0,  // Reset streak when using joker
          lastCheckIn: now,  // Record joker usage
          windowStart: nextWindowStart,
          windowEnd: nextWindowEnd,
        );
        
        debugPrint('''
📝 Updating bet with joker usage:
  New window: ${nextWindowStart.toIso8601String()} to ${nextWindowEnd.toIso8601String()}
  New joker count: ${updatedBet.jokerCount}
  New streak: ${updatedBet.streakCount}
  New completion: ${updatedBet.completionCount}
''');
        
        await repository.updateBet(updatedBet);
        _totalJokersUsed++;
        return true;
      } else {
        debugPrint('''
💥 No jokers left - marking bet ${bet.id} as failed:
  Current status: ${bet.status}
  Current streak: ${bet.streakCount}
  Current completion: ${bet.completionCount}
''');
        
        // Mark bet as failed
        final failedBet = bet.copyWith(
          status: BetStatus.failed,
          failedAt: now,
        );
        
        debugPrint('📝 Updating bet status to failed');
        await repository.updateBet(failedBet);
        _totalBetsFailed++;
        return true;
      }
    } else {
      debugPrint('''
✅ Check-in exists for this window:
  Check-in time: ${bet.lastCheckIn?.toIso8601String()}
  Window: ${bet.windowStart.toIso8601String()} to ${bet.windowEnd.toIso8601String()}
  Moving to next window...
''');
      
      // Calculate next window
      final nextWindowStart = getNextWindowStart(bet.windowStart, bet.frequency);
      final nextWindowEnd = getWindowEnd(nextWindowStart, bet.frequency);
      
      // Move to next window - DO NOT update lastCheckIn
      final updatedBet = bet.copyWith(
        windowStart: nextWindowStart,
        windowEnd: nextWindowEnd,
        nextWindowStart: getNextWindowStart(nextWindowStart, bet.frequency),
        // lastCheckIn remains unchanged - it represents the last successful check-in
      );
      
      debugPrint('''
📝 Moving bet to next window:
  New window: ${nextWindowStart.toIso8601String()} to ${nextWindowEnd.toIso8601String()}
  lastCheckIn remains: ${bet.lastCheckIn?.toIso8601String()}
  Current streak: ${bet.streakCount}
  Current completion: ${bet.completionCount}
''');
      
      await repository.updateBet(updatedBet);
      return true;
    }
  }

  /// Check all active bets for window expiration
  /// This is used by the lifecycle service for periodic checks
  static Future<void> checkAllActiveBets(
    BetRepository repository,
    String userId, {
    DateTime? currentTime,
  }) async {
    final now = currentTime?.toUtc() ?? DateTime.now().toUtc();
    _lastGlobalCheck = now;
    
    debugPrint('''
🔍 Starting global window check:
  Time: ${now.toIso8601String()}
  User: $userId
  Last Check: ${_lastGlobalCheck?.toIso8601String()}
  Total Checks: $_totalChecks
  Active Bets: ${_lastCheckTimes.length}
''');
    
    try {
      final activeBets = await repository.getActiveBetsStream(userId).first;
      debugPrint('📊 Found ${activeBets.length} active bets');
      
      for (final bet in activeBets) {
        final windowState = getCurrentWindowStateWithValidation(bet);
        final hadCheckIn = bet.lastCheckIn != null && 
            WindowManager.isWithinWindow(bet.lastCheckIn!, bet.windowStart, bet.windowEnd);
        
        String? action;
        if (windowState.isExpired && !hadCheckIn) {
          action = bet.jokerCount > 0 ? 'Used joker' : 'Marked as failed';
        }
        
        _logWindowCheck(
          bet.id,
          now: now,
          windowStart: bet.windowStart,
          windowEnd: bet.windowEnd,
          isExpired: windowState.isExpired,
          hadCheckIn: hadCheckIn,
          jokerCount: bet.jokerCount,
          action: action,
        );
        
        await handleWindowExpiration(bet, repository, currentTime: currentTime);
      }
      
      debugPrint('''
✅ Global window check completed:
  Time: ${DateTime.now().toUtc().toIso8601String()}
  Bets Checked: ${activeBets.length}
  Stats: ${getMonitoringStats()}
''');
    } catch (e) {
      debugPrint('❌ Error in global window check: $e');
      rethrow;
    }
  }

  /// Schedule an exact expiration timer for a window
  /// Returns a Timer that will trigger exactly when the window expires
  static Timer scheduleWindowExpiration(
    Bet bet,
    BetRepository repository,
    void Function() onExpired,
  ) {
    final now = DateTime.now().toUtc();
    final timeUntilExpiration = bet.windowEnd.difference(now);
    
    debugPrint('''
⏰ Scheduling exact expiration timer for bet ${bet.id}:
  Window End: ${bet.windowEnd.toIso8601String()}
  Time Until Expiration: ${timeUntilExpiration.inMinutes}m ${timeUntilExpiration.inSeconds % 60}s
''');
    
    // If window already expired, handle immediately
    if (timeUntilExpiration.isNegative) {
      debugPrint('⚠️ Window already expired for bet ${bet.id}, handling now');
      handleWindowExpiration(bet, repository).then((_) => onExpired())
          .catchError((error) {
        debugPrint('❌ Error handling expired window: $error');
        onExpired(); // Still notify UI even if handling failed
      });
      return Timer(Duration.zero, () {}); // Return a dummy timer
    }
    
    // Schedule timer to trigger exactly at window end
    return Timer(timeUntilExpiration, () async {
      debugPrint('🔔 Window expired for bet ${bet.id}, checking status');
      try {
        await handleWindowExpiration(bet, repository);
        onExpired();
      } catch (error) {
        debugPrint('❌ Error in window expiration timer: $error');
        onExpired(); // Still notify UI even if handling failed
      }
    });
  }

  static final Map<String, StreamController<WindowState>> _windowStateControllers = {};
  static final Map<String, Timer> _windowTimers = {};
  static final Map<String, WindowState> _windowStates = {};

  /// Get a stream of window state updates for a bet
  static Stream<WindowState> getWindowStateStream(Bet bet) {
    final controller = _windowStateControllers.putIfAbsent(bet.id, () {
      debugPrint('🎯 [WindowManager] Creating window state stream for bet ${bet.id}');
      final c = StreamController<WindowState>.broadcast();
      
      // Initial state
      final initialState = getCurrentWindowStateWithValidation(bet);
      _windowStates[bet.id] = initialState;
      c.add(initialState);
      
      // Schedule updates
      _scheduleWindowUpdates(bet, c);
      
      return c;
    });
    
    return controller.stream;
  }

  /// Schedule window updates for a bet
  static void _scheduleWindowUpdates(Bet bet, StreamController<WindowState> controller) {
    debugPrint('⏰ [WindowManager] Scheduling window updates for bet ${bet.id}');
    
    // Cancel any existing timer
    _windowTimers[bet.id]?.cancel();
    
    final windowState = getCurrentWindowStateWithValidation(bet);
    final now = DateTime.now();
    
    // Schedule updates for important window events
    if (!windowState.isExpired) {
      // If window hasn't started, schedule start
      if (!windowState.isStarted) {
        final timeUntilStart = windowState.windowStart.difference(now);
        if (timeUntilStart.isNegative) {
          // Window should have started, update immediately
          _updateWindowState(bet, controller);
        } else {
          // Schedule window start
          debugPrint('⏰ [WindowManager] Scheduling window start for bet ${bet.id} in ${timeUntilStart.inSeconds}s');
          _windowTimers[bet.id] = Timer(timeUntilStart, () {
            _updateWindowState(bet, controller);
            // After start, schedule end
            _scheduleWindowEnd(bet, controller);
          });
        }
      } else {
        // Window has started, schedule end
        _scheduleWindowEnd(bet, controller);
      }
    }
  }

  /// Schedule window end update
  static void _scheduleWindowEnd(Bet bet, StreamController<WindowState> controller) {
    final windowState = getCurrentWindowStateWithValidation(bet);
    final now = DateTime.now();
    final timeUntilEnd = windowState.windowEnd.difference(now);
    
    debugPrint('''
⏰ [WindowManager] Scheduling window end for bet ${bet.id}:
  Current Time: ${now.toIso8601String()}
  Window End: ${windowState.windowEnd.toIso8601String()}
  Time Until End: ${timeUntilEnd.inMinutes}m ${timeUntilEnd.inSeconds % 60}s
  Is Active: ${windowState.isActive}
  Is Expired: ${windowState.isExpired}
''');
    
    if (timeUntilEnd.isNegative) {
      debugPrint('''
⚠️ [WindowManager] Window should have ended for bet ${bet.id}:
  Current Time: ${now.toIso8601String()}
  Window End: ${windowState.windowEnd.toIso8601String()}
  Updating state immediately...
''');
      _updateWindowState(bet, controller);
    } else {
      debugPrint('''
⏰ [WindowManager] Scheduling timer for bet ${bet.id}:
  Will trigger at: ${windowState.windowEnd.toIso8601String()}
  Time until trigger: ${timeUntilEnd.inMinutes}m ${timeUntilEnd.inSeconds % 60}s
''');
      _windowTimers[bet.id] = Timer(timeUntilEnd, () {
        debugPrint('''
🔔 [WindowManager] Window end timer triggered for bet ${bet.id}:
  Current Time: ${DateTime.now().toIso8601String()}
  Window End: ${windowState.windowEnd.toIso8601String()}
  Updating state...
''');
        _updateWindowState(bet, controller);
      });
    }
  }

  /// Update window state and notify listeners
  static void _updateWindowState(Bet bet, StreamController<WindowState> controller) {
    final newState = getCurrentWindowStateWithValidation(bet);
    final oldState = _windowStates[bet.id];
    
    debugPrint('''
🔄 [WindowManager] Checking window state update for bet ${bet.id}:
  Old State:
    Is Active: ${oldState?.isActive}
    Is Expired: ${oldState?.isExpired}
    Window End: ${oldState?.windowEnd.toIso8601String()}
  New State:
    Is Active: ${newState.isActive}
    Is Expired: ${newState.isExpired}
    Window End: ${newState.windowEnd.toIso8601String()}
  Current Time: ${DateTime.now().toIso8601String()}
''');
    
    if (oldState?.windowEnd != newState.windowEnd || 
        oldState?.isActive != newState.isActive ||
        oldState?.isExpired != newState.isExpired) {
      debugPrint('''
🔄 [WindowManager] Window state changed for bet ${bet.id}:
  Is Active: ${oldState?.isActive} -> ${newState.isActive}
  Is Expired: ${oldState?.isExpired} -> ${newState.isExpired}
  Window End: ${oldState?.windowEnd.toIso8601String()} -> ${newState.windowEnd.toIso8601String()}
  Current Time: ${DateTime.now().toIso8601String()}
  Notifying listeners...
''');
      
      _windowStates[bet.id] = newState;
      controller.add(newState);
      
      // Schedule next update if needed
      if (!newState.isExpired) {
        _scheduleWindowUpdates(bet, controller);
      }
    } else {
      debugPrint('''
ℹ️ [WindowManager] No window state change for bet ${bet.id}:
  Is Active: ${newState.isActive}
  Is Expired: ${newState.isExpired}
  Window End: ${newState.windowEnd.toIso8601String()}
  Current Time: ${DateTime.now().toIso8601String()}
''');
    }
  }

  /// Clean up window monitoring for a bet
  static void stopWindowMonitoring(String betId) {
    debugPrint('🛑 [WindowManager] Stopping window monitoring for bet $betId');
    _windowTimers[betId]?.cancel();
    _windowTimers.remove(betId);
    _windowStateControllers[betId]?.close();
    _windowStateControllers.remove(betId);
    _windowStates.remove(betId);
  }

  /// Update bet and notify window state listeners
  static void updateBet(Bet bet) {
    final controller = _windowStateControllers[bet.id];
    if (controller != null) {
      debugPrint('🔄 [WindowManager] Updating window state for bet ${bet.id}');
      _updateWindowState(bet, controller);
    }
  }
}

/// Represents the current state of a bet's window
/// This is an improved version of WindowState
class WindowState {
  final bool isActive;
  final bool isExpired;
  final bool isStarted;
  final bool isDaylightSavingsTransition;
  final DateTime windowStart;
  final DateTime windowEnd;
  final Duration timeUntilStart;
  final Duration timeUntilEnd;
  final Duration timeRemaining;

  const WindowState({
    required this.isActive,
    required this.isExpired,
    required this.isStarted,
    required this.isDaylightSavingsTransition,
    required this.windowStart,
    required this.windowEnd,
    required this.timeUntilStart,
    required this.timeUntilEnd,
    required this.timeRemaining,
  });

  String get userFriendlyMessage {
    if (isDaylightSavingsTransition) {
      return 'Time zone change detected. Please try again in a few minutes.';
    }
    if (isActive) {
      final localEnd = windowEnd.toLocal();
      return 'Check-in window is open until ${DateFormat('EEEE').format(localEnd)} at 23:59';
    }
    if (isExpired) {
      return 'This check-in window has ended';
    }
    return 'Unable to determine window status';
  }

  String get debugMessage {
    return '''
Window State Debug:
  Window Start: $windowStart (UTC)
  Window End: $windowEnd (UTC)
  Is Active: $isActive
  Is Expired: $isExpired
  Is Started: $isStarted
  Is DST Transition: $isDaylightSavingsTransition
  Time Until Start: ${timeUntilStart.inMinutes} minutes
  Time Until End: ${timeUntilEnd.inMinutes} minutes
  Time Remaining: ${timeRemaining.inMinutes} minutes
''';
  }
}

/// A Provider that manages window state for all active bets
class WindowStateNotifier extends ChangeNotifier {
  final BetRepository _repository;
  final Map<String, StreamSubscription> _windowSubscriptions = {};
  final Map<String, WindowState> _windowStates = {};
  final Map<String, Timer> _expirationTimers = {};

  WindowStateNotifier(this._repository) {
    debugPrint('🔄 WindowStateNotifier initialized');
  }

  /// Get the current window state for a bet
  WindowState? getWindowState(String betId) {
    final state = _windowStates[betId];
    debugPrint('📊 Getting window state for bet $betId: ${state?.debugMessage ?? 'No state'}');
    return state;
  }

  /// Start monitoring a bet's window state
  void monitorBet(String betId) {
    debugPrint('''
🔄 Starting window monitoring for bet $betId:
  Current subscriptions: ${_windowSubscriptions.length}
  Current states: ${_windowStates.length}
  Current timers: ${_expirationTimers.length}
''');

    if (_windowSubscriptions.containsKey(betId)) {
      debugPrint('⚠️ Already monitoring bet $betId, skipping');
      return;
    }

    // Subscribe to bet updates with error handling
    _windowSubscriptions[betId] = _repository.getBetStream(betId).listen(
      (bet) async {
        debugPrint('''
📥 Received bet update for $betId:
  Bet exists: ${bet != null}
  Status: ${bet?.status}
  Window: ${bet?.windowStart} to ${bet?.windowEnd}
  Last check-in: ${bet?.lastCheckIn}
''');

        if (bet == null) {
          debugPrint('❌ Bet $betId no longer exists, cleaning up');
          _cleanupBet(betId);
          return;
        }

        // Continue monitoring for active and failed bets
        if (bet.status != BetStatus.active && bet.status != BetStatus.failed) {
          debugPrint('⚠️ Bet $betId is not active or failed (status: ${bet.status}), stopping monitoring');
          _cleanupBet(betId);
          return;
        }

        try {
          // Get current window state
          final windowState = WindowManager.getCurrentWindowStateWithValidation(bet);
          debugPrint('''
📊 Window state for bet $betId:
${windowState.debugMessage}
''');

          _windowStates[betId] = windowState;

          // Cancel existing timer if any
          _expirationTimers[betId]?.cancel();
          debugPrint('⏰ Cancelled existing timer for bet $betId');

          // Only handle window expiration for active bets
          if (bet.status == BetStatus.active) {
            // If window just expired, handle it immediately
            if (windowState.isExpired) {
              debugPrint('⚠️ Window expired for bet $betId, handling now');
              await WindowManager.handleWindowExpiration(bet, _repository);
            } else {
              // Schedule new expiration timer
              debugPrint('⏰ Scheduling expiration timer for bet $betId');
              _expirationTimers[betId] = WindowManager.scheduleWindowExpiration(
                bet,
                _repository,
                () {
                  debugPrint('🔔 Expiration timer triggered for bet $betId');
                  notifyListeners();
                },
              );
              
              // Also schedule a timer for when the window starts (if it hasn't started yet)
              if (!windowState.isStarted) {
                final timeUntilStart = windowState.timeUntilStart;
                if (timeUntilStart.isNegative == false && timeUntilStart.inMilliseconds > 0) {
                  debugPrint('⏰ Scheduling window start timer for bet $betId in ${timeUntilStart.inSeconds}s');
                  Timer(timeUntilStart, () {
                    debugPrint('🔔 Window start timer triggered for bet $betId');
                    
                    // Add 1-second delay to ensure window state calculation is correct
                    Timer(const Duration(seconds: 1), () {
                      debugPrint('🔄 Delayed window start update for bet $betId (1s after window start)');
                      
                      // Recalculate window state when the window starts
                      // This ensures the UI shows the correct state
                      final currentBet = _repository.getBetStream(betId).first;
                      currentBet.then((bet) {
                        if (bet != null) {
                          final newWindowState = WindowManager.getCurrentWindowStateWithValidation(bet);
                          _windowStates[betId] = newWindowState;
                          debugPrint('🔄 Updated window state for bet $betId when window started: ${newWindowState.isActive ? 'ACTIVE' : 'INACTIVE'}');
                          notifyListeners(); // Trigger UI update when window starts
                        }
                      }).catchError((error) {
                        debugPrint('❌ Error updating window state when window started: $error');
                        notifyListeners(); // Still notify UI even if update failed
                      });
                    });
                  });
                }
              }
            }
          }

          // Notify listeners that window state has changed
          notifyListeners();
          
          // Also notify WindowManager to update its internal state
          WindowManager.updateBet(bet);
        } catch (error) {
          debugPrint('❌ Error monitoring bet $betId: $error');
          _cleanupBet(betId);
        }
      },
      onError: (error) {
        debugPrint('❌ Stream error for bet $betId: $error');
        _cleanupBet(betId);
      },
    );
  }

  /// Clean up resources for a bet
  void _cleanupBet(String betId) {
    debugPrint('''
🧹 Cleaning up bet $betId:
  Has subscription: ${_windowSubscriptions.containsKey(betId)}
  Has state: ${_windowStates.containsKey(betId)}
  Has timer: ${_expirationTimers.containsKey(betId)}
''');

    _windowSubscriptions[betId]?.cancel();
    _windowSubscriptions.remove(betId);
    _windowStates.remove(betId);
    _expirationTimers[betId]?.cancel();
    _expirationTimers.remove(betId);
    notifyListeners();
  }

  /// Stop monitoring a bet's window state
  void stopMonitoring(String betId) {
    debugPrint('🛑 Stopping window monitoring for bet $betId');
    _cleanupBet(betId);
  }

  /// Force refresh the window state for a specific bet
  /// This triggers an immediate UI update
  void forceRefreshBet(String betId) {
    debugPrint('🔄 Force refreshing bet $betId in WindowStateNotifier');
    
    // Force a UI update by notifying listeners
    notifyListeners();
  }

  /// Stop monitoring all bets
  @override
  void dispose() {
    debugPrint('''
🧹 Disposing WindowStateNotifier:
  Active subscriptions: ${_windowSubscriptions.length}
  Active states: ${_windowStates.length}
  Active timers: ${_expirationTimers.length}
''');

    for (final betId in _windowSubscriptions.keys.toList()) {
      _cleanupBet(betId);
    }
    super.dispose();
  }
}

// Remove Riverpod provider and add singleton manager
class WindowStateManager {
  static WindowStateNotifier? _instance;
  static BetRepository? _repository;

  static void initialize(BetRepository repository) {
    _repository = repository;
    _instance = WindowStateNotifier(repository);
  }

  static WindowStateNotifier get instance {
    if (_instance == null) {
      throw StateError('WindowStateManager not initialized. Call initialize() first.');
    }
    return _instance!;
  }

  static void dispose() {
    _instance?.dispose();
    _instance = null;
    _repository = null;
  }
} 