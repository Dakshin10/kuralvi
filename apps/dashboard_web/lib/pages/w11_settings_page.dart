import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W11 — Settings & Complete Simulation + Cloud AI Disclosures (`docs/14` W11,
/// `docs/16` §6, `docs/23`, `docs/27`).
class W11SettingsPage extends ConsumerWidget {
  const W11SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTa = ref.watch(webLocaleProvider).languageCode == 'ta';
    final isOnline = ref.watch(webOnlineProvider);
    final baseUrl = ref.watch(webBaseUrlProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(KuralviSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isTa
                ? 'W11 · அமைப்புகள் & வெளிப்படைத்தன்மை'
                : 'W11 · Settings & Disclosures',
            style: KuralviTypography.headline,
          ),
          const SizedBox(height: KuralviSpacing.s16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  key: const Key('w11_online_toggle'),
                  title: const Text('Dashboard Connectivity'),
                  subtitle: Text(
                    isOnline
                        ? 'Online — polling /v1/dashboard/summary every 15s'
                        : 'Offline simulation — payout & AI chat disabled',
                  ),
                  value: isOnline,
                  onChanged: (v) =>
                      ref.read(webOnlineProvider.notifier).state = v,
                ),
                ListTile(
                  title: const Text('Backend API Base URL'),
                  subtitle: Text(baseUrl),
                ),
              ],
            ),
          ),
          const SizedBox(height: KuralviSpacing.s24),
          const Text(
            'Disclosures — Simulated Integrations & Cloud AI Data Use',
            style: KuralviTypography.title,
          ),
          const SizedBox(height: KuralviSpacing.s12),
          const Card(
            child: Column(
              children: [
                _DisclosureTile(
                  title: 'OTP Sign-In (Simulated)',
                  body:
                      'Prototype uses fixed demo OTP 123456 instead of SMS '
                      'carrier OTP.',
                ),
                Divider(height: 1),
                _DisclosureTile(
                  title: 'UPI Payouts (Simulated — no real money moved)',
                  body:
                      'SIMULATED_UPI generates synthetic SIM_UPI_* references '
                      'and never moves real funds or stores full VPA IDs.',
                ),
                Divider(height: 1),
                _DisclosureTile(
                  title: 'Buyer Notification Sandbox',
                  body:
                      'Buyer deadline-extension messages are stored in Sandbox '
                      'status and are not sent via WhatsApp/SMS.',
                ),
                Divider(height: 1),
                _DisclosureTile(
                  title: 'Groq Cloud LLM & Whisper STT (USA)',
                  body:
                      'Used strictly when Cloud AI consent is enabled for '
                      'hard utterances, explanations, and coordinator '
                      'fallback. Voice is not stored by Kuralvi and Groq API '
                      'data is not used for model training.',
                ),
                Divider(height: 1),
                _DisclosureTile(
                  title: 'Lyzr Studio Web Coordinator',
                  body:
                      'Receives PII-minimized read-only snapshots (entity '
                      'IDs, first names, unit counts, totals) excluding '
                      'phone numbers and PINs; never computes money or writes.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DisclosureTile extends StatelessWidget {
  const _DisclosureTile({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.info_outline_rounded),
      title: Text(title, style: KuralviTypography.body),
      subtitle: Text(body, style: KuralviTypography.caption),
    );
  }
}
