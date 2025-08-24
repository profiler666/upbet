import 'package:flutter/material.dart';
import 'lib/core/theme/design_system.dart';

void main() {
  runApp(const UIPreviewApp());
}

class UIPreviewApp extends StatelessWidget {
  const UIPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Upbet UI Kit Preview',
      theme: UpbetTheme.lightTheme, // Use the complete design system theme
      home: const UIPreviewScreen(),
    );
  }
}

class UIPreviewScreen extends StatelessWidget {
  const UIPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: UpColors.primaryGradient, // Use design system gradient
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: UpSpacing.xl),
              Center(
                child: Text(
                  'Upbet Design System',
                  style: UpTypography.headline1,
                ),
              ),
              const SizedBox(height: UpSpacing.xl),
              
              // Main UI showcase container
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: UpSpacing.md),
                padding: const EdgeInsets.all(UpSpacing.md),
                decoration: UpbetComponentStyles.floatingCardDecoration, // Enhanced card
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('🎨 Enhanced Colors'),
                    _buildColorSwatches(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('📝 Typography with Nunito Sans'),
                    _buildTypographyExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('🔘 Beautiful Pill-Shaped Buttons'),
                    _buildButtonExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('🔄 Toggle Components'),
                    _buildToggleExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('📊 Progress & Status Indicators'),
                    _buildProgressExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('🎚️ Sliders & Interactive Elements'),
                    _buildSliderExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('📱 Modern Input Fields'),
                    _buildInputExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('🎯 Interactive Elements'),
                    _buildInteractiveExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('📅 Calendar & Date Components'),
                    _buildCalendarExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('📋 List & Accordion Components'),
                    _buildListExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('👤 Avatar & Social Components'),
                    _buildAvatarExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('🔔 Notification & Status Components'),
                    _buildNotificationExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('🔍 Search & Filter Components'),
                    _buildSearchExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('📝 Form & Input Components'),
                    _buildFormExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('📏 Spacing & Layout'),
                    _buildSpacingExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('🎭 Enhanced Component Styles'),
                    _buildComponentStyleExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('✨ Modern Effects & Gradients'),
                    _buildModernEffectsExamples(),
                    const SizedBox(height: UpSpacing.lg),

                    _buildSectionTitle('🚀 Theme Integration'),
                    _buildThemeExamples(),
                    const SizedBox(height: UpSpacing.lg),
                  ],
                ),
              ),
              const SizedBox(height: UpSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: UpSpacing.sm),
      child: Text(
        title,
        style: UpTypography.headline3.copyWith(color: UpColors.primary),
      ),
    );
  }

  Widget _buildColorSwatches() {
    return const Wrap(
      spacing: UpSpacing.sm,
      runSpacing: UpSpacing.sm,
      children: [
        _ColorSwatch(color: UpColors.primary, name: 'Primary'),
        _ColorSwatch(color: UpColors.primaryLight, name: 'Primary Light'),
        _ColorSwatch(color: UpColors.primaryVariant, name: 'Primary Variant'),
        _ColorSwatch(color: UpColors.accentYellow, name: 'Accent Yellow'),
        _ColorSwatch(color: UpColors.accentYellowLight, name: 'Yellow Light'),
        _ColorSwatch(color: UpColors.accentOrange, name: 'Accent Orange'),
        _ColorSwatch(color: UpColors.accentOrangeLight, name: 'Orange Light'),
        _ColorSwatch(color: UpColors.accentBlue, name: 'Accent Blue'),
        _ColorSwatch(color: UpColors.accentBlueLight, name: 'Blue Light'),
        _ColorSwatch(color: UpColors.success, name: 'Success'),
        _ColorSwatch(color: UpColors.successLight, name: 'Success Light'),
        _ColorSwatch(color: UpColors.warning, name: 'Warning'),
        _ColorSwatch(color: UpColors.warningLight, name: 'Warning Light'),
        _ColorSwatch(color: UpColors.error, name: 'Error'),
        _ColorSwatch(color: UpColors.errorLight, name: 'Error Light'),
        _ColorSwatch(color: UpColors.like, name: 'Like'),
        _ColorSwatch(color: UpColors.share, name: 'Share'),
        _ColorSwatch(color: UpColors.bookmark, name: 'Bookmark'),
      ],
    );
  }

  Widget _buildTypographyExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Headline 1 - Main Title (with shadow)', style: UpTypography.headline1),
        const SizedBox(height: UpSpacing.xs),
        Text('Headline 2 - Section Title', style: UpTypography.headline2),
        const SizedBox(height: UpSpacing.xs),
        Text('Headline 3 - Subsection', style: UpTypography.headline3),
        const SizedBox(height: UpSpacing.xs),
        Text('Body Large - Important text', style: UpTypography.bodyLarge),
        const SizedBox(height: UpSpacing.xs),
        Text('Body - Regular content text', style: UpTypography.body),
        const SizedBox(height: UpSpacing.xs),
        Text('Body Small - Secondary information', style: UpTypography.bodySmall),
        const SizedBox(height: UpSpacing.xs),
        Text('Button - Action text', style: UpTypography.button),
        const SizedBox(height: UpSpacing.xs),
        Text('Label - Form labels', style: UpTypography.label),
        const SizedBox(height: UpSpacing.xs),
        Text('Caption - Small details', style: UpTypography.caption),
        const SizedBox(height: UpSpacing.xs),
        Text('OVERLINE - Category labels', style: UpTypography.overline),
      ],
    );
  }

  Widget _buildButtonExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Primary Buttons
        Text('Primary Buttons', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {},
                style: UpbetComponentStyles.primaryButton,
                child: const Text('Primary'),
              ),
            ),
            const SizedBox(width: UpSpacing.sm),
            Expanded(
              child: ElevatedButton(
                onPressed: () {},
                style: UpbetComponentStyles.primaryGradientButton,
                child: const Text('Gradient'),
              ),
            ),
          ],
        ),
        const SizedBox(height: UpSpacing.sm),

        // Large Primary Button
        Text('Large Primary Button (like "Bet Now")', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {},
            style: UpbetComponentStyles.largePrimaryButton,
            child: const Text('Bet Now'),
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Secondary Buttons
        Text('Secondary Buttons', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {},
                style: UpbetComponentStyles.secondaryButton,
                child: const Text('Secondary'),
              ),
            ),
            const SizedBox(width: UpSpacing.sm),
            Expanded(
              child: ElevatedButton(
                onPressed: () {},
                style: UpbetComponentStyles.tertiaryButton,
                child: const Text('Tertiary'),
              ),
            ),
          ],
        ),
        const SizedBox(height: UpSpacing.sm),

        // Icon Buttons
        Text('Icon Buttons', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Row(
          children: [
            ElevatedButton(
              onPressed: () {},
              style: UpbetComponentStyles.circularIconButton,
              child: const Icon(Icons.add),
            ),
            const SizedBox(width: UpSpacing.sm),
            ElevatedButton(
              onPressed: () {},
              style: UpbetComponentStyles.circularIconButtonSecondary,
              child: const Icon(Icons.favorite),
            ),
            const SizedBox(width: UpSpacing.sm),
            ElevatedButton(
              onPressed: () {},
              style: UpbetComponentStyles.circularIconButton,
              child: const Icon(Icons.share),
            ),
            const SizedBox(width: UpSpacing.sm),
            ElevatedButton(
              onPressed: () {},
              style: UpbetComponentStyles.floatingActionButton,
              child: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildToggleExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Toggle Buttons
        Text('Toggle Buttons (Daily/Weekly, Public/Private)', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Container(
          decoration: UpbetComponentStyles.toggleButtonGroupDecoration,
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: UpbetComponentStyles.toggleButtonSelected,
                  child: const Text('Daily'),
                ),
              ),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: UpbetComponentStyles.toggleButton,
                  child: const Text('Weekly'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Switches
        Text('Switches & Toggles', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Row(
          children: [
            Switch(
              value: true,
              onChanged: (value) {},
            ),
            const SizedBox(width: UpSpacing.md),
            Switch(
              value: false,
              onChanged: (value) {},
            ),
            const SizedBox(width: UpSpacing.md),
            Checkbox(
              value: true,
              onChanged: (value) {},
            ),
            const SizedBox(width: UpSpacing.sm),
            Text('Checkbox', style: UpTypography.bodySmall),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress Bars
        Text('Progress Indicators', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        const LinearProgressIndicator(value: 0.7),
        const SizedBox(height: UpSpacing.sm),
        const CircularProgressIndicator(),
        const SizedBox(height: UpSpacing.sm),

        // Streak Progress
        Text('Streak Progress Bar', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Container(
          height: 20,
          decoration: UpbetComponentStyles.streakProgressBarDecoration,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.7,
            child: Container(
              decoration: UpbetComponentStyles.streakProgressFillDecoration,
            ),
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Status Badges
        Text('Status Badges', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Wrap(
          spacing: UpSpacing.sm,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UpSpacing.sm, vertical: UpSpacing.xs),
              decoration: UpbetComponentStyles.statusBadgeActiveDecoration,
              child: Text('Active', style: UpTypography.caption.copyWith(color: UpColors.onPrimary)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UpSpacing.sm, vertical: UpSpacing.xs),
              decoration: UpbetComponentStyles.statusBadgePendingDecoration,
              child: Text('Pending', style: UpTypography.caption.copyWith(color: UpColors.onPrimary)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UpSpacing.sm, vertical: UpSpacing.xs),
              decoration: UpbetComponentStyles.statusBadgeCompletedDecoration,
              child: Text('Completed', style: UpTypography.caption.copyWith(color: UpColors.onPrimary)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UpSpacing.sm, vertical: UpSpacing.xs),
              decoration: UpbetComponentStyles.statusBadgeFailedDecoration,
              child: Text('Failed', style: UpTypography.caption.copyWith(color: UpColors.onPrimary)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSliderExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Slider
        Text('Check-in Slider', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Slider(
          value: 0.5,
          onChanged: (value) {},
        ),
        const SizedBox(height: UpSpacing.sm),

        // Interactive Elements
        Text('Interactive Elements', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Row(
          children: [
            Switch(
              value: true,
              onChanged: (value) {},
            ),
            const SizedBox(width: UpSpacing.md),
            Switch(
              value: false,
              onChanged: (value) {},
            ),
            const SizedBox(width: UpSpacing.md),
            Checkbox(
              value: true,
              onChanged: (value) {},
            ),
            const SizedBox(width: UpSpacing.sm),
            Text('Checkbox', style: UpTypography.bodySmall),
          ],
        ),
        const SizedBox(height: UpSpacing.sm),

        // Chips
        Text('Chips & Tags', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Wrap(
          spacing: UpSpacing.xs,
          children: [
            Chip(
              label: const Text('Fitness'),
              backgroundColor: UpColors.primary.withOpacity(0.1),
              labelStyle: UpTypography.label.copyWith(color: UpColors.primary),
            ),
            Chip(
              label: const Text('Health'),
              backgroundColor: UpColors.success.withOpacity(0.1),
              labelStyle: UpTypography.label.copyWith(color: UpColors.success),
            ),
            Chip(
              label: const Text('Learning'),
              backgroundColor: UpColors.warning.withOpacity(0.1),
              labelStyle: UpTypography.label.copyWith(color: UpColors.warning),
            ),
          ],
        ),
        const SizedBox(height: UpSpacing.sm),

        // Dropdown
        Text('Dropdown Selection', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        DropdownButtonFormField<String>(
          decoration: UpbetComponentStyles.inputDecoration.copyWith(
            hintText: 'Select category',
            contentPadding: const EdgeInsets.symmetric(horizontal: UpSpacing.sm),
          ),
          items: const [
            DropdownMenuItem(value: 'fitness', child: Text('Fitness')),
            DropdownMenuItem(value: 'health', child: Text('Health')),
            DropdownMenuItem(value: 'learning', child: Text('Learning')),
          ],
          onChanged: (value) {},
        ),
      ],
    );
  }

  Widget _buildInputExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Standard Input
        Text('Standard Input', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        TextField(
          decoration: UpbetComponentStyles.inputDecoration.copyWith(
            hintText: 'Enter your username',
            prefixIcon: const Icon(Icons.person, color: UpColors.onSurfaceSecondary),
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Search Input
        Text('Search Input', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        TextField(
          decoration: UpbetComponentStyles.searchInputDecoration.copyWith(
            hintText: 'Search challenges...',
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Input with Error
        Text('Input with Error', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        TextField(
          decoration: UpbetComponentStyles.inputDecoration.copyWith(
            hintText: 'Enter challenge title',
            prefixIcon: const Icon(Icons.edit, color: UpColors.onSurfaceSecondary),
            errorText: 'Title is required',
          ),
        ),
      ],
    );
  }

  Widget _buildInteractiveExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Toggles
        Text('Toggles & Switches', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Row(
          children: [
            Switch(
              value: true,
              onChanged: (value) {},
            ),
            const SizedBox(width: UpSpacing.md),
            Switch(
              value: false,
              onChanged: (value) {},
            ),
            const SizedBox(width: UpSpacing.md),
            Checkbox(
              value: true,
              onChanged: (value) {},
            ),
            const SizedBox(width: UpSpacing.sm),
            Text('Checkbox', style: UpTypography.bodySmall),
          ],
        ),
        const SizedBox(height: UpSpacing.sm),

        // Chips
        Text('Chips & Tags', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Wrap(
          spacing: UpSpacing.xs,
          children: [
            Chip(
              label: const Text('Fitness'),
              backgroundColor: UpColors.primary.withOpacity(0.1),
              labelStyle: UpTypography.label.copyWith(color: UpColors.primary),
            ),
            Chip(
              label: const Text('Health'),
              backgroundColor: UpColors.success.withOpacity(0.1),
              labelStyle: UpTypography.label.copyWith(color: UpColors.success),
            ),
            Chip(
              label: const Text('Learning'),
              backgroundColor: UpColors.warning.withOpacity(0.1),
              labelStyle: UpTypography.label.copyWith(color: UpColors.warning),
            ),
          ],
        ),
        const SizedBox(height: UpSpacing.sm),

        // Dropdown
        Text('Dropdown Selection', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        DropdownButtonFormField<String>(
          decoration: UpbetComponentStyles.inputDecoration.copyWith(
            hintText: 'Select category',
            contentPadding: const EdgeInsets.symmetric(horizontal: UpSpacing.sm),
          ),
          items: const [
            DropdownMenuItem(value: 'fitness', child: Text('Fitness')),
            DropdownMenuItem(value: 'health', child: Text('Health')),
            DropdownMenuItem(value: 'learning', child: Text('Learning')),
          ],
          onChanged: (value) {},
        ),
      ],
    );
  }

  Widget _buildCalendarExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Calendar Day States', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: UpbetComponentStyles.calendarDayDecoration,
              child: Center(child: Text('1', style: UpTypography.caption)),
            ),
            const SizedBox(width: UpSpacing.sm),
            Container(
              width: 40,
              height: 40,
              decoration: UpbetComponentStyles.calendarDayCheckedInDecoration,
              child: Center(child: Text('2', style: UpTypography.caption.copyWith(color: UpColors.onPrimary))),
            ),
            const SizedBox(width: UpSpacing.sm),
            Container(
              width: 40,
              height: 40,
              decoration: UpbetComponentStyles.calendarDayMissedDecoration,
              child: Center(child: Text('3', style: UpTypography.caption.copyWith(color: UpColors.onPrimary))),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildListExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('List Items', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: UpbetComponentStyles.listItemDecoration,
          child: Row(
            children: [
              Icon(Icons.fitness_center, color: UpColors.primary),
              const SizedBox(width: UpSpacing.sm),
              Expanded(child: Text('Fitness Challenge', style: UpTypography.body)),
              Icon(Icons.arrow_forward_ios, color: UpColors.onSurfaceSecondary, size: 16),
            ],
          ),
        ),
        const SizedBox(height: UpSpacing.sm),
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: UpbetComponentStyles.listItemSelectedDecoration,
          child: Row(
            children: [
              Icon(Icons.health_and_safety, color: UpColors.primary),
              const SizedBox(width: UpSpacing.sm),
              Expanded(child: Text('Health Challenge (Selected)', style: UpTypography.body)),
              Icon(Icons.check, color: UpColors.primary, size: 16),
            ],
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        Text('Accordion Components', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Container(
          decoration: UpbetComponentStyles.accordionHeaderDecoration,
          child: ExpansionTile(
            title: Text('Challenge Details', style: UpTypography.label),
            children: [
              Container(
                padding: const EdgeInsets.all(UpSpacing.sm),
                decoration: UpbetComponentStyles.accordionContentDecoration,
                child: Text('This is the accordion content area showing additional information about the challenge.', 
                  style: UpTypography.bodySmall),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('User Avatars', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: UpbetComponentStyles.userAvatarDecoration,
              child: const Icon(Icons.person, size: 30, color: UpColors.primary),
            ),
            const SizedBox(width: UpSpacing.sm),
            Container(
              width: 60,
              height: 60,
              decoration: UpbetComponentStyles.userAvatarDecoration,
              child: const Icon(Icons.person, size: 30, color: UpColors.primary),
            ),
            const SizedBox(width: UpSpacing.sm),
            Container(
              width: 60,
              height: 60,
              decoration: UpbetComponentStyles.userAvatarDecoration,
              child: const Icon(Icons.person, size: 30, color: UpColors.primary),
            ),
          ],
        ),
        const SizedBox(height: UpSpacing.sm),

        Text('Karma Badges', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: UpbetComponentStyles.karmaBadgeDecoration,
              child: Center(child: Text('42', style: UpTypography.caption.copyWith(color: UpColors.onSurface))),
            ),
            const SizedBox(width: UpSpacing.sm),
            Container(
              width: 40,
              height: 40,
              decoration: UpbetComponentStyles.karmaBadgeDecoration,
              child: Center(child: Text('128', style: UpTypography.caption.copyWith(color: UpColors.onSurface))),
            ),
            const SizedBox(width: UpSpacing.sm),
            Container(
              width: 40,
              height: 40,
              decoration: UpbetComponentStyles.karmaBadgeDecoration,
              child: Center(child: Text('999', style: UpTypography.caption.copyWith(color: UpColors.onSurface))),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotificationExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Notification Items', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: UpbetComponentStyles.notificationItemDecoration,
          child: Row(
            children: [
              Icon(Icons.notifications, color: UpColors.primary),
              const SizedBox(width: UpSpacing.sm),
              Expanded(child: Text('New bet placed on your challenge!', style: UpTypography.body)),
              const SizedBox(width: UpSpacing.sm),
              Text('2m', style: UpTypography.caption),
            ],
          ),
        ),
        const SizedBox(height: UpSpacing.sm),
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: UpbetComponentStyles.notificationItemUnreadDecoration,
          child: Row(
            children: [
              Icon(Icons.favorite, color: UpColors.primary),
              const SizedBox(width: UpSpacing.sm),
              Expanded(child: Text('Someone added a reward to your bet!', style: UpTypography.body)),
              const SizedBox(width: UpSpacing.sm),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: UpColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Search & Filter Components', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Container(
          decoration: UpbetComponentStyles.searchBarDecoration,
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search challenges...',
              prefixIcon: Icon(Icons.search, color: UpColors.onSurfaceSecondary),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: UpSpacing.md, vertical: UpSpacing.sm),
            ),
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        Text('Filter Chips', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Wrap(
          spacing: UpSpacing.sm,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UpSpacing.md, vertical: UpSpacing.xs),
              decoration: UpbetComponentStyles.filterChipActiveDecoration,
              child: Text('All', style: UpTypography.caption.copyWith(color: UpColors.onPrimary)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UpSpacing.md, vertical: UpSpacing.xs),
              decoration: UpbetComponentStyles.filterChipInactiveDecoration,
              child: Text('Fitness', style: UpTypography.caption),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UpSpacing.md, vertical: UpSpacing.xs),
              decoration: UpbetComponentStyles.filterChipInactiveDecoration,
              child: Text('Health', style: UpTypography.caption),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UpSpacing.md, vertical: UpSpacing.xs),
              decoration: UpbetComponentStyles.filterChipInactiveDecoration,
              child: Text('Learning', style: UpTypography.caption),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Form Components', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Container(
          padding: const EdgeInsets.all(UpSpacing.md),
          decoration: UpbetComponentStyles.formSectionDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Challenge Details', style: UpTypography.headline4),
              const SizedBox(height: UpSpacing.sm),
              TextField(
                decoration: UpbetComponentStyles.inputDecoration.copyWith(
                  hintText: 'Challenge title',
                  labelText: 'Title',
                ),
              ),
              const SizedBox(height: UpSpacing.sm),
              TextField(
                decoration: UpbetComponentStyles.inputDecoration.copyWith(
                  hintText: 'Challenge description',
                  labelText: 'Description',
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        Text('Form Field States', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        TextField(
          decoration: UpbetComponentStyles.inputDecoration.copyWith(
            hintText: 'Focused field',
            labelText: 'Focused',
          ),
        ),
        const SizedBox(height: UpSpacing.sm),
        TextField(
          decoration: UpbetComponentStyles.inputDecoration.copyWith(
            hintText: 'Error field',
            labelText: 'Error',
            errorText: 'This field has an error',
          ),
        ),
      ],
    );
  }

  Widget _buildSpacingExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('8-Point Grid System', style: UpTypography.bodySmall),
        const SizedBox(height: UpSpacing.sm),
        
        // Spacing visualization
        Container(
          height: UpSpacing.xxs,
          decoration: BoxDecoration(
            gradient: UpColors.accentGradient,
            borderRadius: const BorderRadius.all(UpRadius.small),
          ),
          child: Center(child: Text('xxs: ${UpSpacing.xxs}px', style: UpTypography.caption)),
        ),
        const SizedBox(height: UpSpacing.xxs),
        
        Container(
          height: UpSpacing.xs,
          decoration: BoxDecoration(
            gradient: UpColors.accentGradient,
            borderRadius: const BorderRadius.all(UpRadius.small),
          ),
          child: Center(child: Text('xs: ${UpSpacing.xs}px', style: UpTypography.caption)),
        ),
        const SizedBox(height: UpSpacing.xs),
        
        Container(
          height: UpSpacing.sm,
          decoration: BoxDecoration(
            gradient: UpColors.buttonGradient,
            borderRadius: const BorderRadius.all(UpRadius.small),
          ),
          child: Center(child: Text('sm: ${UpSpacing.sm}px', style: UpTypography.caption)),
        ),
        const SizedBox(height: UpSpacing.sm),
        
        Container(
          height: UpSpacing.md,
          decoration: BoxDecoration(
            gradient: UpColors.accentGradient,
            borderRadius: const BorderRadius.all(UpRadius.small),
          ),
          child: Center(child: Text('md: ${UpSpacing.md}px', style: UpTypography.caption)),
        ),
        const SizedBox(height: UpSpacing.md),
        
        Container(
          height: UpSpacing.lg,
          decoration: BoxDecoration(
            gradient: UpColors.buttonGradient,
            borderRadius: const BorderRadius.all(UpRadius.small),
          ),
          child: Center(child: Text('lg: ${UpSpacing.lg}px', style: UpTypography.caption)),
        ),
      ],
    );
  }

  Widget _buildComponentStyleExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card Styles
        Text('Card Styles', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: UpbetComponentStyles.cardDecoration,
          child: Text('Standard Card', style: UpTypography.body),
        ),
        const SizedBox(height: UpSpacing.sm),
        
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: UpbetComponentStyles.elevatedCardDecoration,
          child: Text('Elevated Card', style: UpTypography.body),
        ),
        const SizedBox(height: UpSpacing.sm),
        
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: UpbetComponentStyles.gradientCardDecoration,
          child: Text('Gradient Card', style: UpTypography.body),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Progress Indicators
        Text('Progress Indicators', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        const LinearProgressIndicator(value: 0.7),
        const SizedBox(height: UpSpacing.sm),
        const CircularProgressIndicator(),
      ],
    );
  }

  Widget _buildModernEffectsExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Glass Effect
        Text('Glass Effect (Modern)', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: UpbetComponentStyles.glassCardDecoration,
          child: Text('Glass Card', style: UpTypography.body),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Floating Card
        Text('Floating Card (Elevated)', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: UpbetComponentStyles.floatingCardDecoration,
          child: Text('Floating Card', style: UpTypography.body),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Gradient Container
        Text('Gradient Container', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: const BoxDecoration(
            gradient: UpColors.accentGradient,
            borderRadius: BorderRadius.all(UpRadius.medium),
          ),
          child: Text(
            'Gradient Background',
            style: UpTypography.body.copyWith(color: UpColors.onSurface),
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Enhanced Shadows
        Text('Enhanced Shadows', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(UpSpacing.sm),
                decoration: BoxDecoration(
                  color: UpColors.surface,
                  borderRadius: const BorderRadius.all(UpRadius.medium),
                  boxShadow: UpShadows.small,
                ),
                child: Text('Small Shadow', style: UpTypography.bodySmall),
              ),
            ),
            const SizedBox(width: UpSpacing.sm),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(UpSpacing.sm),
                decoration: BoxDecoration(
                  color: UpColors.surface,
                  borderRadius: const BorderRadius.all(UpRadius.medium),
                  boxShadow: UpShadows.elevated,
                ),
                child: Text('Elevated Shadow', style: UpTypography.bodySmall),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildThemeExamples() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Theme Integration', style: UpTypography.label.copyWith(color: UpColors.primary)),
        const SizedBox(height: UpSpacing.xs),
        
        // App Bar
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: UpbetComponentStyles.appBarTheme.backgroundColor != null 
            ? BoxDecoration(color: UpbetComponentStyles.appBarTheme.backgroundColor)
            : null,
          child: Row(
            children: [
              Icon(Icons.arrow_back, color: UpColors.onPrimary),
              const SizedBox(width: UpSpacing.sm),
              Text('App Bar Example', style: UpTypography.headline4.copyWith(color: UpColors.onPrimary)),
            ],
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Bottom Navigation
        Container(
          padding: const EdgeInsets.all(UpSpacing.sm),
          decoration: BoxDecoration(
            color: UpColors.surface,
            boxShadow: UpShadows.medium,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Icon(Icons.home, color: UpColors.primary),
              Icon(Icons.fitness_center, color: UpColors.onSurfaceSecondary),
              Icon(Icons.person, color: UpColors.onSurfaceSecondary),
            ],
          ),
        ),
        const SizedBox(height: UpSpacing.sm),

        // Floating Action Button
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: UpColors.primary,
              shape: BoxShape.circle,
              boxShadow: UpShadows.large,
            ),
            child: const Icon(Icons.add, color: UpColors.onPrimary, size: 24),
          ),
        ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  final Color color;
  final String name;

  const _ColorSwatch({
    required this.color,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.all(UpRadius.medium),
            border: Border.all(color: UpColors.onSurface.withOpacity(0.1)),
            boxShadow: UpShadows.small,
          ),
        ),
        const SizedBox(height: UpSpacing.xxs),
        Text(
          name, 
          style: UpTypography.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}