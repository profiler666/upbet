import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:ui';
import 'package:google_fonts/google_fonts.dart';

class UiKitScreen extends StatelessWidget {
  const UiKitScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('UI Kit'),
        leading: BackButton(),
        backgroundColor: const Color(0xFF2B2D3A),
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Typography Section
            _SectionHeader('Typography'),
            _SectionNote('Use these styles for all text in the app.'),
            _TypographyShowcase(),
            const SizedBox(height: 32),

            // Colors Section
            _SectionHeader('Colors'),
            _SectionNote('Primary, secondary, background, and accent colors.'),
            _ColorSwatchShowcase(),
            const SizedBox(height: 32),

            // Buttons Section
            _SectionHeader('Buttons'),
            _SectionNote('Use these button styles for actions.'),
            _ButtonShowcase(),
            const SizedBox(height: 32),

            // Cards Section
            _SectionHeader('Cards'),
            _SectionNote('Use cards for grouping related information.'),
            _CardShowcase(),
            const SizedBox(height: 32),

            // Toggles Section
            _SectionHeader('Toggles & Switches'),
            _SectionNote('Use toggles for on/off settings.'),
            _ToggleShowcase(),
            const SizedBox(height: 32),

            // Chips Section
            _SectionHeader('Chips'),
            _SectionNote('Use chips for filters, actions, or selections.'),
            _ChipShowcase(),
            const SizedBox(height: 32),

            // Progress Section
            _SectionHeader('Progress Indicators'),
            _SectionNote('Use these for loading and progress states.'),
            _ProgressShowcase(),
            const SizedBox(height: 32),

            // Icons Section
            _SectionHeader('Icons'),
            _SectionNote('Use playful icons for actions and status.'),
            _IconShowcase(),
            const SizedBox(height: 32),

            _SectionHeader('Modal Card'),
            _SectionNote('Floating summary card for XP, rewards, etc.'),
            _ModalCardShowcase(),
            const SizedBox(height: 32),

            _SectionHeader('List Items'),
            _SectionNote('Use for item lists, inventory, or stats.'),
            _ListItemShowcase(),
            const SizedBox(height: 32),

            _SectionHeader('Blurry Green Background'),
            _SectionNote('Use for profile headers or special backgrounds.'),
            _BlurryGreenSection(),

            _SectionHeader('Category Pills'),
            _SectionNote('Pills with icons and color backgrounds for types/categories.'),
            _CategoryPillsShowcase(),
            const SizedBox(height: 32),

            _SectionHeader('Stat Bar'),
            _SectionNote('Horizontal progress bars with custom colors, rounded ends, and labels.'),
            _StatBarShowcase(),
            const SizedBox(height: 32),

            _SectionHeader('Tabs'),
            _SectionNote('Pill-shaped or underline-style tabs for section switching.'),
            _TabsShowcase(),
            const SizedBox(height: 32),

            _SectionHeader('Info Row'),
            _SectionNote('Icon + value + label rows, with subtle dividers.'),
            _InfoRowShowcase(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2B2D3A),
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}

class _SectionNote extends StatelessWidget {
  final String text;
  const _SectionNote(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
      ),
    );
  }
}

class _TypographyShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Headline Large', style: theme.textTheme.headlineLarge),
        Text('Headline Medium', style: theme.textTheme.headlineMedium),
        Text('Headline Small', style: theme.textTheme.headlineSmall),
        Text('Title Large', style: theme.textTheme.titleLarge),
        Text('Title Medium', style: theme.textTheme.titleMedium),
        Text('Title Small', style: theme.textTheme.titleSmall),
        Text('Body Large', style: theme.textTheme.bodyLarge),
        Text('Body Medium', style: theme.textTheme.bodyMedium),
        Text('Body Small', style: theme.textTheme.bodySmall),
        Text('Label Large', style: theme.textTheme.labelLarge),
        Text('Label Medium', style: theme.textTheme.labelMedium),
        Text('Label Small', style: theme.textTheme.labelSmall),
      ],
    );
  }
}

class _ColorSwatchShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = [
      {'name': 'Primary', 'color': const Color(0xFF4FC3F7)},
      {'name': 'Secondary', 'color': const Color(0xFFFFB74D)},
      {'name': 'Accent', 'color': const Color(0xFF81C784)},
      {'name': 'Background', 'color': Colors.white},
      {'name': 'Surface', 'color': const Color(0xFFF5F5F5)},
      {'name': 'Error', 'color': const Color(0xFFE57373)},
    ];
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: colors.map((c) => Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: c['color'] as Color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(c['name'] as String, style: Theme.of(context).textTheme.labelMedium),
        ],
      )).toList(),
    );
  }
}

class _ButtonShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        // Primary pill-shaped button with gradient
        SizedBox(
          height: 44,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4FC3F7), Color(0xFF81C784)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                textStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 16, letterSpacing: 1.2),
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ),
              child: const Text('PRIM400'),
            ),
          ),
        ),
        // Secondary button: plain, less vibrant color
        SizedBox(
          height: 44,
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              foregroundColor: Color(0xFF2B2D3A),
              backgroundColor: Color(0xFFE0E0E0),
              padding: const EdgeInsets.symmetric(horizontal: 32),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16, letterSpacing: 1.2),
            ),
            child: const Text('SECO500'),
          ),
        ),
        // Icon buttons (light, dark, outlined, and gradient styles)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Light style icon button
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Color(0xFF4FC3F7), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(Icons.check, color: Color(0xFF4FC3F7)),
                onPressed: () {},
                iconSize: 28,
                splashRadius: 28,
                tooltip: 'Light Icon Button',
              ),
            ),
            SizedBox(width: 20),
            // Dark style icon button with gradient
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4FC3F7), Color(0xFF1976D2)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: IconButton(
                icon: ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return LinearGradient(
                      colors: [Colors.white, Color(0xFFE3F2FD)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ).createShader(bounds);
                  },
                  child: Icon(Icons.check, color: Colors.white),
                ),
                onPressed: () {},
                iconSize: 28,
                splashRadius: 28,
                tooltip: 'Dark Icon Button',
              ),
            ),
            SizedBox(width: 20),
            // Outlined icon button (no background, only border)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Color(0xFF4FC3F7), width: 2),
              ),
              child: IconButton(
                icon: Icon(Icons.settings, color: Color(0xFF4FC3F7)),
                onPressed: () {},
                iconSize: 28,
                splashRadius: 28,
                tooltip: 'Outlined Icon Button',
              ),
            ),
            SizedBox(width: 20),
            // Gradient-filled icon button (matches primary text button)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4FC3F7), Color(0xFF81C784)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(Icons.add, color: Colors.white),
                onPressed: () {},
                iconSize: 28,
                splashRadius: 28,
                tooltip: 'Gradient Icon Button',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CardShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Blurry colorful background
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 320,
            height: 220,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4FC3F7).withOpacity(0.7), Color(0xFFAB47BC).withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),
        ),
        // Bet card
        Container(
          width: 300,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Category and Info Icon
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Color(0xFFFFA726).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.restaurant, color: Color(0xFFFFA726), size: 18),
                        SizedBox(width: 4),
                        Text('Nutrition', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFFA726))),
                      ],
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.info_outline, color: Color(0xFFB0B0B0)),
                ],
              ),
              SizedBox(height: 10),
              // Challenge Title
              Text('Drink 2L of water daily', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              SizedBox(height: 6),
              // Progress Bar
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: 5/14,
                        minHeight: 10,
                        backgroundColor: Color(0xFF4FC3F7).withOpacity(0.15),
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4FC3F7)),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text('5/14', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4FC3F7))),
                ],
              ),
              SizedBox(height: 10),
              // Stats Row
              Row(
                children: [
                  Icon(Icons.local_fire_department, color: Color(0xFFFFA726), size: 18),
                  SizedBox(width: 4),
                  Text('Streak: 3', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(width: 16),
                  Icon(Icons.casino, color: Color(0xFF42A5F5), size: 18),
                  SizedBox(width: 4),
                  Text('Jokers: 1', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(height: 10),
              // Action Row (Check In button)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF4FC3F7), Color(0xFF81C784)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(19),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text('CHECK IN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ToggleShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 32,
      runSpacing: 16,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(value: true, onChanged: null),
            const SizedBox(width: 8),
            const Text('Switch'),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(value: true, onChanged: null),
            const SizedBox(width: 8),
            const Text('Checkbox'),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Radio(value: true, groupValue: true, onChanged: null),
            const SizedBox(width: 8),
            const Text('Radio'),
          ],
        ),
      ],
    );
  }
}

class _ChipShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        Chip(
          label: const Text('Adventure', style: TextStyle(fontWeight: FontWeight.normal, color: Color(0xFF2B2D3A))),
          backgroundColor: const Color(0xFFF5F5F5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        Chip(
          label: const Text('Cash', style: TextStyle(fontWeight: FontWeight.normal, color: Color(0xFF2B2D3A))),
          backgroundColor: const Color(0xFFF5F5F5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        Chip(
          label: const Text('Self Care', style: TextStyle(fontWeight: FontWeight.normal, color: Color(0xFF2B2D3A))),
          backgroundColor: const Color(0xFFF5F5F5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        Chip(
          label: const Text('Lifestyle', style: TextStyle(fontWeight: FontWeight.normal, color: Color(0xFF2B2D3A))),
          backgroundColor: const Color(0xFFF5F5F5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ],
    );
  }
}

class _ProgressShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 32,
      runSpacing: 16,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 120,
              child: LinearProgressIndicator(
                value: 0.7,
                minHeight: 10,
                backgroundColor: Color(0xFFF5F5F5),
                valueColor: AlwaysStoppedAnimation(Color(0xFF4FC3F7)),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
            ),
            const SizedBox(height: 8),
            Text('Linear Progress', style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              value: 0.5,
              backgroundColor: Color(0xFFF5F5F5),
              valueColor: AlwaysStoppedAnimation(Color(0xFF81C784)),
              strokeWidth: 8,
            ),
            const SizedBox(height: 8),
            Text('Circular Progress', style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ],
    );
  }
}

class _IconShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 24,
      runSpacing: 16,
      children: [
        Icon(Icons.star, color: const Color(0xFFFFB74D), size: 36),
        Icon(Icons.catching_pokemon, color: const Color(0xFF4FC3F7), size: 36),
        Icon(Icons.cake, color: const Color(0xFF81C784), size: 36),
        Icon(Icons.favorite, color: const Color(0xFFE57373), size: 36),
        Icon(Icons.check_circle, color: const Color(0xFF81C784), size: 36),
      ],
    );
  }
}

class _ModalCardShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 320,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Check-in successful!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF66BB6A))),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Streak', style: TextStyle(color: Color(0xFFB0B0B0), fontWeight: FontWeight.w500)),
                Text('4', style: TextStyle(color: Color(0xFF42A5F5), fontWeight: FontWeight.bold)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Jokers left', style: TextStyle(color: Color(0xFFB0B0B0), fontWeight: FontWeight.w500)),
                Text('2', style: TextStyle(color: Color(0xFFFFA726), fontWeight: FontWeight.bold)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Completion', style: TextStyle(color: Color(0xFFB0B0B0), fontWeight: FontWeight.w500)),
                Text('6/14', style: TextStyle(color: Color(0xFF66BB6A), fontWeight: FontWeight.bold)),
              ],
            ),
            Divider(height: 24, thickness: 0.5, color: Color(0xFFE0E0E0)),
            Container(
              width: 120,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF81C784), Color(0xFF4FC3F7)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text('OK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListItemShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _ListItem(
            icon: Icons.bubble_chart,
            iconColor: Color(0xFF4FC3F7),
            title: 'Incense',
            subtitle: 'Lures wild Pokémon for 60 minutes.',
            quantity: 2,
          ),
          Divider(height: 1, color: Colors.grey[200]),
          _ListItem(
            icon: Icons.camera_alt,
            iconColor: Color(0xFFFFB74D),
            title: 'Camera',
            subtitle: 'Capture photos of Pokémon.',
            quantity: 1,
          ),
          Divider(height: 1, color: Colors.grey[200]),
          _ListItem(
            icon: Icons.card_giftcard,
            iconColor: Color(0xFF81C784),
            title: 'Gift',
            subtitle: 'Send to a friend. Contains useful items.',
            quantity: 5,
          ),
        ],
      ),
    );
  }
}

class _ListItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final int quantity;
  const _ListItem({required this.icon, required this.iconColor, required this.title, required this.subtitle, required this.quantity});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Stack(
        children: [
          CircleAvatar(
            backgroundColor: iconColor.withOpacity(0.15),
            radius: 28,
            child: Icon(icon, color: iconColor, size: 32),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Text('x$quantity', style: TextStyle(fontWeight: FontWeight.bold, color: iconColor)),
            ),
          ),
        ],
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
      trailing: Icon(Icons.delete_outline, color: Colors.grey[400]),
    );
  }
}

class _BlurryGreenSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: Stack(
        children: [
          // Blurry green background
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB2FF59).withOpacity(0.7), Color(0xFF69F0AE).withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),
          // Foreground card
          Align(
            alignment: Alignment.center,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Blurry Green Background', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 8),
                  Text('Use this style for profile headers or special cards.', style: TextStyle(color: Colors.grey[700])),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}




class _CategoryPillsShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _CategoryPill(label: 'Routine', color: Color(0xFF42A5F5), icon: Icons.repeat),
        SizedBox(width: 12),
        _CategoryPill(label: 'Nutrition', color: Color(0xFFFFA726), icon: Icons.restaurant),
        SizedBox(width: 12),
        _CategoryPill(label: 'Wellness', color: Color(0xFF66BB6A), icon: Icons.favorite),
        SizedBox(width: 12),
        _CategoryPill(label: 'Finances', color: Color(0xFFAB47BC), icon: Icons.attach_money),
        SizedBox(width: 12),
        _CategoryPill(label: 'Creativity', color: Color(0xFFEC407A), icon: Icons.palette),
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  const _CategoryPill({required this.label, required this.color, required this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, letterSpacing: 1)),
        ],
      ),
    );
  }
}

class _StatBarShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StatBar(label: 'Streak', value: 5/14, color: Color(0xFF66BB6A)),
        SizedBox(height: 12),
        _StatBar(label: 'Completion', value: 7/14, color: Color(0xFFFFA726)),
        SizedBox(height: 12),
        _StatBar(label: 'Jokers', value: 2/3, color: Color(0xFF42A5F5)),
      ],
    );
  }
}

class _StatBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _StatBar({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 60, child: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: color))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 12,
              backgroundColor: color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        SizedBox(width: 12),
        Text('${(value * 100).round()}', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}

class _TabsShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _TabPill(label: 'Active Bets', selected: true),
        SizedBox(width: 12),
        _TabPill(label: 'Completed', selected: false),
        SizedBox(width: 12),
        _TabPill(label: 'Failed', selected: false),
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  const _TabPill({required this.label, required this.selected});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? Color(0xFF4FC3F7) : Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(18),
        boxShadow: selected
            ? [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]
            : [],
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : Color(0xFF2B2D3A),
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _InfoRowShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _InfoRow(icon: Icons.calendar_today, value: '7 days left', label: 'Duration'),
        Divider(height: 1, color: Colors.grey[200]),
        _InfoRow(icon: Icons.public, value: 'Public', label: 'Visibility'),
        Divider(height: 1, color: Colors.grey[200]),
        _InfoRow(icon: Icons.group, value: '2 participants', label: 'Participants'),
        Divider(height: 1, color: Colors.grey[200]),
        _InfoRow(icon: Icons.code, value: 'LUCKY-TIGER-123', label: 'Invite Code'),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _InfoRow({required this.icon, required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Color(0xFF4FC3F7)),
      title: Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
      dense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
    );
  }
}

