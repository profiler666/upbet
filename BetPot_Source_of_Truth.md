
# source of truth

## App Overview

**What it is:** BetPot is a social goal-setting app where users create symbolic challenges ("bets") for themselves or others. Each challenge includes a reward pot made of symbolic monetary and non-monetary contributions. Progress is tracked through a check-in system, and other users can boost motivation by contributing to the pot. If the challenge is completed successfully, the participant wins the entire pot.

**Why it exists:** To make habit-building and self-improvement fun, social, and motivating — with visible stakes and symbolic rewards fueling accountability. It combines social pressure with gamified structure and community encouragement.

**Target users:** Young adults and creatives who enjoy social accountability, goal tracking, and gamification. Key target segments include gamers, ADHD and neurodivergent individuals, and anyone motivated by visible progress and external support.

## Core Concepts & Language

- A **bet** is a goal-based challenge with a clear task, timeframe, and success criteria.
- A **pot** is a collection of symbolic rewards (monetary and non-monetary) tied to a bet.
- A **participant** is the person undertaking the bet.
- A **reward contribution** is an individual user’s symbolic reward added to the pot.
- A **piggy bank** icon represents the aggregated symbolic dollar value.
- A **gift box** icon represents the aggregated number of non-monetary rewards.
- A **check-in** is a confirmation that a daily or scheduled task was completed.

## Feature List (v1.0 Scope)

### 1. Placing a Bet

- Users go through a step-by-step creation flow with 3 main cards:
  - **Challenge**: Select a category (e.g., Wellness, Productivity), enter a description (e.g., "30 push-ups"), pick a frequency (e.g., daily), and choose a start and end date (default = today to +28 days).
  - **Reward Pot**: Seed the pot with at least one symbolic contribution (monetary or non-monetary). Monetary default: $1 USD. Non-monetary: select from preset list (from Firestore) or add custom.
  - **Participant**: Choose "Bet on myself" (default) or "Invite a friend" via shareable dynamic link.

### 2. Pot Contributions

- Anyone (including guests) can contribute to the pot during the active period (start to end date).
- Contributions are **additive-only**. No editing or removing once added.
- Symbolic monetary contributions: range from **$0.25 to $100 per user per bet**.
- Non-monetary rewards must have a quantity (e.g., 3 beers). Selected from Firestore (categorized) or typed manually.

### 3. Reward Display

- **Feed preview**: each card shows:
  - 🐷 Total symbolic dollar value (e.g., $47)
  - 🎁 Total gift count (e.g., 6 rewards)

- **Bet detail screen**:
  ```
  Alex: 🐷 $10, 🎁 1 donut, 2 plane tickets
  Sophia: 🎁 1 donut, 1 surprise gift
  Jordan: 🐷 $5
  ```

### 4. Pot Logic

- Pot is locked after the bet’s **end date**.
- If the participant **succeeds**, they receive the full symbolic pot.
- If the participant **fails**, the pot is **archived**. No rewards are claimed.

### 5. Check-In System

- Each bet requires periodic check-ins (based on frequency).
- Check-in card shows on Home screen if due.
- Successful streaks (e.g., 7 in a row) earn **jokers**.
- Jokers automatically prevent failure if the user misses a check-in deadline.
- Time logic: Check-ins are due by 23:59 local time with a 1-hour grace period.

### 6. Social Feed

- Public bets appear in the feed.
- Each card shows challenge name, category, 🐷 and 🎁 summary.
- Two CTA buttons:
  - **Copy Challenge** → pre-fills a new bet form with challenge data.
  - **Contribute** → opens modal to add a new reward to the pot.

### 7. Guests & Auth

- Guests can browse the feed and contribute to pots.
- Placing a bet, inviting others, and profile access require sign-in.
- Google Sign-In and Anonymous Firebase Auth supported.

### 8. Notifications

- v1.0 includes basic notifications for:
  - Pending invites
  - Bet acceptance (optional future)

## Data Models

### BetPot
```ts
BetPot {
  id: string
  creatorId: string
  participantId: string
  challengeText: string
  category: string
  frequency: string
  startDate: timestamp
  endDate: timestamp
  status: 'active' | 'completed' | 'failed'
  piggyBankTotal: number
  giftBoxCount: number
  rewardContributions: List<RewardContribution>
  streakCount: number
  jokerCount: number
}
```

### RewardContribution
```ts
RewardContribution {
  id: string
  betPotId: string
  userId: string
  type: 'monetary' | 'nonMonetary'
  value: number | string
  quantity: number
  timestamp: timestamp
}
```

## Navigation & Screens

- **Home**: Displays public bet cards with 🐷 & 🎁. Tapping opens detail view.
- **Place a Bet**: Multi-step flow for challenge creation.
- **Check-In**: Track and submit daily progress.
- **Friends**: View progress of invited participants.
- **Bet Detail**: Shows full reward list and progress.

## Tech Stack

- **Flutter** for cross-platform UI
- **Firebase**:
  - **Firestore**: Stores all app data (bets, users, check-ins, contributions)
  - **Auth**: Anonymous by default + Google sign in
  - **Dynamic Links**: Invite & share
  - **Remote Config**: Controls preset rewards list (fetched at runtime)

## Decisions & Constraints

- No real money handling in v1.0 — all rewards are symbolic.
- Pot is locked post deadline — no editing, refund, or delivery logic.
- Guests can contribute. No account needed to interact with others' pots.
- Remix feature is removed — feed encourages direct contribution or copy.
- Contributions are archived if the participant fails.
- UI logic must enforce contribution rules (e.g., limits, categories).

---

This document serves as a full design reference for developers working in Cursor, Flutter, or Firebase. Ready to implement.
