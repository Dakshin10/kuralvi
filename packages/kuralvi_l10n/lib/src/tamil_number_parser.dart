const Map<String, int> _wordNumbers = {
  // Standard & colloquial Tamil units
  'பூஜ்ஜியம்': 0,
  'சைபர்': 0,
  'ஒன்று': 1,
  'ஒண்ணு': 1,
  'ஒரு': 1,
  'இரண்டு': 2,
  'ரெண்டு': 2,
  'இரு': 2,
  'மூன்று': 3,
  'மூணு': 3,
  'நான்கு': 4,
  'நாலு': 4,
  'ஐந்து': 5,
  'அஞ்சு': 5,
  'ஆறு': 6,
  'ஏழு': 7,
  'எட்டு': 8,
  'ஒன்பது': 9,
  // Teens
  'பத்து': 10,
  'பதினொன்று': 11,
  'பதினொண்ணு': 11,
  'பன்னிரண்டு': 12,
  'பன்னெண்டு': 12,
  'பதின்மூன்று': 13,
  'பதிமூணு': 13,
  'பதினான்கு': 14,
  'பதினாலு': 14,
  'பதினைந்து': 15,
  'பதினஞ்சு': 15,
  'பதினாறு': 16,
  'பதினேழு': 17,
  'பதினெட்டு': 18,
  'பத்தொன்பது': 19,
  // Tens (exact + prefix + colloquial)
  'இருபது': 20,
  'இருவது': 20,
  'இருபத்து': 20,
  'இருபத்தி': 20,
  'இருவத்தி': 20,
  'முப்பது': 30,
  'முப்பத்து': 30,
  'முப்பத்தி': 30,
  'நாற்பது': 40,
  'நாப்பது': 40,
  'நாற்பத்து': 40,
  'நாற்பத்தி': 40,
  'நாப்பத்தி': 40,
  'ஐம்பது': 50,
  'அம்பது': 50,
  'ஐம்பத்து': 50,
  'ஐம்பத்தி': 50,
  'அம்பத்தி': 50,
  'அறுபது': 60,
  'அறுவது': 60,
  'அறுபத்து': 60,
  'அறுபத்தி': 60,
  'அறுவத்தி': 60,
  'எழுபது': 70,
  'எழுவது': 70,
  'எழுபத்து': 70,
  'எழுபத்தி': 70,
  'எழுவத்தி': 70,
  'எண்பது': 80,
  'எம்பது': 80,
  'எண்பத்து': 80,
  'எண்பத்தி': 80,
  'எம்பத்தி': 80,
  'தொண்ணூறு': 90,
  'தொண்ணூற்று': 90,
  'தொண்ணூற்றி': 90,
  // Hundreds (exact + compound + colloquial)
  'நூறு': 100,
  'நூற்று': 100,
  'நூத்தி': 100,
  'இருநூறு': 200,
  'இருநூற்று': 200,
  'இருநூத்தி': 200,
  'முன்னூறு': 300,
  'முன்னூற்று': 300,
  'முன்னூத்தி': 300,
  'நானூறு': 400,
  'நானூற்று': 400,
  'நானூத்தி': 400,
  'ஐநூறு': 500,
  'அய்நூறு': 500,
  'ஐநூற்று': 500,
  'ஐநூத்தி': 500,
  'அறுநூறு': 600,
  'அறுநூற்று': 600,
  'அறுநூத்தி': 600,
  'எழுநூறு': 700,
  'எழுநூற்று': 700,
  'எழுநூத்தி': 700,
  'எண்ணூறு': 800,
  'எண்ணூற்று': 800,
  'எண்ணூத்தி': 800,
  'தொள்ளாயிரம்': 900,
  'தொள்ளாயிரத்து': 900,
  'தொள்ளாயிரத்தி': 900,
  // Compound thousands
  'ஆயிரம்': 1000,
  'ஆயிரத்து': 1000,
  'ஆயிரத்தி': 1000,
  'இரண்டாயிரம்': 2000,
  'இரண்டாயிரத்து': 2000,
  'ரெண்டாயிரம்': 2000,
  'மூவாயிரம்': 3000,
  'மூவாயிரத்து': 3000,
  'மூன்றாயிரம்': 3000,
  'நான்காயிரம்': 4000,
  'நான்காயிரத்து': 4000,
  'நாலாயிரம்': 4000,
  'ஐந்தாயிரம்': 5000,
  'ஐந்தாயிரத்து': 5000,
  'அஞ்சாயிரம்': 5000,
  'ஆறாயிரம்': 6000,
  'ஆறாயிரத்து': 6000,
  'ஏழாயிரம்': 7000,
  'ஏழாயிரத்து': 7000,
  'எட்டாயிரம்': 8000,
  'எட்டாயிரத்து': 8000,
  'ஒன்பதாயிரம்': 9000,
  'ஒன்பதாயிரத்து': 9000,
  'பத்தாயிரம்': 10000,
  'பத்தாயிரத்து': 10000,
  // English words
  'zero': 0,
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
  'ten': 10,
  'eleven': 11,
  'twelve': 12,
  'thirteen': 13,
  'fourteen': 14,
  'fifteen': 15,
  'sixteen': 16,
  'seventeen': 17,
  'eighteen': 18,
  'nineteen': 19,
  'twenty': 20,
  'thirty': 30,
  'forty': 40,
  'fifty': 50,
  'sixty': 60,
  'seventy': 70,
  'eighty': 80,
  'ninety': 90,
};

const Map<String, int> _multipliers = {
  'hundred': 100,
  'thousand': 1000,
  'lakh': 100000,
  'லட்சம்': 100000,
  'லட்சத்து': 100000,
};

/// Parses a single Tamil, English, or digit number phrase into an `int`.
/// Examples:
/// - `"ஐநூறு"` -> 500
/// - `"இருபது"` -> 20
/// - `"ஐநூற்று இருபது"` -> 520
/// - `"இருவது"` -> 20
/// - `"five hundred twenty"` -> 520
int? parseTamilNumber(String raw) {
  final cleaned = raw
      .trim()
      .toLowerCase()
      .replaceAll(',', '')
      .replaceAll('.', '')
      .replaceAll('₹', '');
  if (cleaned.isEmpty) return null;

  final directInt = int.tryParse(cleaned);
  if (directInt != null) return directInt;

  final tokens =
      cleaned.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
  if (tokens.isEmpty) return null;

  var total = 0;
  var current = 0;
  var sawToken = false;

  for (final token in tokens) {
    final digits = int.tryParse(token);
    if (digits != null) {
      current += digits;
      sawToken = true;
      continue;
    }
    if (_wordNumbers.containsKey(token)) {
      current += _wordNumbers[token]!;
      sawToken = true;
      continue;
    }
    if (_multipliers.containsKey(token)) {
      final mult = _multipliers[token]!;
      final base = current == 0 ? 1 : current;
      if (mult >= 1000) {
        total += base * mult;
        current = 0;
      } else {
        current = base * mult;
      }
      sawToken = true;
      continue;
    }
    if (sawToken) break;
  }

  if (!sawToken) return null;
  return total + current;
}

final class ParsedSlots {
  const ParsedSlots({
    this.quantity,
    this.deadlineDays,
    this.pricePerUnitRupees,
    this.units,
  });

  final int? quantity;
  final int? deadlineDays;
  final int? pricePerUnitRupees;
  final int? units;
}

bool _isNumberToken(String token) {
  final clean = token.replaceAll(RegExp('[,₹.]'), '');
  if (clean.isEmpty) return false;
  return int.tryParse(clean) != null ||
      _wordNumbers.containsKey(clean) ||
      _multipliers.containsKey(clean);
}

/// Extracts numeric slots from Tamil/English/code-mixed order or progress text.
/// E.g. `"500 bags 20 naal"`, `"500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்"`.
ParsedSlots parseCodeMixedSlots(String utterance) {
  final tokens = utterance
      .toLowerCase()
      .replaceAll(',', ' ')
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();

  final spans = <(int value, int startIdx, int endIdx)>[];
  var i = 0;
  while (i < tokens.length) {
    if (_isNumberToken(tokens[i])) {
      final start = i;
      var end = i;
      while (end + 1 < tokens.length && _isNumberToken(tokens[end + 1])) {
        end++;
      }
      final val = parseTamilNumber(tokens.sublist(start, end + 1).join(' '));
      if (val != null) {
        spans.add((val, start, end));
      }
      i = end + 1;
    } else {
      i++;
    }
  }

  int? quantity;
  int? deadlineDays;
  int? pricePerUnitRupees;
  int? units;

  final isProgress = tokens.any(
    (t) =>
        t.contains('முடித்தேன்') ||
        t.contains('done') ||
        t.contains('gaye') ||
        t.contains('finished') ||
        t.contains('இன்று') ||
        t.contains('aaj') ||
        t.contains('today'),
  );

  for (final (val, start, end) in spans) {
    final prev = start > 0 ? tokens[start - 1] : '';
    final next = end + 1 < tokens.length ? tokens[end + 1] : '';
    final window = '$prev $next';

    if (next.contains('நாள்') ||
        next.contains('நாளில்') ||
        next.contains('naal') ||
        next.contains('day')) {
      deadlineDays = val;
    } else if (next.contains('ரூபாய்') ||
        next.contains('rupee') ||
        next.contains('rs') ||
        prev.contains('பைக்கு') ||
        prev.contains('rate') ||
        tokens[start].contains('₹')) {
      pricePerUnitRupees = val;
    } else if (!next.contains('பைக்கு') &&
        (window.contains('பை') ||
            window.contains('bag') ||
            window.contains('piece') ||
            window.contains('unit'))) {
      if (isProgress) {
        units ??= val;
      } else {
        quantity ??= val;
      }
    } else if (isProgress && units == null) {
      units = val;
    } else if (!isProgress && quantity == null) {
      quantity = val;
    }
  }

  return ParsedSlots(
    quantity: quantity,
    deadlineDays: deadlineDays,
    pricePerUnitRupees: pricePerUnitRupees,
    units: units,
  );
}
