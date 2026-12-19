import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/di/locator.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_prefs.dart';
import 'core/widgets/offline_banner.dart';
import 'core/widgets/phone_frame.dart';
import 'repositories/interfaces/auth_repository.dart';
import 'services/connectivity_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'views/auth/auth_gate.dart';

class DecoraApp extends StatefulWidget {
  final bool onboardingSeen;
  const DecoraApp({super.key, required this.onboardingSeen});

  @override
  State<DecoraApp> createState() => _DecoraAppState();
}

class _DecoraAppState extends State<DecoraApp> {
  @override
  void initState() {
    super.initState();
    AppPrefs.darkTheme.addListener(_applyTheme);
  }

  @override
  void dispose() {
    AppPrefs.darkTheme.removeListener(_applyTheme);
    super.dispose();
  }

  /// Redessine tous les écrans ouverts, sans perdre la navigation.
  void _applyTheme() {
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    setState(() {});
    (context as Element).visitChildren(rebuild);
  }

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
        theme: AppTheme.current,
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => PhoneFrame(child: OfflineBanner(child: child ?? const SizedBox())),
        home: AuthGate(onboardingSeen: widget.onboardingSeen),
      ),
    );
  }
}
