import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'kit/kit.dart';
import 'screens/splash.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const RiderApp());
}

/// Zingo Rider — delivery partner app (UI/UX demo) — Developed by Israr
class RiderApp extends StatelessWidget {
  const RiderApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zingo Rider',
      debugShowCheckedModeBanner: false,
      theme: Z.theme(),
      home: const SplashScreen(),
    );
  }
}
