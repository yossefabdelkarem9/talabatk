import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'firebase_options.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/dashboard/admin_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Talabatak Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final user = snapshot.data;
          if (user == null) return const LoginScreen();
          return _ClaimsGate(user: user);
        },
      ),
    );
  }
}

/// Verifies the signed-in user holds the `admin` custom claim.
/// Users without the claim are signed out automatically.
class _ClaimsGate extends StatefulWidget {
  const _ClaimsGate({required this.user});

  final User user;

  @override
  State<_ClaimsGate> createState() => _ClaimsGateState();
}

class _ClaimsGateState extends State<_ClaimsGate> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _verifyClaim();
  }

  Future<void> _verifyClaim() async {
    final token = await widget.user.getIdTokenResult(true);
    final claims = token.claims ?? {};
    final isAdmin = claims['admin'] == true;
    if (!mounted) return;
    if (isAdmin) {
      setState(() => _checked = true);
    } else {
      await FirebaseAuth.instance.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return const AdminDashboardScreen();
  }
}
