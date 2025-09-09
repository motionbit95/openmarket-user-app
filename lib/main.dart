import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;

import 'core/theme/app_theme.dart';
import 'core/navigation/app_router.dart';
import 'shared/providers/payment_provider.dart';
import 'shared/services/payment_service.dart';
import 'shared/services/api_service.dart';

void main() {
  runApp(
    const ProviderScope(
      child: OpenMarketApp(),
    ),
  );
}

class OpenMarketApp extends StatelessWidget {
  const OpenMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return provider.MultiProvider(
      providers: [
        provider.ChangeNotifierProvider(
          create: (context) => PaymentProvider(
            PaymentService(ApiService(null)), // 임시로 token null
          ),
        ),
      ],
      child: MaterialApp.router(
        title: '오픈마켓',
        theme: AppTheme.lightTheme,
        themeMode: ThemeMode.light,
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}