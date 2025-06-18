import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

admin.initializeApp();

const db = admin.firestore();

// Runs every minute to check for expired windows
export const checkExpiredWindows = functions.pubsub
  .schedule('every 1 minutes')
  .onRun(async (context) => {
    const now = admin.firestore.Timestamp.now();
    
    // Get all active bets with windows ending in the last minute
    const expiredBets = await db
      .collection('bets')
      .where('status', '==', 'active')
      .where('windowEnd', '<=', now)
      .get();

    const batch = db.batch();
    let hasUpdates = false;

    for (const betDoc of expiredBets.docs) {
      const bet = betDoc.data();
      
      // Skip if already checked in for this window
      if (bet.lastCheckIn && bet.lastCheckIn.toDate() >= bet.windowStart.toDate()) {
        continue;
      }

      // If no jokers left, mark as failed
      if (bet.jokerCount <= 0) {
        batch.update(betDoc.ref, {
          status: 'failed',
          failedAt: now,
          failureReason: 'missed_check_in'
        });
        hasUpdates = true;
        continue;
      }

      // Use a joker if available
      batch.update(betDoc.ref, {
        jokerCount: admin.firestore.FieldValue.increment(-1),
        streakCount: 0, // Reset streak when using joker
        lastJokerUsed: now,
        // Update window times for next check-in
        windowStart: bet.nextWindowStart,
        windowEnd: new Date(bet.nextWindowStart.toDate().getTime() + 24 * 60 * 60 * 1000),
        nextWindowStart: new Date(bet.nextWindowStart.toDate().getTime() + 24 * 60 * 60 * 1000)
      });
      hasUpdates = true;
    }

    if (hasUpdates) {
      await batch.commit();
    }

    return null;
  });

// Runs every hour to check for completed bets
export const checkCompletedBets = functions.pubsub
  .schedule('every 1 hours')
  .onRun(async (context) => {
    const now = admin.firestore.Timestamp.now();
    
    // Get all active bets
    const activeBets = await db
      .collection('bets')
      .where('status', '==', 'active')
      .get();

    const batch = db.batch();
    let hasUpdates = false;

    for (const betDoc of activeBets.docs) {
      const bet = betDoc.data();
      
      // First check for immediate completion based on check-ins
      if (bet.completionCount >= bet.totalWindows) {
        batch.update(betDoc.ref, {
          status: 'completed',
          completedAt: now
        });
        hasUpdates = true;
        continue; // Skip other checks for this bet
      }

      // Then check for duration-based completion/failure
      const activatedAt = bet.activatedAt.toDate();
      const durationInMs = bet.durationInWeeks * 7 * 24 * 60 * 60 * 1000; // Convert weeks to ms
      const hasReachedDuration = now.toDate().getTime() >= activatedAt.getTime() + durationInMs;

      if (hasReachedDuration) {
        // If duration reached but not enough check-ins, mark as failed
        if (bet.completionCount < bet.totalWindows) {
          batch.update(betDoc.ref, {
            status: 'failed',
            failedAt: now
          });
          hasUpdates = true;
        }
      }
    }

    if (hasUpdates) {
      await batch.commit();
    }

    return null;
  }); 