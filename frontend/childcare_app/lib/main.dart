import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'features/auth/login_page.dart';
import 'features/children/children_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "dummy",
      appId: "dummy",
      messagingSenderId: "dummy",
      projectId: "example",
      authDomain: "example.firebaseapp.com",
      storageBucket: "example.appspot.com",
      measurementId: "dummy",
    ),
  );

  try {
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
  } catch (e) {
    if (kDebugMode) print(e);
  }

  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Childcare',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.data == null) {
          return const LoginPage();
        }

        return FutureBuilder<IdTokenResult>(
          future: snapshot.data!.getIdTokenResult(),
          builder: (context, tokenSnapshot) {
            if (!tokenSnapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final claims = tokenSnapshot.data!.claims ?? {};
            final orgId = claims['orgId'] as String?;
            final role = claims['role'] as String?;

            if (orgId == null || role == null) {
              return const Scaffold(
                body: Center(child: Text('Account not configured. Contact admin.')),
              );
            }

            return ChildrenPage(
              orgId: orgId,
              isEditor: role == 'editor',
            );
          },
        );
      },
    );
  }
}
