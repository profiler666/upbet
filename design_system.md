# BetPot Design System (Pokémon GO-inspired)

## Purpose
This document defines the visual and interaction language for BetPot. It ensures every screen and component is playful, harmonious, and consistent—making the app feel as delightful and game-like as Pokémon GO.

---

## 1. Color Palette

| Name         | Hex      | Usage                                 |
|--------------|----------|---------------------------------------|
| Primary      | #4FC3F7  | Main actions, highlights (Sky Blue)   |
| Secondary    | #FFD600  | Rewards, badges, streaks (Gold)       |
| Success      | #43A047  | Success, check-ins, progress (Green)  |
| Danger       | #E53935  | Errors, failures (Red)                |
| Joker        | #8E24AA  | Joker features (Purple)               |
| Background   | #F5F5F5  | App background (Light Gray)           |
| Card         | #FFFFFF  | Card backgrounds (White)              |
| Accent       | #FF7043  | Special actions, CTAs (Orange)        |
| Divider      | #E0E0E0  | Card and section dividers             |

- **Gradients**: Use subtle blue or purple gradients for hero sections.
- **Shadows**: Soft drop shadows for cards and buttons.

---

## 2. Typography

- **Font Family**: Use a rounded, friendly sans-serif (e.g., Google Fonts: "Nunito", "Quicksand", or "Montserrat").
- **Headlines**: Bold, 24-32pt, primary color.
- **Subtitles**: Medium, 18-20pt, secondary color.
- **Body**: Regular, 16pt, dark gray (#333333).
- **Labels/Buttons**: Uppercase, medium, 14-16pt.

---

## 3. Iconography

- **Style**: Rounded, playful, outlined or filled. Avoid sharp or thin icons.
- **Source**: Use custom SVGs or a consistent icon set (e.g., Material Icons Rounded, or custom).
- **Usage**:
  - Piggy bank 🐷 for monetary rewards
  - Gift box 🎁 for non-monetary rewards
  - Flame 🔥 for streaks
  - Joker 🃏 for jokers
  - Star ⭐ for milestones
  - Use icons for all actions and stats

---

## 4. Components

### **Cards**
- Rounded corners (16-24px radius)
- Drop shadow (subtle, 2-4px blur)
- Padding: 16-24px
- Sectioned with dividers or colored backgrounds

### **Buttons**
- Large, pill-shaped, with icon and label
- Primary: Sky blue background, white text
- Secondary: White background, colored border
- Disabled: Gray background

### **Progress Bars**
- Rounded ends, thick (8-12px)
- Use for streaks, joker progress, etc.

### **Badges**
- Circular or pill-shaped, gold or accent color
- For achievements, milestones, or statuses

### **Avatars/Images**
- Large, centered, with drop shadow
- Use playful illustrations for bets/challenges

---

## 5. Layout & Spacing

- **Grid**: 8px base grid (all spacing/padding in multiples of 8)
- **Cards**: 16-24px margin between cards
- **Sections**: Use colored backgrounds or dividers to separate
- **Hierarchy**: Main info (challenge, progress) is largest and most central

---

## 6. Animations & Micro-interactions

- **Check-in**: Confetti or burst animation
- **Progress**: Animated progress bars
- **Buttons**: Ripple or bounce on tap
- **Badges**: Pop-in animation when earned
- **Transitions**: Smooth fade/slide between screens

---

## 7. Tone & Voice

- **Friendly, playful, and encouraging**
- Use positive reinforcement ("Great job!", "Streak continued!", "Joker earned!")
- Short, clear labels and messages
- Avoid jargon; use game-like language

---

## 8. Example Flutter Widget Guidelines

- Use `Container` with `BoxDecoration` for cards (rounded, shadow)
- Use `ElevatedButton` with custom style for main actions
- Use `LinearProgressIndicator` with custom height and rounded corners
- Use `CircleAvatar` or custom SVG for avatars/mascots
- Use `AnimatedContainer` or `AnimatedSwitcher` for transitions

---

## 9. Assets & Resources

- Place all icons in `/assets/icons/` as SVG or PNG
- Place illustrations in `/assets/illustrations/`
- Define theme colors in `theme.dart` for easy reuse

---

## 10. Example Color Usage

```dart
// Example: Main action button
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Color(0xFF4FC3F7), // Primary
    shape: StadiumBorder(),
    elevation: 4,
    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
  ),
  onPressed: ...,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.check_circle, color: Colors.white),
      SizedBox(width: 8),
      Text('Check In', style: TextStyle(fontWeight: FontWeight.bold)),
    ],
  ),
)
```

---

## 11. References
- Pokémon GO UI (for inspiration)
- Material Design 3 (for accessibility and structure)

---

**Keep this document updated as the app evolves! Every new screen/component should follow these principles for a harmonious, playful, and consistent BetPot experience.** 