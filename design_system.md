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

## Overview

BetPot uses a centralized design system (`BetPotDesignSystem`) to ensure visual consistency across the entire app. All colors, typography, spacing, and visual elements are defined in one place and automatically applied throughout the application.

## Location

The design system is located in: `lib/presentation/app/app_theme.dart`

## Key Benefits

1. **Consistency**: All components use the same visual language
2. **Maintainability**: Change colors, fonts, or spacing in one place
3. **Coherence**: UI kit preview automatically reflects design system changes
4. **Scalability**: Easy to add new design tokens
5. **Backward Compatibility**: Legacy `AppColors` class still works
6. **Google Fonts Integration**: Lato font automatically loaded and cached

## Usage

### Colors

```dart
// Use design system colors
Container(
  color: BetPotDesignSystem.primary,
  child: Text('Hello', style: TextStyle(color: BetPotDesignSystem.onSurface)),
)

// Category colors
Container(
  color: BetPotDesignSystem.categoryColors['routine'],
  child: Text('Routine Challenge'),
)
```

### Typography

```dart
// Use predefined text styles with Roboto Condensed font
Text('Headline', style: BetPotDesignSystem.headlineLarge),
Text('Body text', style: BetPotDesignSystem.bodyMedium),
Text('Label', style: BetPotDesignSystem.labelSmall),

// All text styles automatically use Roboto Condensed via Google Fonts
// No need to manually specify font family
```

### Spacing

```dart
// Use consistent spacing
Container(
  padding: EdgeInsets.all(BetPotDesignSystem.spacing16),
  margin: EdgeInsets.symmetric(
    horizontal: BetPotDesignSystem.spacing24,
    vertical: BetPotDesignSystem.spacing8,
  ),
)
```

### Border Radius

```dart
// Use consistent border radius
Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(BetPotDesignSystem.radius16),
  ),
)
```

### Shadows

```dart
// Use predefined shadows
Container(
  decoration: BoxDecoration(
    boxShadow: BetPotDesignSystem.shadowMedium,
  ),
)
```

## Design Tokens

### Colors

- **Primary**: `#4FC3F7` - Main brand color
- **Secondary**: `#FFB74D` - Accent color
- **Accent**: `#81C784` - Success/positive color
- **Background**: `#F7F8FA` - App background
- **Surface**: `#FFFFFF` - Card/surface background
- **Surface Variant**: `#F5F5F5` - Input field background
- **Error**: `#E57373` - Error states
- **Warning**: `#FFD600` - Warning states
- **Success**: `#43A047` - Success states
- **On Background**: `#2B2D3A` - Text on background
- **On Surface**: `#2B2D3A` - Text on surface
- **On Surface Variant**: `#6B7280` - Muted text

### Category Colors

- **Routine**: `#1976D2` (Blue)
- **Nutrition**: `#689F38` (Green)
- **Wellness**: `#D81B60` (Pink)
- **Finances**: `#FBC02D` (Yellow)
- **Creativity**: `#8E24AA` (Purple)

### Typography

- **Font Family**: Roboto Condensed (via Google Fonts)
- **Headline Large**: 32px, Bold
- **Headline Medium**: 28px, Bold
- **Headline Small**: 24px, Bold
- **Title Large**: 22px, Semi-bold
- **Title Medium**: 18px, Semi-bold
- **Title Small**: 16px, Semi-bold
- **Body Large**: 16px, Normal
- **Body Medium**: 14px, Normal
- **Body Small**: 12px, Normal
- **Label Large**: 14px, Medium
- **Label Medium**: 12px, Medium
- **Label Small**: 10px, Medium

### Spacing

- **4px**: `spacing4`
- **8px**: `spacing8`
- **12px**: `spacing12`
- **16px**: `spacing16`
- **20px**: `spacing20`
- **24px**: `spacing24`
- **32px**: `spacing32`
- **48px**: `spacing48`

### Border Radius

- **4px**: `radius4`
- **8px**: `radius8`
- **12px**: `radius12`
- **16px**: `radius16`
- **20px**: `radius20`
- **24px**: `radius24`

### Elevation

- **1px**: `elevation1`
- **2px**: `elevation2`
- **4px**: `elevation4`
- **8px**: `elevation8`

### Shadows

- **Small**: 4px blur, 2px offset
- **Medium**: 8px blur, 4px offset
- **Large**: 16px blur, 8px offset

## Theme Integration

The design system is automatically applied through the `AppTheme.theme` object:

```dart
MaterialApp(
  theme: AppTheme.theme,
  // ... rest of app
)
```

## UI Kit Preview

The UI kit preview (`lib/ui_kit_preview.dart`) automatically uses the design system and will reflect any changes you make to `BetPotDesignSystem`. This makes it easy to:

1. See all design tokens in one place
2. Test changes before applying them
3. Ensure consistency across components
4. Document the design system

## Migration Guide

### From Hardcoded Colors

```dart
// Before
Container(color: Color(0xFF4FC3F7))

// After
Container(color: BetPotDesignSystem.primary)
```

### From Hardcoded Spacing

```dart
// Before
Padding(padding: EdgeInsets.all(16))

// After
Padding(padding: EdgeInsets.all(BetPotDesignSystem.spacing16))
```

### From Hardcoded Typography

```dart
// Before
Text('Hello', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))

// After
Text('Hello', style: BetPotDesignSystem.titleSmall)
```

## Best Practices

1. **Always use design system tokens** instead of hardcoded values
2. **Import the design system** in files that need styling
3. **Use semantic color names** (e.g., `primary` instead of `blue`)
4. **Test changes in the UI kit** before applying to the app
5. **Keep the design system updated** when adding new components
6. **Use the legacy `AppColors` class** only for backward compatibility

## Adding New Design Tokens

To add new design tokens:

1. Add them to `BetPotDesignSystem` class
2. Update the UI kit preview to showcase them
3. Update this documentation
4. Migrate existing components to use the new tokens

Example:

```dart
// In BetPotDesignSystem
static const Color newBrandColor = Color(0xFF123456);
static const double spacing64 = 64.0;

// In UI kit
class _NewTokenShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: BetPotDesignSystem.newBrandColor,
      padding: EdgeInsets.all(BetPotDesignSystem.spacing64),
    );
  }
}
```

## Troubleshooting

### Common Issues

1. **Import missing**: Make sure to import `'../../app/app_theme.dart'`
2. **Token not found**: Check if the token exists in `BetPotDesignSystem`
3. **UI kit not updating**: Restart the preview app after changes
4. **Legacy code**: Use `AppColors` for backward compatibility

### Getting Help

- Check the UI kit preview for examples
- Look at existing components for usage patterns
- Review this documentation for token definitions
- Test changes in the UI kit before applying to the app 