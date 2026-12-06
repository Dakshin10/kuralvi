import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

/// Compile-time demo mode flag: pass `--dart-define=DEMO=true` to enable
/// Component Gallery, Demo Simulation Menu, Switch Profile, and Disclosures.
const bool kDemoMode = bool.fromEnvironment('DEMO');

/// Riverpod-overridable demo mode state defaulting to [kDemoMode].
final demoModeProvider = StateProvider<bool>((ref) => kDemoMode);

/// Opens the hidden Demo & Diagnostics sheet when [demoModeProvider] is true.
Future<void> showKuralviDemoSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!ref.read(demoModeProvider)) return;
  final l10n = KuralviLocalizations.of(context);

  await showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(KuralviSpacing.s20),
        children: [
          Text(l10n.componentGalleryTitle, style: KuralviTypography.title),
          const SizedBox(height: KuralviSpacing.s12),
          ListTile(
            minTileHeight: KuralviSpacing.minTouchTarget,
            leading: const Icon(
              Icons.widgets_outlined,
              color: KuralviColors.primary,
            ),
            title: Text(l10n.componentGalleryTitle),
            onTap: () {
              Navigator.of(ctx).pop();
              context.push('/gallery');
            },
          ),
          ListTile(
            minTileHeight: KuralviSpacing.minTouchTarget,
            leading: const Icon(
              Icons.science_outlined,
              color: KuralviColors.primary,
            ),
            title: const Text('Demo Simulation Menu'),
            onTap: () {
              Navigator.of(ctx).pop();
              context.push('/debug/sim');
            },
          ),
          ListTile(
            minTileHeight: KuralviSpacing.minTouchTarget,
            leading: const Icon(
              Icons.switch_account_outlined,
              color: KuralviColors.primary,
            ),
            title: Text(l10n.switchProfile),
            onTap: () {
              Navigator.of(ctx).pop();
              showProfileSwitcherSheet(context, ref);
            },
          ),
          ListTile(
            minTileHeight: KuralviSpacing.minTouchTarget,
            leading: const Icon(
              Icons.info_outline_rounded,
              color: KuralviColors.primary,
            ),
            title: Text(l10n.s07DisclosuresTitle),
            onTap: () {
              Navigator.of(ctx).pop();
              showDisclosuresDialog(context);
            },
          ),
        ],
      ),
    ),
  );
}

/// Shows the Mocks & Integrations Disclosure modal when demo mode is active.
Future<void> showDisclosuresDialog(BuildContext context) async {
  final l10n = KuralviLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          Expanded(
            child: Text(
              l10n.s07DisclosuresTitle,
              style: KuralviTypography.subtitle,
            ),
          ),
          const SandboxBadge(),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'OTP SMS: Simulated (fixed demo code 123456)\n'
              'UPI Payouts: Simulated adapter — no real money moved\n'
              'WhatsApp / SMS: Sandbox / simulated (in-app notifications are real)\n'
              'Groq LLM & Whisper + Lyzr: Real free-tier APIs only when online & consented\n'
              'LokOS Records: Mock / roadmap placeholder\n'
              'ONDC / GeM / eSARAS: Roadmap only',
              style: KuralviTypography.body,
            ),
            const SizedBox(height: KuralviSpacing.s12),
            Text(l10n.s07GrievanceContact, style: KuralviTypography.caption),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(l10n.confirm),
        ),
      ],
    ),
  );
}
