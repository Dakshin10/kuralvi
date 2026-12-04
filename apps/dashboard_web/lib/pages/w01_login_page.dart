import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W01 — Web Dashboard Login (`docs/14` W01, simulated OTP).
class W01LoginPage extends ConsumerStatefulWidget {
  const W01LoginPage({super.key});

  @override
  ConsumerState<W01LoginPage> createState() => _W01LoginPageState();
}

class _W01LoginPageState extends ConsumerState<W01LoginPage> {
  final _phoneCtrl = TextEditingController(text: '+919000001000');
  final _otpCtrl = TextEditingController();

  bool _busy = false;
  String? _otpBanner;
  String? _error;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestOtp() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await ref
          .read(dashboardGatewayProvider)
          .requestOtp(_phoneCtrl.text.trim());
      if (!mounted) return;
      _otpCtrl.text = res.demoOtp;
      setState(() {
        _otpBanner = '${res.disclaimer} · Demo code: ${res.demoOtp}';
      });
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } on Object catch (err) {
      if (!mounted) return;
      setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyOtp({String? displayNameHint}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await ref
          .read(dashboardGatewayProvider)
          .verifyOtp(
            phoneE164: _phoneCtrl.text.trim(),
            otp: _otpCtrl.text.trim().isEmpty ? '123456' : _otpCtrl.text.trim(),
            deviceId: 'web_dashboard_browser',
          );
      if (!mounted) return;
      final label =
          displayNameHint ??
          (res.role == 'operator'
              ? 'Selvi (Operator)'
              : res.role == 'approver'
              ? 'Approver'
              : 'Kavitha');
      ref.read(webAuthSessionProvider.notifier).state = WebAuthSession(
        accessToken: res.accessToken,
        profileId: res.profileId,
        groupId: res.groupId,
        role: res.role,
        displayName: label,
      );
      context.go('/');
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } on Object catch (err) {
      if (!mounted) return;
      setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuralviColors.primary50,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Kuralvi Web · குரல்வி',
                    style: KuralviTypography.headline,
                  ),
                  const SizedBox(height: KuralviSpacing.s4),
                  const Text(
                    'SHG Leader & JanAI Café Operator Console',
                    style: KuralviTypography.caption,
                  ),
                  const SizedBox(height: KuralviSpacing.s16),
                  Container(
                    key: const Key('w01_simulated_otp_banner'),
                    padding: const EdgeInsets.all(KuralviSpacing.s12),
                    decoration: BoxDecoration(
                      color: KuralviColors.warning100,
                      borderRadius: BorderRadius.circular(
                        KuralviSpacing.radiusChip,
                      ),
                    ),
                    child: Text(
                      _otpBanner ??
                          'Simulated OTP (Demo mode) — Demo code: 123456',
                      style: KuralviTypography.caption.copyWith(
                        color: KuralviColors.warning500,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s16),
                  Wrap(
                    spacing: KuralviSpacing.s8,
                    runSpacing: KuralviSpacing.s8,
                    children: [
                      ActionChip(
                        key: const Key('w01_preset_leader'),
                        label: const Text('Kavitha (Leader)'),
                        onPressed: () {
                          _phoneCtrl.text = '+919000001000';
                          setState(() {});
                        },
                      ),
                      ActionChip(
                        key: const Key('w01_preset_operator'),
                        label: const Text('Selvi (Café Operator)'),
                        onPressed: () {
                          _phoneCtrl.text = '+919000001014';
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  TextField(
                    key: const Key('w01_phone_field'),
                    controller: _phoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Phone number (E.164)',
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('w01_otp_field'),
                          controller: _otpCtrl,
                          decoration: const InputDecoration(
                            labelText: 'OTP Code (123456)',
                          ),
                        ),
                      ),
                      const SizedBox(width: KuralviSpacing.s8),
                      OutlinedButton(
                        key: const Key('w01_request_otp_btn'),
                        onPressed: _busy
                            ? null
                            : () => unawaited(_requestOtp()),
                        child: const Text('Get OTP'),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: KuralviSpacing.s8),
                    Text(
                      _error!,
                      style: KuralviTypography.caption.copyWith(
                        color: KuralviColors.danger500,
                      ),
                    ),
                  ],
                  const SizedBox(height: KuralviSpacing.s16),
                  SizedBox(
                    height: KuralviSpacing.minTouchLeaderWeb,
                    child: FilledButton(
                      key: const Key('w01_verify_btn'),
                      onPressed: _busy ? null : () => unawaited(_verifyOtp()),
                      child: Text(_busy ? 'Signing in...' : 'Sign In'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
