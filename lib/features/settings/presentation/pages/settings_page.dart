import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final GlobalKey<FormState> _profileSheetFormKey = GlobalKey<FormState>();
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _reminderInputController = TextEditingController();
  final TextEditingController _reminderFilterController = TextEditingController();

  bool _themeExpanded = true;
  bool _remindersExpanded = true;
  bool _privacyExpanded = true;
  bool _profileExpanded = true;
  bool _remindersDescending = false;
  bool _isSaving = false;
  String _reminderFilter = '';

  @override
  void dispose() {
    _displayNameController.dispose();
    _emailController.dispose();
    _reminderInputController.dispose();
    _reminderFilterController.dispose();
    super.dispose();
  }

  Future<void> _runSaving(Future<void> Function() action) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await action();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _syncProfileControllers(SettingsState state) {
    final nameText = _displayNameController.text;
    final emailText = _emailController.text;
    if (nameText != state.displayName) {
      _displayNameController.value = TextEditingValue(
        text: state.displayName,
        selection: TextSelection.collapsed(offset: state.displayName.length),
      );
    }
    if (emailText != state.email) {
      _emailController.value = TextEditingValue(
        text: state.email,
        selection: TextSelection.collapsed(offset: state.email.length),
      );
    }
  }

  void _showMessage(String title, String message) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonClose),
          ),
        ],
      ),
    );
  }

  String _initials(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'AR';
    return trimmed.length >= 2 ? trimmed.substring(0, 2) : trimmed;
  }

  Future<void> _openProfileEditor(SettingsState state) async {
    final l10n = context.l10n;
    _displayNameController.text = state.displayName;
    _emailController.text = state.email;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 20, 24, bottomInset + 24),
          child: Form(
            key: _profileSheetFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsDialogEditProfileTitle,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _displayNameController,
                  decoration: InputDecoration(
                    labelText: l10n.registerNameLabel,
                    hintText: l10n.registerNameHint,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.registerNameRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.registerEmailLabel,
                    hintText: l10n.registerEmailHint,
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) {
                      return l10n.registerEmailRequired;
                    }
                    if (!text.contains('@')) {
                      return l10n.registerEmailInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSaving ? null : () => Navigator.of(sheetContext).pop(),
                        child: Text(l10n.commonCancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSaving
                            ? null
                            : () async {
                                if (!(_profileSheetFormKey.currentState?.validate() ?? false)) {
                                  return;
                                }
                                final name = _displayNameController.text.trim();
                                final email = _emailController.text.trim();
                                Navigator.of(sheetContext).pop();
                                await _runSaving(() => ref
                                    .read(settingsProvider.notifier)
                                    .setProfile(displayName: name, email: email));
                              },
                        child: Text(l10n.commonSave),
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: _isSaving
                      ? null
                      : () async {
                          Navigator.of(sheetContext).pop();
                          await _runSaving(() => ref.read(settingsProvider.notifier).resetProfile());
                        },
                  child: const Text('重置资料'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickSummaryTime() async {
    final current = ref.read(settingsProvider).dailySummaryTime;
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked == null) return;
    await _runSaving(() => ref.read(settingsProvider.notifier).setDailySummaryTime(picked));
  }

  Future<void> _addReminder() async {
    final value = int.tryParse(_reminderInputController.text.trim());
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入有效的提醒分钟数')),
      );
      return;
    }
    final current = ref.read(settingsProvider).reminderLeadMinutes;
    final updated = <int>{...current, value}.toList()..sort();
    _reminderInputController.clear();
    await _runSaving(() => ref.read(settingsProvider.notifier).setReminderLeadMinutes(updated));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final state = ref.watch(settingsProvider);
    _syncProfileControllers(state);

    final query = _reminderFilter.trim().toLowerCase();
    final reminders = state.reminderLeadMinutes.where((value) {
      final label = formatReminderLead(value).toLowerCase();
      return query.isEmpty || label.contains(query) || value.toString().contains(query);
    }).toList()
      ..sort((a, b) => _remindersDescending ? b.compareTo(a) : a.compareTo(b));

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.settingsTitle,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isSaving
                ? null
                : () => _runSaving(() => ref.read(settingsProvider.notifier).resetAll()),
          ),
          IconButton(
            icon: Icon(Icons.close, color: theme.colorScheme.onSurface),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              const SizedBox(height: 12),
              _buildProfileCard(theme, state),
              const SizedBox(height: 24),
              _buildSectionHeader(theme, l10n.settingsPreferences),
              _buildExpandableTile(
                theme,
                icon: Icons.palette_outlined,
                title: l10n.settingsAppTheme,
                subtitle: state.themeLabel,
                expanded: _themeExpanded,
                onToggle: () => setState(() => _themeExpanded = !_themeExpanded),
                trailing: TextButton(
                  onPressed: _isSaving
                      ? null
                      : () => _runSaving(() => ref.read(settingsProvider.notifier).resetThemeMode()),
                  child: Text(
                    l10n.settingsChange,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final mode in ThemeMode.values)
                      ChoiceChip(
                        label: Text(
                          switch (mode) {
                            ThemeMode.system => l10n.settingsFollowSystem,
                            ThemeMode.light => '浅色模式',
                            ThemeMode.dark => '深色模式',
                          },
                        ),
                        selected: state.themeMode == mode,
                        onSelected: _isSaving
                            ? null
                            : (_) => _runSaving(() => ref.read(settingsProvider.notifier).setThemeMode(mode)),
                      ),
                  ],
                ),
              ),
              _buildExpandableTile(
                theme,
                icon: Icons.notifications_none_outlined,
                title: l10n.settingsDefaultReminders,
                subtitle: state.reminderSummary,
                expanded: _remindersExpanded,
                onToggle: () => setState(() => _remindersExpanded = !_remindersExpanded),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _reminderFilterController,
                            onChanged: (value) => setState(() => _reminderFilter = value),
                            decoration: const InputDecoration(
                              labelText: '筛选提醒',
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          tooltip: _remindersDescending ? '升序' : '降序',
                          onPressed: () => setState(() => _remindersDescending = !_remindersDescending),
                          icon: Icon(_remindersDescending ? Icons.south : Icons.north),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (reminders.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '没有匹配项，当前列表为空时可继续添加默认提醒。',
                          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: reminders
                            .map(
                              (value) => InputChip(
                                label: Text(formatReminderLead(value)),
                                onDeleted: _isSaving
                                    ? null
                                    : () async {
                                        final updated = List<int>.from(state.reminderLeadMinutes)..remove(value);
                                        await _runSaving(() => ref.read(settingsProvider.notifier).setReminderLeadMinutes(updated));
                                      },
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _reminderInputController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: '新增提醒(分钟)',
                              hintText: '例如 30',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _isSaving ? null : _addReminder,
                          child: const Text('添加'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isSaving ? null : _pickSummaryTime,
                            icon: const Icon(Icons.schedule),
                            label: Text('摘要时间 ${state.dailySummaryTimeLabel}'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isSaving
                                ? null
                                : () => _runSaving(() => ref.read(settingsProvider.notifier).resetReminders()),
                            icon: const Icon(Icons.restart_alt),
                            label: const Text('重置提醒'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsDailySummary),
                subtitle: Text(state.dailySummaryTimeLabel),
                value: state.dailySummaryEnabled,
                onChanged: _isSaving
                    ? null
                    : (value) => _runSaving(() => ref.read(settingsProvider.notifier).setDailySummaryEnabled(value)),
              ),
              const SizedBox(height: 12),
              _buildExpandableTile(
                theme,
                icon: Icons.history_outlined,
                title: l10n.settingsAiPrivacy,
                subtitle: l10n.settingsAiParsingPrivacyHint,
                expanded: _privacyExpanded,
                onToggle: () => setState(() => _privacyExpanded = !_privacyExpanded),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.settingsSaveSourceText),
                      subtitle: Text(l10n.settingsSaveSourceTextHint),
                      value: state.saveSourceText,
                      onChanged: _isSaving
                          ? null
                          : (value) => _runSaving(() => ref.read(settingsProvider.notifier).setSaveSourceText(value)),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.psychology_outlined),
                      title: Text(l10n.settingsAiParsingPrivacy),
                      subtitle: Text(l10n.settingsAiParsingPrivacyHint),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showMessage(
                        l10n.settingsDialogPrivacyTitle,
                        l10n.settingsDialogPrivacyMessage,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildExpandableTile(
                theme,
                icon: Icons.person_outline,
                title: l10n.settingsEditProfile,
                subtitle: state.displayName,
                expanded: _profileExpanded,
                onToggle: () => setState(() => _profileExpanded = !_profileExpanded),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Form(
                      key: _profileSheetFormKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _displayNameController,
                            decoration: InputDecoration(labelText: l10n.registerNameLabel),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.registerNameRequired;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(labelText: l10n.registerEmailLabel),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isEmpty) {
                                return l10n.registerEmailRequired;
                              }
                              if (!text.contains('@')) {
                                return l10n.registerEmailInvalid;
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isSaving
                                ? null
                                : () => _runSaving(() => ref.read(settingsProvider.notifier).resetProfile()),
                            child: Text(l10n.commonShow),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isSaving
                                ? null
                                : () async {
                                    if (!(_profileSheetFormKey.currentState?.validate() ?? false)) {
                                      return;
                                    }
                                    await _runSaving(() => ref.read(settingsProvider.notifier).setProfile(
                                          displayName: _displayNameController.text.trim(),
                                          email: _emailController.text.trim(),
                                        ));
                                  },
                            child: Text(l10n.commonSave),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '保存后会同步到当前账号资料与本地缓存',
                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(theme, l10n.settingsSpaces),
              _buildInfoCard(
                theme,
                title: '空间与协作联动',
                subtitle: '默认提醒、AI 隐私和资料修改会影响空间协作、任务捕获与账号展示。',
              ),
              const SizedBox(height: 40),
            ],
          ),
          if (_isSaving)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.03),
                  alignment: Alignment.topCenter,
                  child: const LinearProgressIndicator(minHeight: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(ThemeData theme, SettingsState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              _initials(state.displayName).toUpperCase(),
              style: TextStyle(
                color: theme.colorScheme.onPrimary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.displayName,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  state.email,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _isSaving ? null : () => _openProfileEditor(state),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.edit, size: 18, color: theme.colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: TextStyle(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontSize: 13,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildInfoCard(ThemeData theme, {required String title, required String subtitle}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _buildExpandableTile(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool expanded,
    required VoidCallback onToggle,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            child: Row(
              children: [
                Icon(icon, color: theme.colorScheme.onSurfaceVariant, size: 24),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) trailing,
                Icon(
                  expanded ? Icons.expand_less : Icons.chevron_right,
                  color: theme.colorScheme.onSurface,
                  size: 20,
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(left: 44, top: 16),
              child: child,
            ),
            crossFadeState:
                expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
          ),
        ],
      ),
    );
  }
}

