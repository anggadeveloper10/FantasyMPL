import 'package:flutter/material.dart';

import 'app_router.dart';
import 'app_theme.dart';
import '../core/constants/app_constants.dart';

class MplIndonesiaApp extends StatelessWidget {
  const MplIndonesiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,

      debugShowCheckedModeBanner: false,

      theme: AppTheme.darkTheme,

      routerConfig: AppRouter.router,
    );
  }
}
