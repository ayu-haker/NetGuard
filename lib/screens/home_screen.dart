import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/vpn_service.dart';
import '../services/blocklist_service.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _statsTimer;

  @override
  void initState() {
    super.initState();
    _statsTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      context.read<VpnService>().refreshStats();
    });
  }

  @override
  void dispose() {
    _statsTimer?.cancel();
    super.dispose();
  }

  Future<void> _toggleVpn() async {
    final vpn = context.read<VpnService>();

    if (vpn.isRunning) {
      await vpn.stop();
    } else {
      final status = await Permission.ignoreBatteryOptimizations.status;
      if (!status.isGranted) {
        await Permission.ignoreBatteryOptimizations.request();
      }

      await vpn.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vpn = context.watch<VpnService>();
    final blocklist = context.watch<BlocklistService>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('NetGuard'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatusCard(context, vpn),
          const SizedBox(height: 16),
          _buildStatsRow(vpn),
          const SizedBox(height: 16),
          StatCard(
            title: 'Blocked Domains',
            value: '${blocklist.blockedCount}',
            icon: Icons.block,
            color: Colors.red,
          ),
          const SizedBox(height: 8),
          StatCard(
            title: 'Active Rules',
            value: '${blocklist.rules.length}',
            icon: Icons.rule,
            color: Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, VpnService vpn) {
    final theme = Theme.of(context);
    final isRunning = vpn.isRunning;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              isRunning ? Icons.shield : Icons.shield_outlined,
              size: 72,
              color: isRunning ? Colors.green : Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              isRunning ? 'Protected' : 'Not Protected',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: isRunning ? Colors.green : Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isRunning
                  ? 'Ads are being blocked across all apps'
                  : 'Tap to start blocking ads',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: _toggleVpn,
              icon: Icon(
                isRunning ? Icons.stop : Icons.play_arrow,
                color: isRunning ? Colors.red : Colors.green,
              ),
              label: Text(isRunning ? 'Stop Protection' : 'Start Protection'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(VpnService vpn) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'Blocked',
            value: '${vpn.blocked}',
            icon: Icons.close,
            color: Colors.red,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            title: 'Allowed',
            value: '${vpn.allowed}',
            icon: Icons.check_circle,
            color: Colors.green,
          ),
        ),
      ],
    );
  }
}
