import 'package:flutter_test/flutter_test.dart';
import 'package:taksh_e_commerce/core/festival/festival_catalog.dart';
import 'package:taksh_e_commerce/core/festival/festival_controller.dart';

void main() {
  group('FestivalInfo.fromJson', () {
    test('a known festival with its texts and options', () {
      final info = FestivalInfo.fromJson({
        'key': 'christmas',
        'name': 'Christmas',
        'greeting': 'Merry Christmas!',
        'message': 'Gifts, joy and jingle deals',
        'animation': 'home',
        'until': '2099-12-31',
      })!;
      expect(info.style.key, 'christmas');
      expect(info.style.particles, contains(FestivalParticle.snow));
      expect(info.animation, FestivalAnimation.home);
      expect(info.until, DateTime(2099, 12, 31));
      expect(info.isOver, isFalse);
    });

    test('null, unknown keys and junk mean no festival', () {
      expect(FestivalInfo.fromJson(null), isNull);
      expect(FestivalInfo.fromJson('diwali'), isNull);
      expect(FestivalInfo.fromJson({'key': 'not_a_festival'}), isNull);
    });

    test('unknown animation means every screen; a past end date is over', () {
      final info = FestivalInfo.fromJson({'key': 'diwali', 'animation': '??', 'until': '2000-01-01'})!;
      expect(info.animation, FestivalAnimation.everywhere);
      expect(info.isOver, isTrue);
    });

    test('saved json reads back the same', () {
      final info = FestivalInfo.fromJson({'key': 'holi', 'name': 'Holi', 'greeting': 'Happy Holi!', 'until': '2099-03-05'})!;
      expect(FestivalInfo.fromJson(info.toJson()), info);
    });
  });

  test('every festival has particles, colours and bunting colours', () {
    for (final style in FestivalStyle.all) {
      expect(style.particles, isNotEmpty, reason: style.key);
      expect(style.particleColors, isNotEmpty, reason: style.key);
      expect(style.buntingColors, isNotEmpty, reason: style.key);
      expect(style.banner.length, 2, reason: style.key);
    }
  });
}
