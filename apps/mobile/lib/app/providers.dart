import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class ActiveProfile {
  const ActiveProfile({
    required this.id,
    required this.name,
    required this.role,
  });

  final String id;
  final String name;
  final Role role;
}

final localeProvider = StateProvider<Locale>((ref) => const Locale('ta'));

final activeProfileProvider = StateProvider<ActiveProfile>(
  (ref) => const ActiveProfile(
    id: 'mem_meena',
    name: 'Meena',
    role: Role.member,
  ),
);

final syncStateProvider = StateProvider<SyncVisualState>(
  (ref) => SyncVisualState.savedLocally,
);

final lastSpokenTextProvider = StateProvider<String?>((ref) => null);

enum VoiceNavKind { navigate, readAloud, back, unknown }

final class VoiceNavAction {
  const VoiceNavAction({
    required this.kind,
    this.route,
    this.spokenMessage,
  });

  final VoiceNavKind kind;
  final String? route;
  final String? spokenMessage;
}

/// Resolves global voice navigation intents (`docs/11` §8).
VoiceNavAction resolveVoiceNavigationIntent(String utterance, Role role) {
  final text = utterance.trim().toLowerCase();
  if (text.contains('வீடு') || text == 'home') {
    final home = (role == Role.leader || role == Role.operator)
        ? '/l/home'
        : '/m/home';
    return VoiceNavAction(kind: VoiceNavKind.navigate, route: home);
  }
  if (text.contains('என் சம்பளம்') ||
      text.contains('சம்பளம்') ||
      text.contains('my earnings') ||
      text == 'earnings') {
    return const VoiceNavAction(
      kind: VoiceNavKind.navigate,
      route: '/m/earnings',
    );
  }
  if (text.contains('புது ஆர்டர்') || text.contains('new order')) {
    if (role == Role.leader) {
      return const VoiceNavAction(
        kind: VoiceNavKind.navigate,
        route: '/l/intake',
      );
    }
    return const VoiceNavAction(
      kind: VoiceNavKind.unknown,
      spokenMessage: 'I can help with orders, work and earnings.',
    );
  }
  if (text.contains('படிச்சு காட்டு') || text.contains('read')) {
    return const VoiceNavAction(kind: VoiceNavKind.readAloud);
  }
  if (text.contains('பின்னால்') || text == 'back') {
    return const VoiceNavAction(kind: VoiceNavKind.back);
  }
  return const VoiceNavAction(
    kind: VoiceNavKind.unknown,
    spokenMessage: 'I can help with orders, work and earnings.',
  );
}
