
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import 'package:internovate_admin_panel/presentations/application/all_application_screen.dart';

import 'package:internovate_admin_panel/presentations/auth/forget/screens/forget_password_screen.dart';
import 'package:internovate_admin_panel/presentations/auth/login/screens/login_screen.dart';
import 'package:internovate_admin_panel/presentations/auth/sign_up/screens/sign_up_screen.dart';
import 'package:internovate_admin_panel/presentations/banner/all_banner_screen.dart';
import 'package:internovate_admin_panel/presentations/dashboard/screens/dashboard_screen.dart';
import 'package:internovate_admin_panel/presentations/hackathon/screen/all_hackathon_screen.dart';
import 'package:internovate_admin_panel/presentations/info/screen/contact_message_screen.dart';
import 'package:internovate_admin_panel/presentations/info/screen/info_screen.dart';
import 'package:internovate_admin_panel/presentations/internship/screen/all_category_screen.dart';
import 'package:internovate_admin_panel/presentations/profile/edit_profile_screen.dart';
import 'package:internovate_admin_panel/presentations/splash/screen/splash_screen.dart';

import 'package:internovate_admin_panel/utils/layout/layout.dart';


import 'config/theme/app_theme.dart';
import 'controllers/auth/auth_controller.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  Get.put(AuthController());
  configLoading();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      builder: EasyLoading.init(),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: "/splash",
      getPages: [
        GetPage(name: '/splash', page: ()=>SplashScreen()),
        GetPage(name: "/login", page: ()=>LoginScreen()),
        GetPage(name: "/signUp", page:()=> SignupScreen()),
        GetPage(name: "/forget", page: ()=> ForgotPasswordScreen()),
        GetPage(name: '/dashboard', page: () => MainLayout(child: const DashboardScreen())),
        GetPage(name: '/applications', page: () => MainLayout(child: const AllApplicationsScreen())),
        GetPage(name: '/edit-profile', page: () => const EditProfileScreen()),
        // main.dart ke GetPage list mein
        GetPage(name: '/banners', page: () => MainLayout(child: const AllBannersScreen())),
        // main.dart ke GetPage list mein
        GetPage(name: '/hackathons', page: () => MainLayout(child: const AllHackathonsScreen())),
        GetPage(name: "/categories", page: ()=> MainLayout(child: const AllCategoriesScreen())),
        GetPage(name: "/messages", page: ()=> MainLayout(child: const ContactMessagesScreen())),
        GetPage(name: "/settings", page: ()=> MainLayout(child: const InfoManagementScreen())),
      ],

      title: 'Internovate',




    );
  }
}

void configLoading() {
  EasyLoading.instance
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle // Spinner ka style
    ..loadingStyle = EasyLoadingStyle.custom                // Custom style use karo
    ..backgroundColor = Colors.white                        // Box ka background color
    ..indicatorColor = Colors.black                         // Spinner ka color
    ..textColor = Colors.black                              // Text color
    ..maskColor = const Color(0x88000000)                   // Screen overlay color (dark transparent)
    ..userInteractions = false                              // Loading ke waqt user interaction block
    ..boxShadow = [
      const BoxShadow(
        color: Color(0x33000000),
        blurRadius: 10.0,
        offset: Offset(0, 5),
      ),
    ];
}