import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../domain/bet/models/reward_category.dart';
import '../../app/app_theme.dart';
import '../../shared/common.dart';
import '../../shared/wishlist_icon.dart';

class UiKitScreen extends StatefulWidget {
  const UiKitScreen({super.key});

  @override
  State<UiKitScreen> createState() => _UiKitScreenState();
}

class _UiKitScreenState extends State<UiKitScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BetPotDesignSystem.background,
      appBar: AppBar(
        title: Text('BetPot UI Kit', style: TextStyle(
          color: Color(0xFF0A2233), // Very dark blue
          fontWeight: FontWeight.bold,
        )),
        backgroundColor: BetPotDesignSystem.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionTitle('Headers'),
          _buildHeadersSection(),
          const SizedBox(height: 32),
          _buildSectionTitle('Cards'),
          _buildCardsSection(),
          const SizedBox(height: 32),
          _buildSectionTitle('Icons'),
          _buildIconsSection(),
          const SizedBox(height: 32),
          _buildSectionTitle('Progress Bar'),
          _buildProgressBarSection(),
          const SizedBox(height: 32),
          _buildSectionTitle('Chips'),
          _buildChipsSection(),
          const SizedBox(height: 32),
          _buildSectionTitle('Typography'),
          _buildTypographySection(),
          const SizedBox(height: 32),
          _buildSectionTitle('Buttons'),
          _buildButtonsSection(),
          const SizedBox(height: 32),
          _buildSectionTitle('Inputs & Controls'),
          _buildInputsSection(),
          const SizedBox(height: 32),
          _buildSectionTitle('States & Feedback'),
          _buildStatesSection(),
          const SizedBox(height: 32),
          _buildSectionTitle('Icon Value Badge'),
          _buildIconValueBadgeDemo(),
          const SizedBox(height: 32),
          _buildSectionTitle('Value Display Styles'),
          _buildValueDisplayStylesDemo(),
          const SizedBox(height: 32),
          _buildSectionTitle('Carousel Variations'),
          _buildCarouselVariationsDemo(),
          const SizedBox(height: 32),
          _buildSectionTitle('Minimal Carousel'),
          _buildMinimalCarouselDemo(),
          const SizedBox(height: 32),
          _buildSectionTitle('Minimal Text Inputs'),
          _buildMinimalTextInputsDemo(),
          const SizedBox(height: 32),
          _buildSectionTitle('Chip Selection Variants'),
          _buildChipSelectionVariantsDemo(),
          const SizedBox(height: 32),
          _buildSectionTitle('Dropdown with Modal/Drawer'),
          _buildDropdownModalDemo(),
          const SizedBox(height: 32),
          _buildSectionTitle('Toggle (Public/Private)'),
          _buildToggleDemo(),
          const SizedBox(height: 32),
          _buildSectionTitle('Sliding/Swiping Button'),
          _buildSlidingButtonDemo(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title, style: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: Color(0xFF0A2233),
    )),
  );

  Widget _buildHeadersSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Headline Large', style: BetPotDesignSystem.headlineLarge.copyWith(color: Color(0xFF0A2233))),
      Text('Title Large', style: BetPotDesignSystem.titleLarge.copyWith(color: Color(0xFF0A2233))),
      Text('Section Header', style: BetPotDesignSystem.titleMedium.copyWith(color: Color(0xFF0A2233))),
    ],
  );

  Widget _buildCardsSection() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      _cardExample(radius: 8, elevation: 1),
      _cardExample(radius: 16, elevation: 4),
      _cardExample(radius: 24, elevation: 8),
    ],
  );

  Widget _cardExample({required double radius, required double elevation}) => Column(
    children: [
      Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        elevation: elevation,
        child: Container(
          width: 100,
          height: 80,
          alignment: Alignment.center,
          child: Text('R$radius\nE$elevation', textAlign: TextAlign.center),
        ),
      ),
      const SizedBox(height: 8),
      Text('Radius $radius\nElevation $elevation', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
    ],
  );

  Widget _buildIconsSection() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      _emojiIcon('🔥'),
      _emojiIcon('💡'),
      _emojiIcon('🎯'),
    ],
  );

  Widget _emojiIcon(String emoji) => Container(
    decoration: BoxDecoration(
      color: BetPotDesignSystem.primary.withOpacity(0.08),
      shape: BoxShape.circle,
    ),
    padding: const EdgeInsets.all(16),
    child: Text(emoji, style: const TextStyle(fontSize: 28)),
  );

  Widget _buildProgressBarSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _progressBar(0.2),
      const SizedBox(height: 12),
      _progressBar(0.5),
      const SizedBox(height: 12),
      _progressBar(0.8),
    ],
  );

  Widget _progressBar(double value) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: LinearProgressIndicator(
      value: value,
      backgroundColor: BetPotDesignSystem.background,
      valueColor: AlwaysStoppedAnimation(BetPotDesignSystem.primary),
      minHeight: 14,
    ),
  );

  Widget _buildChipsSection() {
    final categories = [
      'routine', 'body', 'mind', 'money', 'work', 'social'
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final cat in categories) ...[
          _chipExample(cat, selected: true),
          _chipExample(cat, selected: false),
        ]
      ],
    );
  }

  Widget _chipExample(String category, {required bool selected}) {
    final color = BetPotDesignSystem.categoryColors[category]!;
    final light = BetPotDesignSystem.categoryLightColors[category]!;
    final dark = BetPotDesignSystem.categoryDarkColors[category]!;
    return Chip(
      label: Text(
        category[0].toUpperCase() + category.substring(1),
        style: TextStyle(
          color: selected ? dark : Colors.grey,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: selected ? light : Colors.transparent,
      shape: const StadiumBorder(),
      side: selected ? BorderSide.none : const BorderSide(color: Colors.grey),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  // --- Typography Section ---
  Widget _buildTypographySection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Headline Large', style: BetPotDesignSystem.headlineLarge),
      Text('Headline Medium', style: BetPotDesignSystem.headlineMedium),
      Text('Headline Small', style: BetPotDesignSystem.headlineSmall),
      Text('Title Large', style: BetPotDesignSystem.titleLarge),
      Text('Title Medium', style: BetPotDesignSystem.titleMedium),
      Text('Title Small', style: BetPotDesignSystem.titleSmall),
      Text('Body Large', style: BetPotDesignSystem.bodyLarge),
      Text('Body Medium', style: BetPotDesignSystem.bodyMedium),
      Text('Body Small', style: BetPotDesignSystem.bodySmall),
      Text('Label Large', style: BetPotDesignSystem.labelLarge),
      Text('Label Medium', style: BetPotDesignSystem.labelMedium),
      Text('Label Small', style: BetPotDesignSystem.labelSmall),
    ],
  );

  // --- Buttons Section ---
  Widget _buildButtonsSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Primary Pill Button with Gradient
      Container(
        margin: const EdgeInsets.only(bottom: 24),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                BetPotDesignSystem.primary,
                BetPotDesignSystem.primary.withOpacity(0.8),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: BetPotDesignSystem.primary.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(32),
              onTap: () {},
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                child: Text(
                  'Primary Action',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      
      // Standard Button Styles
      Text('Standard Buttons', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 12),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          ElevatedButton(
            onPressed: () {},
            child: const Text('Solid'),
          ),
          OutlinedButton(
            onPressed: () {},
            child: const Text('Outline'),
          ),
          FilledButton(
            onPressed: () {},
            child: const Text('Filled'),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [BetPotDesignSystem.routineBlue, BetPotDesignSystem.bodyGreen, BetPotDesignSystem.mindLavender],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {},
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Text('Gradient', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                ),
              ),
            ),
          ),
        ],
      ),
      
      const SizedBox(height: 32),
      
      // Circular Icon Buttons
      Text('Circular Icon Buttons', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 12),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          // Primary circular button
          Container(
            decoration: BoxDecoration(
              color: BetPotDesignSystem.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: BetPotDesignSystem.primary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.add, color: Colors.white),
              iconSize: 24,
            ),
          ),
          
          // Secondary circular button
          Container(
            decoration: BoxDecoration(
              color: BetPotDesignSystem.surface,
              shape: BoxShape.circle,
              border: Border.all(color: BetPotDesignSystem.primary, width: 1.5),
            ),
            child: IconButton(
              onPressed: () {},
              icon: Icon(Icons.copy, color: BetPotDesignSystem.primary),
              iconSize: 20,
            ),
          ),
          
          // Ghost circular button
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.favorite_border, color: BetPotDesignSystem.onSurfaceVariant),
            iconSize: 20,
          ),
          
          // Small circular button
          Container(
            decoration: BoxDecoration(
              color: BetPotDesignSystem.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: () {},
              icon: Icon(Icons.more_vert, color: BetPotDesignSystem.onSurface),
              iconSize: 18,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ),
          
          // Category-colored circular button
          Container(
            decoration: BoxDecoration(
              color: BetPotDesignSystem.routineBlue,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.star, color: Colors.white),
              iconSize: 20,
            ),
          ),
        ],
      ),
      
      const SizedBox(height: 32),
      
      // Sliding Button
      Text('Sliding Button', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 12),
      Center(child: _SlidingButtonDemo()),
      
      const SizedBox(height: 32),
      
      // Button Sizes
      Text('Button Sizes', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 12),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          SizedBox(
            height: 32,
            child: ElevatedButton(
              onPressed: () {},
              child: const Text('Small'),
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            child: const Text('Medium'),
          ),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: () {},
              child: const Text('Large'),
            ),
          ),
        ],
      ),
    ],
  );

  // --- Inputs & Controls Section ---
  Widget _buildInputsSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Essential Input Controls
      Text('Essential Controls', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 12),
      Wrap(
        spacing: 32,
        runSpacing: 32,
        children: [
          // Switch
          Switch(value: true, onChanged: (_) {}),
          // Checkbox
          Checkbox(value: true, onChanged: (_) {}),
          // Radio
          Radio<int>(value: 1, groupValue: 1, onChanged: (_) {}),
          // Slider
          SizedBox(
            width: 160,
            child: Slider(value: 0.6, onChanged: (_) {}),
          ),
        ],
      ),
      
      const SizedBox(height: 32),
      
      // Interactive Controls
      Text('Interactive Controls', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 12),
      Wrap(
        spacing: 32,
        runSpacing: 32,
        children: [
          // Stepper
          _StepperDemo(),
          // Date Picker
          _DatePickerDemo(),
          // Time Picker
          _TimePickerDemo(),
          // Segmented Control
          _SegmentedControlDemo(),
          // Tag Selector
          _TagSelectorDemo(),
          // Color Picker
          _ColorPickerDemo(),
          // Frequency Selector
          _FrequencySelectorDemo(),
        ],
      ),
    ],
  );

  // --- States & Feedback Section ---
  Widget _buildStatesSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Loading State', style: BetPotDesignSystem.titleMedium),
      const SizedBox(height: 8),
      Center(child: CircularProgressIndicator()),
      const SizedBox(height: 24),
      Text('Error State', style: BetPotDesignSystem.titleMedium),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: BetPotDesignSystem.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(Icons.error_outline, color: BetPotDesignSystem.error, size: 48),
            const SizedBox(height: 16),
            Text('Something went wrong', style: BetPotDesignSystem.titleMedium),
            const SizedBox(height: 8),
            Text('Please try again later', style: BetPotDesignSystem.bodyMedium),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () {}, child: const Text('Retry')),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Text('Empty State', style: BetPotDesignSystem.titleMedium),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: BetPotDesignSystem.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, color: BetPotDesignSystem.onSurfaceVariant, size: 48),
            const SizedBox(height: 16),
            Text('No items yet', style: BetPotDesignSystem.titleMedium),
            const SizedBox(height: 8),
            Text('Create your first item to get started', style: BetPotDesignSystem.bodyMedium),
          ],
        ),
      ),
    ],
  );

  // --- Icon Value Badge Demo ---
  Widget _buildIconValueBadgeDemo() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _iconValueBadge(icon: Icons.card_giftcard, value: 7, label: 'Rewards'),
      const SizedBox(width: 24),
      _iconValueBadge(icon: Icons.star, value: 12, label: 'Points'),
    ],
  );
  Widget _iconValueBadge({required IconData icon, required int value, required String label}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      color: BetPotDesignSystem.surface,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [BoxShadow(color: BetPotDesignSystem.shadow, blurRadius: 8, offset: Offset(0,2))],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: BetPotDesignSystem.primary, size: 22),
        const SizedBox(width: 8),
        Text('$value', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: BetPotDesignSystem.onSurface)),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(fontSize: 14, color: BetPotDesignSystem.onSurfaceVariant)),
      ],
    ),
  );

  // --- Value Display Styles Demo ---
  Widget _buildValueDisplayStylesDemo() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Original Icon Value Badge
      Text('Original Style', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _iconValueBadge(icon: Icons.card_giftcard, value: 7, label: 'Rewards'),
          const SizedBox(width: 24),
          _iconValueBadge(icon: Icons.star, value: 12, label: 'Points'),
        ],
      ),
      
      const SizedBox(height: 32),
      
      // Transparent Rectangle Background
      Text('Transparent Rectangle', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _transparentValueBadge(value: 7, label: 'Rewards', isDark: false),
          const SizedBox(width: 16),
          _transparentValueBadge(value: 12, label: 'Points', isDark: true),
        ],
      ),
      
      const SizedBox(height: 32),
      
      // Minimal Text Only
      Text('Minimal Text Only', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _minimalValueDisplay(value: 7, label: 'Rewards'),
          const SizedBox(width: 24),
          _minimalValueDisplay(value: 12, label: 'Points'),
        ],
      ),
      
      const SizedBox(height: 32),
      
      // Pill Shape with Category Color
      Text('Category Colored Pills', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _categoryValuePill(value: 7, label: 'Routine', category: 'routine'),
          _categoryValuePill(value: 12, label: 'Body', category: 'body'),
          _categoryValuePill(value: 5, label: 'Mind', category: 'mind'),
        ],
      ),
      
      const SizedBox(height: 32),
      
      // Large Prominent Display
      Text('Large Prominent Display', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      Center(
        child: _largeValueDisplay(value: 42, label: 'Total Points'),
      ),
    ],
  );

  Widget _transparentValueBadge({required int value, required String label, required bool isDark}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: isDark 
        ? Colors.black.withOpacity(0.08) 
        : Colors.white.withOpacity(0.6),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: isDark 
          ? Colors.black.withOpacity(0.1) 
          : Colors.white.withOpacity(0.3),
        width: 1,
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.black : Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.black54 : Colors.black54,
          ),
        ),
      ],
    ),
  );

  Widget _minimalValueDisplay({required int value, required String label}) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        '$value',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          color: BetPotDesignSystem.onSurface,
        ),
      ),
      Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: BetPotDesignSystem.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );

  Widget _categoryValuePill({required int value, required String label, required String category}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: BetPotDesignSystem.categoryLightColors[category],
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: BetPotDesignSystem.categoryColors[category]!,
        width: 1.5,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: BetPotDesignSystem.categoryDarkColors[category],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: BetPotDesignSystem.categoryDarkColors[category],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );

  Widget _largeValueDisplay({required int value, required String label}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          BetPotDesignSystem.primary.withOpacity(0.1),
          BetPotDesignSystem.primary.withOpacity(0.05),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: BetPotDesignSystem.primary.withOpacity(0.2),
        width: 1,
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w900,
            color: BetPotDesignSystem.primary,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: BetPotDesignSystem.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  // --- Carousel Variations Demo ---
  Widget _buildCarouselVariationsDemo() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Horizontal Scroll Carousel
      Text('Horizontal Scroll', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      SizedBox(
        height: 80,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 5,
          itemBuilder: (context, index) => Container(
            width: 120,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: BetPotDesignSystem.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: BetPotDesignSystem.shadow,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'Reward ${index + 1}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: BetPotDesignSystem.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
      
      const SizedBox(height: 32),
      
      // Dots Indicator Carousel
      Text('Dots Indicator', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      _DotsCarouselDemo(),
      
      const SizedBox(height: 32),
      
      // Compact Cards Carousel
      Text('Compact Cards', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      SizedBox(
        height: 60,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 6,
          itemBuilder: (context, index) => Container(
            width: 100,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: BetPotDesignSystem.categoryLightColors.values.elementAt(index % 6),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: BetPotDesignSystem.categoryColors.values.elementAt(index % 6),
                width: 1,
              ),
            ),
            child: Center(
              child: Text(
                'R${index + 1}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: BetPotDesignSystem.categoryDarkColors.values.elementAt(index % 6),
                ),
              ),
            ),
          ),
        ),
      ),
      
      const SizedBox(height: 32),
      
      // Minimal Swipe Indicator
      Text('Minimal Swipe', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      _MinimalSwipeCarouselDemo(),
    ],
  );

  // --- Minimal Carousel Demo ---
  Widget _buildMinimalCarouselDemo() => _MinimalCarouselDemo();

  // --- Minimal Text Inputs Demo ---
  Widget _buildMinimalTextInputsDemo() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Borderless
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Borderless input',
            border: InputBorder.none,
            filled: true,
            fillColor: BetPotDesignSystem.surfaceVariant,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
      // Underline only
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Underline only',
            border: const UnderlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
          ),
        ),
      ),
      // Minimal filled
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Minimal filled',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            filled: true,
            fillColor: BetPotDesignSystem.surfaceVariant,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
    ],
  );

  // --- Chip Selection Variants Demo ---
  Widget _buildChipSelectionVariantsDemo() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Challenge Category', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      Wrap(
        spacing: 10,
        children: [
          for (final cat in ['routine', 'body', 'mind', 'money', 'work', 'social'])
            ChoiceChip(
              label: Text(cat[0].toUpperCase() + cat.substring(1)),
              selected: cat == 'routine',
              selectedColor: BetPotDesignSystem.categoryLightColors[cat],
              labelStyle: TextStyle(
                color: BetPotDesignSystem.categoryDarkColors[cat],
                fontWeight: FontWeight.bold,
              ),
              backgroundColor: Colors.transparent,
              side: BorderSide(color: BetPotDesignSystem.categoryColors[cat]!, width: 1.5),
              shape: StadiumBorder(),
              onSelected: (_) {},
            ),
        ],
      ),
      const SizedBox(height: 20),
      Text('Frequency', style: BetPotDesignSystem.labelLarge),
      const SizedBox(height: 8),
      ToggleButtons(
        isSelected: [true, false],
        borderRadius: BorderRadius.circular(20),
        selectedColor: BetPotDesignSystem.primary,
        fillColor: BetPotDesignSystem.primary.withOpacity(0.12),
        color: BetPotDesignSystem.onSurfaceVariant,
        children: [
          Padding(padding: EdgeInsets.symmetric(horizontal: 18), child: Text('Daily')),
          Padding(padding: EdgeInsets.symmetric(horizontal: 18), child: Text('Weekly')),
        ],
        onPressed: (_) {},
      ),
    ],
  );

  // --- Dropdown with Modal/Drawer Demo ---
  Widget _buildDropdownModalDemo() => _DropdownModalDemo();

  // --- Toggle Demo ---
  Widget _buildToggleDemo() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text('Private', style: TextStyle(color: BetPotDesignSystem.onSurfaceVariant)),
      Switch(
        value: true,
        onChanged: (_) {},
        activeColor: BetPotDesignSystem.primary,
        inactiveThumbColor: BetPotDesignSystem.onSurfaceVariant,
      ),
      Text('Public', style: TextStyle(color: BetPotDesignSystem.primary)),
    ],
  );

  // --- Sliding/Swiping Button Demo ---
  Widget _buildSlidingButtonDemo() => _SlidingButtonDemo();
}

// --- Stepper Demo ---
class _StepperDemo extends StatefulWidget {
  @override
  State<_StepperDemo> createState() => _StepperDemoState();
}
class _StepperDemoState extends State<_StepperDemo> {
  int _value = 1;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.remove),
            onPressed: _value > 0 ? () => setState(() => _value--) : null,
            color: theme.colorScheme.primary,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.colorScheme.primary.withOpacity(0.15)),
            ),
            child: Text('$_value', style: theme.textTheme.bodyLarge),
          ),
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => setState(() => _value++),
            color: theme.colorScheme.primary,
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text('Progress Stepper', style: theme.textTheme.bodySmall),
    ]);
  }
}

// --- Date Picker Demo ---
class _DatePickerDemo extends StatefulWidget {
  @override
  State<_DatePickerDemo> createState() => _DatePickerDemoState();
}
class _DatePickerDemoState extends State<_DatePickerDemo> {
  DateTime? _selectedDate;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(children: [
      OutlinedButton(
        onPressed: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
          );
          if (picked != null) setState(() => _selectedDate = picked);
        },
        child: Text(_selectedDate == null ? 'Pick Date' : '${_selectedDate!.toLocal()}'.split(' ')[0]),
        style: OutlinedButton.styleFrom(
          shape: StadiumBorder(),
          side: BorderSide(color: theme.colorScheme.primary),
        ),
      ),
      const SizedBox(height: 8),
      Text('Date Picker', style: theme.textTheme.bodySmall),
    ]);
  }
}

// --- Time Picker Demo ---
class _TimePickerDemo extends StatefulWidget {
  @override
  State<_TimePickerDemo> createState() => _TimePickerDemoState();
}
class _TimePickerDemoState extends State<_TimePickerDemo> {
  TimeOfDay? _selectedTime;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(children: [
      OutlinedButton(
        onPressed: () async {
          final picked = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.now(),
          );
          if (picked != null) setState(() => _selectedTime = picked);
        },
        child: Text(_selectedTime == null ? 'Pick Time' : _selectedTime!.format(context)),
        style: OutlinedButton.styleFrom(
          shape: StadiumBorder(),
          side: BorderSide(color: theme.colorScheme.primary),
        ),
      ),
      const SizedBox(height: 8),
      Text('Time Picker', style: theme.textTheme.bodySmall),
    ]);
  }
}

// --- Segmented Control Demo ---
class _SegmentedControlDemo extends StatefulWidget {
  @override
  State<_SegmentedControlDemo> createState() => _SegmentedControlDemoState();
}
class _SegmentedControlDemoState extends State<_SegmentedControlDemo> {
  int _selected = 0;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(children: [
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.primary.withOpacity(0.15)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => GestureDetector(
            onTap: () => setState(() => _selected = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: _selected == i ? theme.colorScheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                ['Routine', 'Body', 'Mind'][i],
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: _selected == i ? Colors.white : theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )),
        ),
      ),
      const SizedBox(height: 8),
      Text('Category Tabs', style: theme.textTheme.bodySmall),
    ]);
  }
}

// --- Tag Selector Demo ---
class _TagSelectorDemo extends StatefulWidget {
  @override
  State<_TagSelectorDemo> createState() => _TagSelectorDemoState();
}
class _TagSelectorDemoState extends State<_TagSelectorDemo> {
  final List<String> _tags = ['Routine', 'Body', 'Mind', 'Money', 'Work', 'Social'];
  final Set<String> _selected = {'Routine'};
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(children: [
      Wrap(
        spacing: 8,
        children: _tags.map((tag) => ChoiceChip(
          label: Text(tag),
          selected: _selected.contains(tag),
          onSelected: (v) => setState(() {
            if (v) {
              _selected.add(tag);
            } else {
              _selected.remove(tag);
            }
          }),
          selectedColor: theme.colorScheme.primary,
          backgroundColor: theme.colorScheme.surface,
          labelStyle: TextStyle(
            color: _selected.contains(tag) ? Colors.white : theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        )).toList(),
      ),
      const SizedBox(height: 8),
      Text('Category Tags', style: theme.textTheme.bodySmall),
    ]);
  }
}

// --- Color Picker Demo ---
class _ColorPickerDemo extends StatefulWidget {
  @override
  State<_ColorPickerDemo> createState() => _ColorPickerDemoState();
}
class _ColorPickerDemoState extends State<_ColorPickerDemo> {
  final List<Color> _colors = [
    BetPotDesignSystem.routineBlue, // Routine Blue
    BetPotDesignSystem.bodyGreen, // Body Green
    BetPotDesignSystem.mindLavender, // Mind Lavender
    BetPotDesignSystem.moneyYellow, // Money Yellow
    BetPotDesignSystem.workBrown, // Work Brown
    BetPotDesignSystem.socialPink, // Social Pink
  ];
  Color _selected = BetPotDesignSystem.routineBlue;
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Wrap(
        spacing: 8,
        children: _colors.map((c) => GestureDetector(
          onTap: () => setState(() => _selected = c),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: Border.all(
                color: _selected == c ? Colors.black.withOpacity(0.2) : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                if (_selected == c)
                  BoxShadow(
                    color: c.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
              ],
            ),
          ),
        )).toList(),
      ),
      const SizedBox(height: 8),
      Text('Category Colors', style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}

// --- Frequency Selector Demo ---
class _FrequencySelectorDemo extends StatefulWidget {
  @override
  State<_FrequencySelectorDemo> createState() => _FrequencySelectorDemoState();
}
class _FrequencySelectorDemoState extends State<_FrequencySelectorDemo> {
  final List<String> _freqs = ['Routine', 'Body', 'Mind'];
  int _selected = 0;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(_freqs.length, (i) => GestureDetector(
          onTap: () => setState(() => _selected = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _selected == i ? theme.colorScheme.primary : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _selected == i ? theme.colorScheme.primary : theme.colorScheme.primary.withOpacity(0.15),
              ),
            ),
            child: Text(
              _freqs[i],
              style: theme.textTheme.bodyMedium?.copyWith(
                color: _selected == i ? Colors.white : theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        )),
      ),
      const SizedBox(height: 8),
      Text('Category Selector', style: theme.textTheme.bodySmall),
    ]);
  }
}

// --- Minimal Carousel Widget ---
class _MinimalCarouselDemo extends StatefulWidget {
  @override
  State<_MinimalCarouselDemo> createState() => _MinimalCarouselDemoState();
}
class _MinimalCarouselDemoState extends State<_MinimalCarouselDemo> {
  int _index = 0;
  final List<String> _items = ['Reward 1', 'Reward 2', 'Reward 3'];
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.chevron_left, color: BetPotDesignSystem.primary),
          onPressed: _index > 0 ? () => setState(() => _index--) : null,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: BetPotDesignSystem.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: BetPotDesignSystem.shadow, blurRadius: 4, offset: Offset(0,1))],
          ),
          child: Text(_items[_index], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        IconButton(
          icon: Icon(Icons.chevron_right, color: BetPotDesignSystem.primary),
          onPressed: _index < _items.length - 1 ? () => setState(() => _index++) : null,
        ),
      ],
    );
  }
}

// --- Dropdown Modal Demo ---
class _DropdownModalDemo extends StatefulWidget {
  @override
  State<_DropdownModalDemo> createState() => _DropdownModalDemoState();
}
class _DropdownModalDemoState extends State<_DropdownModalDemo> {
  String _selected = '3 days';
  final List<String> _options = ['1 day', '2 days', '3 days', '4 days', '5 days', '6 days', '7 days'];
  void _showModal() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final opt in _options)
            ListTile(
              title: Text(opt, style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                setState(() => _selected = opt);
                Navigator.pop(context);
              },
              selected: _selected == opt,
              selectedTileColor: BetPotDesignSystem.primary.withOpacity(0.08),
            ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _showModal,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: BetPotDesignSystem.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: BetPotDesignSystem.primary, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_selected, style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 12),
            Icon(Icons.expand_more, color: BetPotDesignSystem.primary),
          ],
        ),
      ),
    );
  }
}

// --- Sliding Button Demo ---
class _SlidingButtonDemo extends StatefulWidget {
  @override
  State<_SlidingButtonDemo> createState() => _SlidingButtonDemoState();
}
class _SlidingButtonDemoState extends State<_SlidingButtonDemo> {
  double _drag = 0;
  bool _confirmed = false;
  @override
  Widget build(BuildContext context) {
    final width = 260.0;
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _drag = (_drag + details.delta.dx).clamp(0, width - 56);
        });
      },
      onHorizontalDragEnd: (_) {
        if (_drag > width * 0.6) {
          setState(() {
            _drag = width - 56;
            _confirmed = true;
          });
        } else {
          setState(() {
            _drag = 0;
            _confirmed = false;
          });
        }
      },
      child: Stack(
        children: [
          Container(
            width: width,
            height: 56,
            decoration: BoxDecoration(
              color: _confirmed ? BetPotDesignSystem.success : BetPotDesignSystem.error,
              borderRadius: BorderRadius.circular(32),
            ),
            alignment: Alignment.center,
            child: Text(
              _confirmed ? 'Checked In!' : 'Slide to Check In',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          Positioned(
            left: _drag,
            top: 0,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: Offset(0,2))],
              ),
              child: Icon(
                _confirmed ? Icons.check : Icons.close,
                color: _confirmed ? BetPotDesignSystem.success : BetPotDesignSystem.error,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Dots Carousel Demo ---
class _DotsCarouselDemo extends StatefulWidget {
  @override
  State<_DotsCarouselDemo> createState() => _DotsCarouselDemoState();
}
class _DotsCarouselDemoState extends State<_DotsCarouselDemo> {
  int _currentIndex = 0;
  final List<String> _items = ['Reward 1', 'Reward 2', 'Reward 3', 'Reward 4'];
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: BetPotDesignSystem.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: BetPotDesignSystem.primary.withOpacity(0.2)),
          ),
          child: Center(
            child: Text(
              _items[_currentIndex],
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: BetPotDesignSystem.onSurface,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_items.length, (index) => GestureDetector(
            onTap: () => setState(() => _currentIndex = index),
            child: Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentIndex == index 
                  ? BetPotDesignSystem.primary 
                  : BetPotDesignSystem.onSurfaceVariant.withOpacity(0.3),
              ),
            ),
          )),
        ),
      ],
    );
  }
}

// --- Minimal Swipe Carousel Demo ---
class _MinimalSwipeCarouselDemo extends StatefulWidget {
  @override
  State<_MinimalSwipeCarouselDemo> createState() => _MinimalSwipeCarouselDemoState();
}
class _MinimalSwipeCarouselDemoState extends State<_MinimalSwipeCarouselDemo> {
  int _currentIndex = 0;
  final List<String> _items = ['Reward A', 'Reward B', 'Reward C'];
  
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.chevron_left, color: BetPotDesignSystem.onSurfaceVariant),
          onPressed: _currentIndex > 0 ? () => setState(() => _currentIndex--) : null,
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: BetPotDesignSystem.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                _items[_currentIndex],
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: BetPotDesignSystem.onSurface,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.chevron_right, color: BetPotDesignSystem.onSurfaceVariant),
          onPressed: _currentIndex < _items.length - 1 ? () => setState(() => _currentIndex++) : null,
        ),
      ],
    );
  }
}

