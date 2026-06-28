
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/expense_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          const _SectionHeader(title: 'Uygulama Hakkında'),
          _SettingsTile(
            icon: Icons.info_outline,
            title: 'Versiyon',
            subtitle: '1.0.0',
          ),
          _SettingsTile(
            icon: Icons.school_outlined,
            title: 'Proje',
            subtitle: 'EFC304 Flutter Final Projesi',
          ),
          const Divider(),
          const _SectionHeader(title: 'Veri'),
          _SettingsTile(
            icon: Icons.delete_outline,
            title: 'Tüm Harcamaları Sil',
            subtitle: 'Bu işlem geri alınamaz',
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Emin misiniz?'),
                  content: const Text(
                      'Tüm harcama verileri silinecek. Bu işlem geri alınamaz.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('İptal')),
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Sil',
                            style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Tüm harcamalar silindi')),
                );
                context.read<ExpenseProvider>().loadData();
              }
            },
            trailing:
                const Icon(Icons.chevron_right, color: Colors.red),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.grey,
              letterSpacing: 1,
            ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
