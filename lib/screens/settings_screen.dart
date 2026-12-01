import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/game_controller.dart';
import '../services/billing_service.dart';
import '../theme/app_theme.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final GameController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _billingBusy = false;

  Future<void> _handlePurchase() async {
    setState(() => _billingBusy = true);
    final res = await widget.controller.purchaseRemoveAds();
    if (!mounted) return;
    setState(() => _billingBusy = false);

    switch (res) {
      case BillingActionResult.started:
        break;
      case BillingActionResult.storeUnavailable:
        _showMessage('Google Play Billing is unavailable on this device.');
      case BillingActionResult.productNotConfigured:
        _showMessage(
          'In-app product "${widget.controller.config.removeAdsProductId}" is not configured in Play Console yet.',
        );
      case BillingActionResult.error:
        _showMessage('Could not start purchase. Please try again.');
    }
  }

  Future<void> _handleRestore() async {
    setState(() => _billingBusy = true);
    final res = await widget.controller.restorePurchases();
    if (!mounted) return;
    setState(() => _billingBusy = false);

    if (res == BillingActionResult.started) {
      _showMessage('Checking Google Play for previous purchases...');
    } else if (res == BillingActionResult.storeUnavailable) {
      _showMessage('Google Play Store is unavailable right now.');
    } else {
      _showMessage('Unable to restore purchases right now.');
    }
  }

  Future<void> _openPrivacyPolicy() async {
    final uri = Uri.tryParse(widget.controller.config.privacyPolicyUrl);
    if (uri == null || !(await launchUrl(uri, mode: LaunchMode.externalApplication))) {
      _showMessage('Privacy Policy URL: ${widget.controller.config.privacyPolicyUrl}');
    }
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final p = ctrl.progress;
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.workspace_premium, color: colors.accent),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'MindForge Pro · Ad-Free & Hints',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.isAdFree
                        ? 'Active on this device. All ads are disabled and hints, boosts & peeks are unlimited.'
                        : 'One-time purchase (${ctrl.billing.displayPrice}) removes all interstitials and unlocks unlimited instant hints across all 4 games.',
                    style: TextStyle(color: colors.secondaryInk),
                  ),
                  const SizedBox(height: 14),
                  if (!p.isAdFree)
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        onPressed: _billingBusy ? null : _handlePurchase,
                        child: Text('Remove Ads · ${ctrl.billing.displayPrice}'),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _billingBusy ? null : _handleRestore,
                      child: const Text('Restore Purchases'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Sound Effects'),
                  subtitle: const Text('Subtle tap and completion feedback'),
                  value: p.soundEnabled,
                  onChanged: (v) => ctrl.updateSettings(soundEnabled: v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Haptic Feedback'),
                  subtitle: const Text('Tactile vibration on key presses'),
                  value: p.hapticsEnabled,
                  onChanged: (v) => ctrl.updateSettings(hapticsEnabled: v),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Appearance'),
                  subtitle: Text(
                    p.themeModeIndex == 1
                        ? 'Light (Warm Paper)'
                        : (p.themeModeIndex == 2
                            ? 'Dark (Midnight Slate)'
                            : 'Follow System'),
                  ),
                  trailing: DropdownButton<int>(
                    value: p.themeModeIndex,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('System')),
                      DropdownMenuItem(value: 1, child: Text('Light')),
                      DropdownMenuItem(value: 2, child: Text('Dark')),
                    ],
                    onChanged: (v) {
                      if (v != null) ctrl.updateSettings(themeModeIndex: v);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                if (ctrl.privacyOptionsRequired) ...[
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Manage Ad Privacy Options'),
                    subtitle: const Text('Update EEA/UK consent preferences'),
                    onTap: ctrl.openAdPrivacyOptions,
                  ),
                  const Divider(height: 1),
                ],
                ListTile(
                  leading: const Icon(Icons.policy_outlined),
                  title: const Text('Privacy Policy'),
                  subtitle: const Text('Opens in system browser'),
                  onTap: _openPrivacyPolicy,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('How to Play'),
                  subtitle: const Text('Replay quick rules walkthrough'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => OnboardingScreen(
                          onFinish: () async {
                            if (context.mounted) Navigator.of(context).pop();
                          },
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('MindForge v2.0.0'),
                  subtitle: Text(
                    'Offline math & brain club · Teens & Adults (13+)',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
