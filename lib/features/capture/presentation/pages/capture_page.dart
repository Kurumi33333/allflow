import 'package:flutter/material.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';

class CapturePage extends StatefulWidget {
  const CapturePage({super.key});

  @override
  State<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends State<CapturePage> {
  static const _options = [
    _CaptureOption(
      icon: Icons.assignment_outlined,
      iconColor: Color(0xFF6750A4),
      bgColor: Color(0xFFF0EFFF),
      title: 'Paste Text',
      subtitle: 'AI extracts tasks from QQ, WeChat, or Web',
    ),
    _CaptureOption(
      icon: Icons.mic_none_outlined,
      iconColor: Color(0xFF5D5FEF),
      bgColor: Color(0xFFF1FBFF),
      title: 'Voice Input',
      subtitle: 'Quickly dictate a task',
    ),
    _CaptureOption(
      icon: Icons.edit_outlined,
      iconColor: Colors.black87,
      bgColor: Color(0xFFFAFAFA),
      title: 'Manual Entry',
      subtitle: 'Fill in the details yourself',
    ),
  ];

  static const _quickTags = ['Exam', 'Assignment', 'Meeting'];

  final TextEditingController _quickAddController = TextEditingController();
  String? _selectedTag;

  @override
  void dispose() {
    _quickAddController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.close, color: theme.colorScheme.onSurface),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Text(
                    'Capture Task',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'How would you like to add it?',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 16),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: _SquareOption(
                          icon: Icons.camera_alt_outlined,
                          iconColor: const Color(0xFFFF5D5D),
                          bgColor: const Color(0xFFFFE8E8),
                          title: 'Photo',
                          onTap: () => _startMockCapture('Mock OCR flow started', 'Photo OCR generated drafts'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _SquareOption(
                          icon: Icons.image_outlined,
                          iconColor: const Color(0xFF5D5FEF),
                          bgColor: const Color(0xFFF0EFFF),
                          title: 'Gallery',
                          onTap: () => _startMockCapture('Mock OCR flow started', 'Gallery OCR generated drafts'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ..._options.map(
                    (opt) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _FullWidthOption(
                        icon: opt.icon,
                        iconColor: opt.iconColor,
                        bgColor: opt.bgColor,
                        title: opt.title,
                        subtitle: opt.subtitle,
                        onTap: () => _handleOptionTap(context, opt.title),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPrivacyBanner(context),
                ],
              ),
            ),
          ),
          _buildQuickAddSection(context),
        ],
      ),
    );
  }

  void _startMockCapture(String snackBarText, String logLabel) {
    debugPrint(logLabel);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(snackBarText)),
    );
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ReviewDraftsPage()),
    );
  }

  void _handleOptionTap(BuildContext context, String title) {
    switch (title) {
      case 'Paste Text':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ReviewDraftsPage()),
        );
        break;
      case 'Voice Input':
        _startMockCapture('Mock voice flow started', 'Mock voice input generated draft');
        break;
      case 'Manual Entry':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EditTaskPage()),
        );
        break;
    }
  }

  Widget _buildPrivacyBanner(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your input is processed by AI to identify deadlines and titles. No personal data is stored without your confirmation.',
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddSection(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.bolt, color: Colors.grey, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _quickAddController,
                  decoration: InputDecoration(
                    hintText: 'Quick add: \'Math homework due to...',
                    hintStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 14),
                    border: InputBorder.none,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.arrow_upward, color: theme.colorScheme.onPrimary),
                  onPressed: () {
                    final text = _quickAddController.text.trim();
                    if (text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a task first.')),
                      );
                      return;
                    }
                    debugPrint('Quick add tag: ${_selectedTag ?? 'none'}');
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const EditTaskPage()),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _quickTags.map((tag) {
                final isSelected = _selectedTag == tag;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _TagChip(
                    label: tag,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedTag = isSelected ? null : tag),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptureOption {
  const _CaptureOption({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String subtitle;
}

class _FullWidthOption extends StatelessWidget {
  const _FullWidthOption({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _SquareOption extends StatelessWidget {
  const _SquareOption({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
