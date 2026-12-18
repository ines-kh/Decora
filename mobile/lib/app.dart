import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/di/locator.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/offline_banner.dart';
import 'core/widgets/phone_frame.dart';
import 'repositories/interfaces/auth_repository.dart';
import 'services/connectivity_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'views/auth/auth_gate.dart';

class DecoraApp extends StatelessWidget {
  final bool onboardingSeen;
  const DecoraApp({super.key, required this.onboardingSeen});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ConnectivityService>.value(value: locator<ConnectivityService>()),
        ChangeNotifierProvider(create: (_) => AuthViewModel(locator<AuthRepository>())),
      ],
      child: MaterialApp(
        title: 'Decora',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => PhoneFrame(child: OfflineBanner(child: child ?? const SizedBox())),
        home: AuthGate(onboardingSeen: onboardingSeen),
      ),
    );
  }
}
