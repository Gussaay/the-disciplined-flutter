import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_disciplined/prayer_calc.dart';

void main() {
  test('Egypt calibration: tuned inside Egypt, library times elsewhere', () {
    final date = DateTime(2026, 1, 15);
    PrayerTimes stock(double lat, double lng) => PrayerTimes(
          Coordinates(lat, lng),
          DateComponents.from(date),
          CalculationMethod.egyptian.getParameters(),
        );

    // Cairo: Fajr earlier (the 20° angle), Dhuhr without the library's
    // extra minute, Isha the same (17.5° in both).
    final cairo = prayerTimesFor(
        {'lat': 30.0444, 'lng': 31.2357, 'method': 'Egyptian'}, date);
    final sCairo = stock(30.0444, 31.2357);
    expect(cairo['fajr']!.isBefore(sCairo.fajr), isTrue);
    expect(cairo['dhuhr']!.difference(sCairo.dhuhr),
        const Duration(minutes: -1));
    expect(cairo['isha']!.difference(sCairo.isha), Duration.zero);

    // Khartoum uses the same method but is outside Egypt: unchanged.
    final khartoum = prayerTimesFor(
        {'lat': 15.5007, 'lng': 32.5599, 'method': 'Egyptian'}, date);
    final sKhartoum = stock(15.5007, 32.5599);
    expect(khartoum['fajr'], sKhartoum.fajr);
    expect(khartoum['dhuhr'], sKhartoum.dhuhr);
    expect(khartoum['asr'], sKhartoum.asr);
    expect(khartoum['maghrib'], sKhartoum.maghrib);
    expect(khartoum['isha'], sKhartoum.isha);
  });

  test('a manual adjustment shifts that prayer only', () {
    final settings = {'lat': 30.0444, 'lng': 31.2357, 'method': 'Egyptian'};
    final date = DateTime(2026, 6, 1);
    final a = prayerTimesFor(settings, date);
    final b = prayerTimesFor({
      ...settings,
      'adjust': {'fajr': 3}
    }, date);
    expect(b['fajr']!.difference(a['fajr']!), const Duration(minutes: 3));
    expect(b['dhuhr']!.difference(a['dhuhr']!), Duration.zero);
  });
}
