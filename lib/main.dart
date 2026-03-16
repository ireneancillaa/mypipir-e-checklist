import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'firebase_options.dart';
import 'pages/verification_page.dart';
import 'pages/register_contact_verification_page.dart';
import 'bindings/verification_binding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MyPi E-Checklist',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        fontFamily: 'Poppins',
      ),
      // home: const RegisterContactVerificationPage(),
      home: const VerificationPage(),
      initialBinding: VerificationBinding(),
      getPages: [
        GetPage(
          name: '/verification',
          page: () => const VerificationPage(),
          binding: VerificationBinding(),
        ),
        GetPage(
          name: '/register-contact-verification',
          page: () => const RegisterContactVerificationPage(),
        ),
      ],
    );
  }
}
