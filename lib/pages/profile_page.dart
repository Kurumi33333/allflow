import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class ProfilePage extends StatelessWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          const Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, size: 40, color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text('校园先行者', style: theme.textTheme.titleLarge)),
          const SizedBox(height: 4),
          Center(
            child: Text('2024级 计算机科学与技术', style: theme.textTheme.bodySmall),
          ),
          const SizedBox(height: 32),
          _buildMenuSection(context, '空间与协作', [
            _buildMenuItem(
              context,
              Icons.groups_outlined,
              '我的班级/小组',
              '查看已加入的协同空间',
              () {},
            ),
            _buildMenuItem(
              context,
              Icons.add_home_work_outlined,
              '创建或加入空间',
              '使用邀请码加入班级',
              () {},
            ),
          ]),
          _buildMenuSection(context, '工具', [
            _buildMenuItem(
              context,
              Icons.calendar_today_outlined,
              '日历视图',
              '按月/周查看任务分布',
              () {},
            ),
            _buildMenuItem(
              context,
              Icons.book_outlined,
              '课程与分类管理',
              '自定义你的任务分类',
              () {},
            ),
          ]),
          _buildMenuSection(context, '其他', [
            _buildMenuItem(
              context,
              Icons.help_outline,
              '帮助与反馈',
              '常见问题及建议',
              () {},
            ),
            _buildMenuItem(
              context,
              Icons.info_outline,
              '关于 CampusTodo',
              '版本 v2.0',
              () {},
            ),
          ]),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('退出登录'),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildMenuSection(
    BuildContext context,
    String title,
    List<Widget> items,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        ...items,
      ],
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    void Function() onTap,
  ) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, size: 24, color: theme.colorScheme.onSurfaceVariant),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
      onTap: onTap,
    );
  }
}
