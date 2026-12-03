import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';

void main() {
  group('T-VOICE-1: speakNumbers Tamil & English', () {
    test('840000 paise -> எட்டாயிரத்து நானூறு ரூபாய்', () {
      expect(
        speakNumbers(840000),
        equals('எட்டாயிரத்து நானூறு ரூபாய்'),
      );
    });

    test('handles zero, one rupee, paise remainder, and lakhs', () {
      expect(speakNumbers(0), equals('பூஜ்ஜியம் ரூபாய்'));
      expect(speakNumbers(100), equals('ஒரு ரூபாய்'));
      expect(speakNumbers(50), equals('ஐம்பது பைசா'));
      expect(
        speakNumbers(12550),
        equals('நூற்று இருபத்து ஐந்து ரூபாய் ஐம்பது பைசா'),
      );
      expect(speakNumbers(10000000), equals('ஒரு லட்சம் ரூபாய்'));
      expect(speakNumbers(840000, locale: 'en'), equals('8400 rupees'));
      expect(
        speakNumbers(12550, locale: 'en'),
        equals('125 rupees and 50 paise'),
      );
    });
  });

  group('T-NLU-1 & T-NLU-2: Tamil number parser & code-mixed slots', () {
    test('T-NLU-1: standard and compound Tamil words', () {
      expect(parseTamilNumber('ஐநூறு'), equals(500));
      expect(parseTamilNumber('இருபது'), equals(20));
      expect(parseTamilNumber('ஐநூற்று இருபது'), equals(520));
      expect(parseTamilNumber('ஆயிரத்து எண்ணூறு'), equals(1800));
      expect(parseTamilNumber('ஒன்று'), equals(1));
      expect(parseTamilNumber('ஆயிரம்'), equals(1000));
    });

    test('colloquial Tamil and English number words', () {
      expect(parseTamilNumber('இருவது'), equals(20));
      expect(parseTamilNumber('நூத்தி இருபது'), equals(120));
      expect(parseTamilNumber('அம்பது'), equals(50));
      expect(parseTamilNumber('five hundred twenty'), equals(520));
    });

    test('T-NLU-2: code-mixed "500 bags 20 naal"', () {
      final slots = parseCodeMixedSlots('500 bags 20 naal');
      expect(slots.quantity, equals(500));
      expect(slots.deadlineDays, equals(20));
    });

    test('Tamil order and progress utterances', () {
      final order = parseCodeMixedSlots(
        '500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்',
      );
      expect(order.quantity, equals(500));
      expect(order.deadlineDays, equals(20));
      expect(order.pricePerUnitRupees, equals(100));

      final prog = parseCodeMixedSlots('இன்று 30 பைகள் முடித்தேன்');
      expect(prog.units, equals(30));
    });
  });
}
