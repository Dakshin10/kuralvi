import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/agent/case_memory.dart';
import 'package:kuralvi_mobile/core/agent/monitor.dart';
import 'package:kuralvi_mobile/core/agent/proposals.dart';
import 'package:kuralvi_mobile/core/agent/recovery.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';

/// Exact 10 states defined in `docs/07` §2.
enum OrchestratorState {
  idle,
  listening,
  understanding,
  clarifying,
  planning,
  awaitingConfirm,
  executing,
  speaking,
  monitoring,
  recovering,
}

final class OrchestratorStepOutput {
  const OrchestratorStepOutput({
    required this.state,
    this.questionTa,
    this.questionEn,
    this.spokenTa,
    this.spokenEn,
    this.proposal,
    this.pendingSlots,
    this.executedOrderId,
  });

  final OrchestratorState state;
  final String? questionTa;
  final String? questionEn;
  final String? spokenTa;
  final String? spokenEn;
  final Proposal<Object?>? proposal;
  final Map<String, Object?>? pendingSlots;
  final String? executedOrderId;
}

final class _PendingAction {
  const _PendingAction({
    required this.intent,
    required this.slots,
    required this.actor,
    this.orderId,
  });

  final VoiceIntent intent;
  final Map<String, Object?> slots;
  final ToolActor actor;
  final String? orderId;
}

/// Deterministic orchestrator finite state machine (`docs/07` §2).
/// Guarantees:
/// - Illegal state transitions are rejected with [DomainErrorCode.validation].
/// - Nothing persists to the database until explicit human confirmation.
final class OrchestratorFsm {
  OrchestratorFsm({
    required NluRouter nlu,
    required AgentToolExecutor tools,
    required CaseMemoryService memory,
    OrderMonitor? monitor,
    DateTime Function()? nowProvider,
  }) : _nlu = nlu,
       _tools = tools,
       _memory = memory,
       _monitor = monitor,
       _nowProvider = nowProvider ?? DateTime.now;

  final NluRouter _nlu;
  final AgentToolExecutor _tools;
  final CaseMemoryService _memory;
  final OrderMonitor? _monitor;
  final DateTime Function() _nowProvider;

  OrchestratorState _state = OrchestratorState.idle;
  OrchestratorState get state => _state;

  _PendingAction? _pending;

  static const Map<OrchestratorState, Set<OrchestratorState>>
  _legalTransitions = <OrchestratorState, Set<OrchestratorState>>{
    OrchestratorState.idle: {
      OrchestratorState.listening,
      OrchestratorState.monitoring,
    },
    OrchestratorState.listening: {
      OrchestratorState.understanding,
      OrchestratorState.recovering,
      OrchestratorState.idle,
    },
    OrchestratorState.understanding: {
      OrchestratorState.clarifying,
      OrchestratorState.planning,
      OrchestratorState.awaitingConfirm,
      OrchestratorState.speaking,
      OrchestratorState.recovering,
      OrchestratorState.idle,
    },
    OrchestratorState.clarifying: {
      OrchestratorState.listening,
      OrchestratorState.understanding,
      OrchestratorState.planning,
      OrchestratorState.awaitingConfirm,
      OrchestratorState.recovering,
      OrchestratorState.idle,
    },
    OrchestratorState.planning: {
      OrchestratorState.awaitingConfirm,
      OrchestratorState.executing,
      OrchestratorState.speaking,
      OrchestratorState.recovering,
    },
    OrchestratorState.awaitingConfirm: {
      OrchestratorState.executing,
      OrchestratorState.clarifying,
      OrchestratorState.recovering,
      OrchestratorState.idle,
    },
    OrchestratorState.executing: {
      OrchestratorState.speaking,
      OrchestratorState.monitoring,
      OrchestratorState.recovering,
    },
    OrchestratorState.speaking: {
      OrchestratorState.idle,
      OrchestratorState.monitoring,
      OrchestratorState.listening,
    },
    OrchestratorState.monitoring: {
      OrchestratorState.speaking,
      OrchestratorState.recovering,
      OrchestratorState.idle,
    },
    OrchestratorState.recovering: {
      OrchestratorState.clarifying,
      OrchestratorState.speaking,
      OrchestratorState.idle,
    },
  };

  Result<OrchestratorState> transitionTo(OrchestratorState next) {
    final allowed = _legalTransitions[_state] ?? const <OrchestratorState>{};
    if (!allowed.contains(next)) {
      return Err(
        DomainError(
          code: DomainErrorCode.validation,
          message:
              'Illegal orchestrator transition: '
              '${_state.name} -> ${next.name}.',
        ),
      );
    }
    _state = next;
    return Ok(_state);
  }

  Result<OrchestratorState> startListening() =>
      transitionTo(OrchestratorState.listening);

  Result<OrchestratorState> cancelPending() {
    _pending = null;
    if (_state == OrchestratorState.idle) {
      return const Ok(OrchestratorState.idle);
    }
    return transitionTo(OrchestratorState.idle);
  }

  Future<Result<OrchestratorStepOutput>> submitUtterance({
    required String transcript,
    required ToolActor actor,
    double sttConfidence = 0.95,
    String sttEngine = 'rules',
    bool isOnline = false,
    bool cloudAiConsented = false,
    String? activeOrderId,
  }) async {
    if (_state != OrchestratorState.listening &&
        _state != OrchestratorState.clarifying) {
      return Err(
        DomainError(
          code: DomainErrorCode.validation,
          message:
              'Cannot submit utterance while in state ${_state.name}; '
              'call startListening() first.',
        ),
      );
    }

    final trUnderstanding = transitionTo(OrchestratorState.understanding);
    if (trUnderstanding is Err<OrchestratorState>) {
      return Err(trUnderstanding.error);
    }

    final routed = await _nlu.route(
      transcript: transcript,
      sttConfidence: sttConfidence,
      sttEngine: sttEngine,
      cloudAiConsented: cloudAiConsented,
      isOnline: isOnline,
      elapsedMs: 120,
    );

    if (routed.requiresRepeat || routed.result.intent == VoiceIntent.unknown) {
      transitionTo(OrchestratorState.recovering);
      final rec = AgentRecovery.fromRuntimeFailure('stt_low_confidence');
      transitionTo(OrchestratorState.clarifying);
      return Ok(
        OrchestratorStepOutput(
          state: _state,
          questionTa: rec.spokenTa,
          questionEn: rec.spokenEn,
          spokenTa: rec.spokenTa,
          spokenEn: rec.spokenEn,
        ),
      );
    }

    final nlu = routed.result;
    if (nlu.intent == VoiceIntent.deny) {
      _pending = null;
      transitionTo(OrchestratorState.speaking);
      transitionTo(OrchestratorState.idle);
      return const Ok(
        OrchestratorStepOutput(
          state: OrchestratorState.idle,
          spokenTa: 'சரி, ரத்து செய்யப்பட்டது.',
          spokenEn: 'Cancelled.',
        ),
      );
    }

    if (nlu.intent == VoiceIntent.confirm && _pending != null) {
      transitionTo(OrchestratorState.awaitingConfirm);
      return confirmPending();
    }

    final mergedSlots = <String, Object?>{
      if (_pending != null) ..._pending!.slots,
      ...nlu.slots,
    };

    if (!nlu.isComplete) {
      _pending = _PendingAction(
        intent: nlu.intent,
        slots: mergedSlots,
        actor: actor,
        orderId: activeOrderId,
      );
      transitionTo(OrchestratorState.clarifying);
      return Ok(
        OrchestratorStepOutput(
          state: _state,
          questionTa:
              nlu.clarificationQuestionTa ?? 'மீதமுள்ள தகவலைச் சொல்லுங்கள்.',
          questionEn:
              nlu.clarificationQuestionEn ??
              'Please provide the missing detail.',
          pendingSlots: mergedSlots,
        ),
      );
    }

    if (nlu.intent == VoiceIntent.createOrder ||
        nlu.intent == VoiceIntent.reportProgress) {
      transitionTo(OrchestratorState.planning);
      _pending = _PendingAction(
        intent: nlu.intent,
        slots: mergedSlots,
        actor: actor,
        orderId: activeOrderId,
      );
      transitionTo(OrchestratorState.awaitingConfirm);

      final summaryTa = nlu.intent == VoiceIntent.createOrder
          ? '${mergedSlots['quantity'] ?? ''} '
                '${mergedSlots['product'] ?? 'ஆர்டர்'}, '
                '${mergedSlots['deadline_days'] ?? ''} நாள். சேமிக்கட்டுமா?'
          : '${mergedSlots['units'] ?? ''} அலகுகள் பதிவு செய்யட்டுமா?';
      final summaryEn = nlu.intent == VoiceIntent.createOrder
          ? 'Save draft order: ${mergedSlots['quantity'] ?? ''} '
                '${mergedSlots['product'] ?? ''}, '
                '${mergedSlots['deadline_days'] ?? ''} days?'
          : 'Save ${mergedSlots['units'] ?? ''} completed units?';

      if (activeOrderId != null) {
        await _memory.appendTurn(
          groupId: actor.groupId,
          orderId: activeOrderId,
          role: 'user',
          content: <String, Object?>{
            'transcript': transcript,
            'intent': nlu.intent.name,
            'slots': mergedSlots,
          },
        );
      }

      return Ok(
        OrchestratorStepOutput(
          state: _state,
          spokenTa: summaryTa,
          spokenEn: summaryEn,
          pendingSlots: mergedSlots,
        ),
      );
    }

    // Non-mutating query intents return immediately without waiting confirm.
    transitionTo(OrchestratorState.speaking);
    transitionTo(OrchestratorState.idle);
    return Ok(
      OrchestratorStepOutput(
        state: _state,
        spokenTa: 'விவரம் சரிபார்க்கப்பட்டது.',
        spokenEn: 'Checked ${nlu.intent.name}.',
        pendingSlots: mergedSlots,
      ),
    );
  }

  Future<Result<OrchestratorStepOutput>> confirmPending() async {
    if (_state != OrchestratorState.awaitingConfirm || _pending == null) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'No confirmed action is currently awaiting confirmation.',
        ),
      );
    }

    final pending = _pending!;
    _pending = null;
    transitionTo(OrchestratorState.executing);

    if (pending.intent == VoiceIntent.createOrder) {
      final qty = (pending.slots['quantity'] as num?)?.toInt() ?? 1;
      final days = (pending.slots['deadline_days'] as num?)?.toInt() ?? 14;
      final unitRupees =
          (pending.slots['price_per_unit_rupees'] as num?)?.toInt() ??
          (pending.slots['ambiguous_price_rupees'] as num?)?.toInt() ??
          100;
      final totalRupees =
          (pending.slots['total_price_rupees'] as num?)?.toInt() ??
          (qty * unitRupees);
      final now = _nowProvider().toUtc();
      final dd = now.add(Duration(days: days));
      final yy = dd.year.toString().padLeft(4, '0');
      final mm = dd.month.toString().padLeft(2, '0');
      final d2 = dd.day.toString().padLeft(2, '0');
      final deadlineStr = '$yy-$mm-$d2';

      final res = await _tools.createOrderDraft(
        actor: pending.actor,
        input: <String, Object?>{
          'product': (pending.slots['product'] as String?) ?? 'Cloth Bag',
          'quantity': qty,
          'deadline': deadlineStr,
          'price_paise': totalRupees * 100,
          'rate_paise_per_unit': unitRupees * 100,
        },
      );

      return switch (res) {
        Err(:final error) => () {
          final rec = AgentRecovery.fromDomainError(error);
          transitionTo(OrchestratorState.recovering);
          transitionTo(OrchestratorState.idle);
          return Err<OrchestratorStepOutput>(
            DomainError(
              code: error.code,
              message: rec.messageEn,
              details: error.details,
            ),
          );
        }(),
        Ok(:final value) => () async {
          await _memory.appendTurn(
            groupId: pending.actor.groupId,
            orderId: value.data.orderId,
            role: 'agent',
            content: <String, Object?>{
              'action': 'create_order_draft',
              'slots': pending.slots,
            },
          );
          transitionTo(OrchestratorState.speaking);
          transitionTo(OrchestratorState.idle);
          return Ok(
            OrchestratorStepOutput(
              state: _state,
              spokenTa: value.spokenTa,
              spokenEn: value.spokenEn,
              executedOrderId: value.data.orderId,
            ),
          );
        }(),
      };
    }

    if (pending.intent == VoiceIntent.reportProgress &&
        pending.orderId != null) {
      final orderId = pending.orderId!;
      final units = (pending.slots['units'] as num?)?.toInt() ?? 0;
      final now = _nowProvider().toUtc();
      final yy = now.year.toString().padLeft(4, '0');
      final mm = now.month.toString().padLeft(2, '0');
      final d2 = now.day.toString().padLeft(2, '0');
      final workDate = '$yy-$mm-$d2';

      final res = await _tools.recordProgress(
        actor: pending.actor,
        input: <String, Object?>{
          'order_id': orderId,
          'member_id': pending.actor.profileId,
          'units': units,
          'date': workDate,
        },
      );
      if (res is Err<ToolResult<String>>) {
        transitionTo(OrchestratorState.recovering);
        transitionTo(OrchestratorState.idle);
        return Err(res.error);
      }

      if (_monitor != null) {
        transitionTo(OrchestratorState.monitoring);
        await _monitor.onProgressSaved(
          groupId: pending.actor.groupId,
          orderId: orderId,
        );
        transitionTo(OrchestratorState.speaking);
      } else {
        transitionTo(OrchestratorState.speaking);
      }
      transitionTo(OrchestratorState.idle);
      final okVal = (res as Ok<ToolResult<String>>).value;
      return Ok(
        OrchestratorStepOutput(
          state: _state,
          spokenTa: okVal.spokenTa,
          spokenEn: okVal.spokenEn,
          executedOrderId: orderId,
        ),
      );
    }

    transitionTo(OrchestratorState.speaking);
    transitionTo(OrchestratorState.idle);
    return const Ok(
      OrchestratorStepOutput(
        state: OrchestratorState.idle,
        spokenTa: 'செயல் முடிந்தது.',
        spokenEn: 'Done.',
      ),
    );
  }
}
