import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/blocklist_service.dart';
import '../services/vpn_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final blocklist = context.watch<BlocklistService>();
    final vpn = context.watch<VpnService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            context,
            title: 'Blocklist Sources',
            children: [
              SwitchListTile(
                title: const Text('EasyList'),
                subtitle: const Text('Standard ad blocking rules'),
                value: blocklist.easyListEnabled,
                onChanged: (v) => blocklist.setEasyListEnabled(v),
              ),
              SwitchListTile(
                title: const Text('EasyPrivacy'),
                subtitle: const Text('Tracking protection rules'),
                value: blocklist.easyPrivacyEnabled,
                onChanged: (v) => blocklist.setEasyPrivacyEnabled(v),
              ),
              SwitchListTile(
                title: const Text('NoCoin'),
                subtitle: const Text('Cryptocurrency mining blockers'),
                value: blocklist.noCoinEnabled,
                onChanged: (v) => blocklist.setNoCoinEnabled(v),
              ),
              SwitchListTile(
                title: const Text('YouTube Ads'),
                subtitle: const Text('Block YouTube ad domains'),
                value: blocklist.youtubeAdsEnabled,
                onChanged: (v) => blocklist.setYoutubeAdsEnabled(v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'Actions',
            children: [
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text('Update Blocklists'),
                subtitle: Text('Last updated: ${_formatLastUpdated(blocklist.lastUpdated)}'),
                trailing: blocklist.isUpdating
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                onTap: blocklist.isUpdating ? null : () => blocklist.updateLists(),
              ),
              ListTile(
                leading: const Icon(Icons.delete_sweep),
                title: const Text('Clear Statistics'),
                onTap: () {
                  vpn.clearStats();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Statistics cleared')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Add Custom Domain'),
                subtitle: const Text('Manually add a domain to block'),
                onTap: () => _showAddDomainDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'About',
            children: [
              const ListTile(
                leading: Icon(Icons.info),
                title: Text('Version'),
                subtitle: Text('1.0.0'),
              ),
              ListTile(
                leading: const Icon(Icons.code),
                title: const Text('Open Source'),
                subtitle: const Text('Built with Flutter & Kotlin'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _formatLastUpdated(DateTime? dt) {
    if (dt == null) return 'Never';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _showAddDomainDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Domain'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'example.com',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final domain = controller.text.trim();
              if (domain.isNotEmpty) {
                context.read<BlocklistService>().addCustomDomain(domain);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
