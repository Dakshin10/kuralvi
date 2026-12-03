const List<String> _unitsTa = [
  'பூஜ்ஜியம்',
  'ஒன்று',
  'இரண்டு',
  'மூன்று',
  'நான்கு',
  'ஐந்து',
  'ஆறு',
  'ஏழு',
  'எட்டு',
  'ஒன்பது',
];

const List<String> _teensTa = [
  'பத்து',
  'பதினொன்று',
  'பன்னிரண்டு',
  'பதின்மூன்று',
  'பதினான்கு',
  'பதினைந்து',
  'பதினாறு',
  'பதினேழு',
  'பதினெட்டு',
  'பத்தொன்பது',
];

const List<String> _tensExactTa = [
  '',
  'பத்து',
  'இருபது',
  'முப்பது',
  'நாற்பது',
  'ஐம்பது',
  'அறுபது',
  'எழுபது',
  'எண்பது',
  'தொண்ணூறு',
];

const List<String> _tensPrefixTa = [
  '',
  '',
  'இருபத்து',
  'முப்பத்து',
  'நாற்பத்து',
  'ஐம்பத்து',
  'அறுபத்து',
  'எழுபத்து',
  'எண்பத்து',
  'தொண்ணூற்று',
];

const List<String> _hundredsExactTa = [
  '',
  'நூறு',
  'இருநூறு',
  'முன்னூறு',
  'நானூறு',
  'ஐநூறு',
  'அறுநூறு',
  'எழுநூறு',
  'எண்ணூறு',
  'தொள்ளாயிரம்',
];

const List<String> _hundredsPrefixTa = [
  '',
  'நூற்று',
  'இருநூற்று',
  'முன்னூற்று',
  'நானூற்று',
  'ஐநூற்று',
  'அறுநூற்று',
  'எழுநூற்று',
  'எண்ணூற்று',
  'தொள்ளாயிரத்து',
];

const List<String> _thousandsExactTa = [
  '',
  'ஆயிரம்',
  'இரண்டாயிரம்',
  'மூவாயிரம்',
  'நான்காயிரம்',
  'ஐந்தாயிரம்',
  'ஆறாயிரம்',
  'ஏழாயிரம்',
  'எட்டாயிரம்',
  'ஒன்பதாயிரம்',
  'பத்தாயிரம்',
];

const List<String> _thousandsPrefixTa = [
  '',
  'ஆயிரத்து',
  'இரண்டாயிரத்து',
  'மூவாயிரத்து',
  'நான்காயிரத்து',
  'ஐந்தாயிரத்து',
  'ஆறாயிரத்து',
  'ஏழாயிரத்து',
  'எட்டாயிரத்து',
  'ஒன்பதாயிரத்து',
  'பத்தாயிரத்து',
];

/// Converts a non-negative integer into spoken Tamil words.
String verbaliseTamilNumber(int number) {
  if (number < 0) {
    return 'கழிவு ${verbaliseTamilNumber(-number)}';
  }
  if (number == 0) return _unitsTa[0];
  if (number < 10) return _unitsTa[number];
  if (number < 20) return _teensTa[number - 10];
  if (number < 100) {
    final t = number ~/ 10;
    final u = number % 10;
    if (u == 0) return _tensExactTa[t];
    return '${_tensPrefixTa[t]} ${_unitsTa[u]}';
  }
  if (number < 1000) {
    final h = number ~/ 100;
    final rem = number % 100;
    if (rem == 0) return _hundredsExactTa[h];
    return '${_hundredsPrefixTa[h]} ${verbaliseTamilNumber(rem)}';
  }
  if (number < 100000) {
    final k = number ~/ 1000;
    final rem = number % 1000;
    if (k <= 10) {
      if (rem == 0) return _thousandsExactTa[k];
      return '${_thousandsPrefixTa[k]} ${verbaliseTamilNumber(rem)}';
    }
    final prefix = verbaliseTamilNumber(k);
    if (rem == 0) return '$prefix ஆயிரம்';
    return '$prefix ஆயிரத்து ${verbaliseTamilNumber(rem)}';
  }
  if (number < 10000000) {
    final lakh = number ~/ 100000;
    final rem = number % 100000;
    final lakhWord = lakh == 1 ? 'ஒரு' : verbaliseTamilNumber(lakh);
    if (rem == 0) return '$lakhWord லட்சம்';
    return '$lakhWord லட்சத்து ${verbaliseTamilNumber(rem)}';
  }
  final crore = number ~/ 10000000;
  final rem = number % 10000000;
  final croreWord = crore == 1 ? 'ஒரு' : verbaliseTamilNumber(crore);
  if (rem == 0) return '$croreWord கோடி';
  return '$croreWord கோடியே ${verbaliseTamilNumber(rem)}';
}

/// Converts integer paise into spoken Tamil or English currency text.
/// Example: `speakNumbers(840000)` -> `"எட்டாயிரத்து நானூறு ரூபாய்"`.
String speakNumbers(int paise, {String locale = 'ta'}) {
  final isNegative = paise < 0;
  final absPaise = isNegative ? -paise : paise;
  final rupees = absPaise ~/ 100;
  final remPaise = absPaise % 100;

  if (locale == 'en') {
    final prefix = isNegative ? 'minus ' : '';
    if (rupees == 0 && remPaise == 0) return '${prefix}0 rupees';
    if (rupees == 0) return '$prefix$remPaise paise';
    final rupeeUnit = rupees == 1 ? 'rupee' : 'rupees';
    if (remPaise == 0) return '$prefix$rupees $rupeeUnit';
    return '$prefix$rupees $rupeeUnit and $remPaise paise';
  }

  final prefix = isNegative ? 'கழிவு ' : '';
  if (rupees == 0 && remPaise == 0) {
    return '$prefix${_unitsTa[0]} ரூபாய்';
  }
  final parts = <String>[];
  if (rupees > 0) {
    final rupeeWord = rupees == 1 ? 'ஒரு' : verbaliseTamilNumber(rupees);
    parts.add('$rupeeWord ரூபாய்');
  }
  if (remPaise > 0) {
    parts.add('${verbaliseTamilNumber(remPaise)} பைசா');
  }
  return '$prefix${parts.join(' ')}';
}
