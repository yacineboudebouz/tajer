import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tajer/core/constants/app_constants.dart';
import 'package:tajer/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('locale font families are applied to the app themes', () {
    final latinTheme = AppTheme.lightTheme(
      fontFamily: AppConstants.latinFontFamily,
    );
    final arabicTheme = AppTheme.darkTheme(
      fontFamily: AppConstants.arabicFontFamily,
    );

    expect(
      latinTheme.textTheme.bodyMedium?.fontFamily,
      AppConstants.latinFontFamily,
    );
    expect(
      arabicTheme.textTheme.bodyMedium?.fontFamily,
      AppConstants.arabicFontFamily,
    );
  });

  test('receipt font files are bundled', () async {
    final assets = [
      'assets/fonts/Proza_Libre/ProzaLibre-Regular.ttf',
      'assets/fonts/Proza_Libre/ProzaLibre-Bold.ttf',
      'assets/fonts/Cairo/static/Cairo-Regular.ttf',
      'assets/fonts/Cairo/static/Cairo-Bold.ttf',
    ];

    for (final asset in assets) {
      final data = await rootBundle.load(asset);
      expect(data.lengthInBytes, greaterThan(0));
    }
  });
}
