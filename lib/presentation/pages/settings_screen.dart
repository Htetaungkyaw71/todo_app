import 'package:todo_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/native_platform_service.dart';
import '../../core/theme/app_theme.dart';
import '../bloc/settings/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(28, 18, 28, 32),
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back, size: 28),
                      ),
                    ),
                    Text(
                      l10n.settings,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 42),
                _SectionLabel(l10n.language),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.8),
                    ),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Expanded(
                        child: _LanguageChoiceButton(
                          label: l10n.english,
                          selected: state.languageCode == 'en',
                          onTap: () =>
                              context.read<SettingsCubit>().setLanguage('en'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _LanguageChoiceButton(
                          label: l10n.myanmar,
                          selected: state.languageCode == 'my',
                          onTap: () =>
                              context.read<SettingsCubit>().setLanguage('my'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                _SettingsSwitch(
                  label: l10n.notifications,
                  value: state.notificationsEnabled,
                  onChanged: (enabled) => context
                      .read<SettingsCubit>()
                      .setNotificationsEnabled(enabled),
                ),
                const SizedBox(height: 20),
                _SettingsSwitch(
                  label: l10n.darkMode,
                  value: state.useDarkMode,
                  onChanged: (enabled) =>
                      context.read<SettingsCubit>().setDarkMode(enabled),
                ),
                const SizedBox(height: 36),
                _SectionLabel(l10n.themePalette),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 18,
                  runSpacing: 14,
                  children: AppPalette.values.map((palette) {
                    final selected = state.palette == palette;
                    return Tooltip(
                      message: palette.name,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () =>
                            context.read<SettingsCubit>().setPalette(palette),
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: palette.seed,
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(
                                    color: colorScheme.onSurface,
                                    width: 4,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 36),
                FilledButton.icon(
                  onPressed: () =>
                      NativePlatformService.shareText(l10n.shareAppMessage),
                  icon: const Icon(Icons.ios_share),
                  label: Text(l10n.shareApp),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
    );
  }
}

class _SettingsSwitch extends StatelessWidget {
  const _SettingsSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        Transform.scale(
          scale: 0.95,
          child: Switch.adaptive(value: value, onChanged: onChanged),
        ),
      ],
    );
  }
}

class _LanguageChoiceButton extends StatelessWidget {
  const _LanguageChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? colorScheme.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(24)),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
