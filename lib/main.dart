import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltytruck/config/app_config.dart';
import 'package:loyaltytruck/router/app_router.dart';
import 'package:loyaltytruck/theme/app_theme.dart';

void main() {
  runApp(MerchantApp(router: createRouter()));
}

class MerchantApp extends StatelessWidget {
  const MerchantApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: AppConfig.appName,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
