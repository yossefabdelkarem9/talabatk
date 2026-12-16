import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/merchant_auth_provider.dart';
import 'package:go_router/go_router.dart';

class MerchantRegisterScreen extends StatefulWidget {
  const MerchantRegisterScreen({super.key});

  @override
  State<MerchantRegisterScreen> createState() => _MerchantRegisterScreenState();
}

class _MerchantRegisterScreenState extends State<MerchantRegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<MerchantAuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Merchant Register')),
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
                      if (await context.read<MerchantAuthProvider>().register(_emailController.text, _passwordController.text)) {
                        if (context.mounted) context.go('/');
                      }
                    },
              child: auth.isLoading ? const CircularProgressIndicator() : const Text('Register'),
            )
          ],
        ),
      ),
    );
  }
}
