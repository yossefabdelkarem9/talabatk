import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/driver_auth_provider.dart';
import 'package:go_router/go_router.dart';

class DriverRegisterScreen extends StatefulWidget {
  const DriverRegisterScreen({super.key});

  @override
  State<DriverRegisterScreen> createState() => _DriverRegisterScreenState();
}

class _DriverRegisterScreenState extends State<DriverRegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<DriverAuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Driver Register')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name')),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 16),
            if (auth.error != null) Text(auth.error!, style: const TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: auth.isLoading
                  ? null
                  : () async {
                      if (await context.read<DriverAuthProvider>().register(_emailController.text, _passwordController.text, _nameController.text)) {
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
