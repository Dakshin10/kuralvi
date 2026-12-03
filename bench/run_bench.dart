import 'dart:convert';
import 'dart:io';

/// Kuralvi Local Voice & NLU Benchmark Harness (`docs/06` §5).
///
/// Prints the empty measurement table for physical-device benchmarking and
/// validates the 50-utterance x 3-speaker corpus specification. Never
/// fabricates measured WER, Slot EM, latency, RAM, or load numbers prior to
/// execution on a real Android device.
void main(List<String> args) {
  var corpusPath = 'bench/corpus_50_tamil.json';
  var deviceModel = 'UNMEASURED (record real phone model)';
  var deviceRam = 'UNMEASURED (record RAM in MB)';
  double? rulesEm;
  double? slmEm;

  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--corpus' && i + 1 < args.length) {
      corpusPath = args[++i];
    } else if (args[i] == '--device-model' && i + 1 < args.length) {
      deviceModel = args[++i];
    } else if (args[i] == '--ram-mb' && i + 1 < args.length) {
      deviceRam = '${args[++i]} MB';
    } else if (args[i] == '--rules-em' && i + 1 < args.length) {
      rulesEm = double.tryParse(args[++i]);
    } else if (args[i] == '--slm-em' && i + 1 < args.length) {
      slmEm = double.tryParse(args[++i]);
    }
  }

  final file = File(corpusPath);
  if (!file.existsSync()) {
    stderr.writeln('Corpus file not found: $corpusPath');
    exitCode = 2;
    return;
  }

  final raw = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final speakers =
      (raw['speakers'] as List<dynamic>).cast<Map<String, dynamic>>();
  final utterances =
      (raw['base_utterances'] as List<dynamic>).cast<Map<String, dynamic>>();
  final intents = (raw['intents_covered'] as List<dynamic>).cast<String>();
  final totalCases = utterances.length * speakers.length;

  final buf = StringBuffer()
    ..writeln('Kuralvi Voice Benchmark Harness (docs/06 §5)')
    ..writeln('============================================')
    ..writeln('Corpus       : $corpusPath')
    ..writeln(
      'Dataset size : ${utterances.length} utterances x '
      '${speakers.length} speakers = $totalCases samples',
    )
    ..writeln('Intents      : ${intents.join(', ')}')
    ..writeln('Device model : $deviceModel')
    ..writeln('Device RAM   : $deviceRam')
    ..writeln()
    ..writeln('Speakers:');
  for (final spk in speakers) {
    buf.writeln(
      '  - ${spk['speaker_id']}: ${spk['label']} '
      '[measured=${spk['measured']}]',
    );
  }
  buf
    ..writeln()
    ..writeln('| Config | WER | Slot EM | P50 s | P95 s | Peak RAM | Load s |')
    ..writeln('|---|---|---|---|---|---|---|')
    ..writeln(
      '| PlatformStt (Android SpeechRecognizer ta-IN) + rules | | | | | | |',
    )
    ..writeln('| IndicConformer-ta int8 + rules | | | | | | |')
    ..writeln(
      '| IndicConformer-ta int8 + rules + Gemma 3 1B int4 | | | | | | |',
    )
    ..writeln('| Whisper-small-ta int8 + rules | | | | | | |')
    ..writeln(
      '| Whisper-small-ta int8 + rules + Gemma 3 1B int4 | | | | | | |',
    )
    ..writeln('| Cloud (Groq Whisper turbo + Groq LLM) | | | | | | |')
    ..writeln()
    ..writeln(_formatAdr05Summary(rulesEm: rulesEm, slmEm: slmEm))
    ..writeln()
    ..writeln(
      'NOTE: Measured cells remain intentionally empty until WAV recordings '
      'from all 3 speakers are evaluated on the target phone.',
    );
  stdout.write(buf.toString());
}

String _formatAdr05Summary({double? rulesEm, double? slmEm}) {
  if (rulesEm == null || slmEm == null) {
    return 'ADR-05 SLM Gate: UNMEASURED — drop Gemma 3 1B int4 if measured '
        'Slot EM gain over rules-only is < 5.0 pp (0.05).';
  }
  final delta = slmEm - rulesEm;
  final deltaPct = (delta * 100).toStringAsFixed(1);
  if (delta < 0.05 - 1e-9) {
    return 'ADR-05 SLM Gate: DROP SLM '
        '(+$deltaPct pp < 5.0 pp gain; ship rules-only).';
  }
  return 'ADR-05 SLM Gate: KEEP SLM (+$deltaPct pp >= 5.0 pp gain).';
}
