import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:smart_business_manager/controllers/auth_controller.dart';
import 'package:smart_business_manager/controllers/subscription_controller.dart';
import 'package:smart_business_manager/services/storage_service.dart';
import 'package:smart_business_manager/utils/app_routes.dart';
import 'package:smart_business_manager/utils/app_theme.dart';
import 'package:smart_business_manager/views/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Initialize services
  await Get.putAsync(() => StorageService().init());
  
  // Initialize controllers
  Get.put(AuthController());
  Get.put(SubscriptionController());
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Smart Business Manager',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: SplashScreen(),
      getPages: AppRoutes.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}

