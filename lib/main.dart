import 'package:flutter/material.dart';
import 'core/configs/theme/app_colors.dart';
import 'service_catalog_list_screen.dart';

void main() {
  runApp(const ServiceCatalogApp());
}

class ServiceCatalogApp extends StatelessWidget {
  const ServiceCatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ServiceCatalog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'CircularStd',
        scaffoldBackgroundColor: AppColors.primaryBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryButton,
          primary: AppColors.primaryButton,
          secondary: AppColors.secondaryAccent,
          surface: AppColors.cardContainer,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primaryBackground,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.textDark),
          titleTextStyle: TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'CircularStd',
          ),
        ),
      ),
      home: const ServiceCatalogListScreen(),
    );
  }
}
