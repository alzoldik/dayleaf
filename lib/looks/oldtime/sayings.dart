import 'package:dayleaf/shared/language.dart';

/// An old calendar has some advice for every day.
String sayingOf(int day, Language language) {
  final all = language.isArabic ? _arabic : _english;
  return all[day % all.length];
}

const _arabic = [
  'الصبر مفتاح الفرج',
  'من جدّ وجد',
  'في التأني السلامة',
  'من سار على الدرب وصل',
  'القناعة كنز لا يفنى',
  'الجار قبل الدار',
  'كل تأخيرة وفيها خيرة',
  'العلم نور',
  'خير الكلام ما قلّ ودلّ',
  'الصديق وقت الضيق',
  'خير البر عاجله',
  'رُبّ صدفة خير من ميعاد',
  'يد واحدة لا تصفّق',
  'البركة في البكور',
  'الوقت من ذهب',
  'من صبر ظفر',
  'اسأل مجرّبًا',
];

const _english = [
  'Better late than never',
  'Practice makes perfect',
  'Good things take time',
  'Slow and steady wins',
  'Time flies',
  'Still waters run deep',
  'Many hands make light work',
  'Home is where the heart is',
  'Least said, soonest mended',
  'No news is good news',
  'A stitch in time saves nine',
  'Patience is a virtue',
  'Every little helps',
  'Well begun is half done',
  'Make hay while the sun shines',
  'Tomorrow is another day',
  'Early to bed, early to rise',
];
