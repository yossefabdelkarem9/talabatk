import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/merchant_auth_provider.dart';
import 'package:go_router/go_router.dart';

class MerchantLoginScreen extends StatefulWidget {
  const MerchantLoginScreen({super.key});

  @override
  State<MerchantLoginScreen> createState() => _MerchantLoginScreenState();
}

class _MerchantLoginScreenState extends State<MerchantLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<MerchantAuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Merchant Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 16),
            if (auth.error != null) Text(auth.error!, style: const TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: auth.isLoading
                  ? null
                  : () async {
                      if (await context.read<MerchantAuthProvider>().login(_emailController.text, _passwordController.text)) {
                        if (context.mounted) context.go('/');
                      }
                    },
              child: auth.isLoading ? const CircularProgressIndicator() : const Text('Login'),
            ),
            TextButton(
              onPressed: () => context.push('/register'),
              child: const Text('Register new Store'),
            )
          ],
        ),
      ),
    );
  }
}
