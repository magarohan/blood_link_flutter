import 'package:blood_link/bloc/auth/main_bloc.dart';
import 'package:blood_link/presentation/screens/add_request_page.dart';
import 'package:blood_link/presentation/screens/admin/add_blood_bank.dart';
import 'package:blood_link/presentation/screens/admin/donor_management.dart';
import 'package:blood_link/presentation/screens/admin/staff_management.dart';
import 'package:blood_link/presentation/screens/auth/login.dart';
import 'package:blood_link/presentation/screens/auth/profile.dart';
import 'package:blood_link/presentation/screens/auth/signup.dart';
import 'package:blood_link/presentation/screens/blood_request_page.dart';
import 'package:blood_link/presentation/screens/home.dart';
import 'package:blood_link/presentation/screens/inventory/bloodbank_list.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kDebugMode) {
    FirebaseFirestore.setLoggingEnabled(true);
  }

  await GoogleSignIn.instance.initialize(
    clientId: kIsWeb ? dotenv.get('GOOGLE_SERVER_CLIENT_ID') : null,
    serverClientId: kIsWeb ? null : dotenv.get('GOOGLE_SERVER_CLIENT_ID'),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => MainBloc()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Blood Link',
        initialRoute: '/',
        routes: {
          '/': (context) => const LoginScreen(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/staffManagementPage': (context) => const StaffManagementPage(),
          '/donorManagementPage': (context) => const DonorManagementPage(),
          '/bloodRequestsPage': (context) => const BloodRequestsPage(),
          '/bloodBankList': (context) => const BloodBankList(),
          '/addBloodBank': (context) => const AddBloodBankPage(),
          '/addRequestPage': (context) => const AddRequestPage(),
          '/donorHome': (context) => const HomeScreen(),
          '/profile': (context) => const ProfilePage(),
        },
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.red,
        ),
      ),
    );
  }
}
