import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/localizations/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class ShoubraExpressApp extends StatelessWidget {
  const ShoubraExpressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'شبرا إكسبرس - توصيل',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.rtlTheme,
      routerConfig: AppRouter.router,
      locale: const Locale('ar', 'AE'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supportedLocales) {
        for (final supported in supportedLocales) {
          if (supported.languageCode == locale?.languageCode) {
            return supported;
          }
        }
        return const Locale('ar', 'AE');
      },
    );
  }
}
