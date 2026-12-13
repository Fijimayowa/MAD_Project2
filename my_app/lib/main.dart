import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MaterialApp(
    title: 'BigFoot',
    theme: ThemeData(
      brightness: Brightness.dark,
      colorSchemeSeed: const Color(0xFFE8892B),
      scaffoldBackgroundColor: const Color(0xFF101410),
    ),
    home: StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (_, snap) => snap.data == null
          ? const SignIn()
          : const Home(),
    ),
  ));
}

class SignIn extends StatefulWidget {
  const SignIn({super.key});
  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final email = TextEditingController(), password = TextEditingController();
  final auth = FirebaseAuth.instance;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void say(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> run(Future<Object?> Function() action, [String? done]) async {
    try {
      await action();
      if (done != null) say(done);
    } on FirebaseAuthException catch (e) {
      say(e.message ?? e.code);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
          ClipRRect(borderRadius: BorderRadius.circular(12),
              child: Image.asset('assets/images/hikers.jpg', height: 260, fit: BoxFit.cover)),
          Text('BigFoot', style: Theme.of(context).textTheme.displaySmall),
          TextField(controller: email, keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email')),
          TextField(controller: password, obscureText: true,
              decoration: const InputDecoration(labelText: 'Password')),
          const SizedBox(height: 16),
          FilledButton(child: const Text('Sign in'), onPressed: () => run(() =>
              auth.signInWithEmailAndPassword(email: email.text.trim(), password: password.text))),
          OutlinedButton(child: const Text('Create account'), onPressed: () => run(() =>
              auth.createUserWithEmailAndPassword(email: email.text.trim(), password: password.text))),
          OutlinedButton(child: const Text('Continue with Google'),
              onPressed: () => run(() => auth.signInWithProvider(GoogleAuthProvider()))),
          TextButton(child: const Text('Reset password'), onPressed: () => run(
              () => auth.sendPasswordResetEmail(email: email.text.trim()),
              'Check your email for a reset link')),
        ])),
      );
}
