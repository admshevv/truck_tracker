import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'dashboard_page.dart';
import 'main.dart';
import 'store.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _register = false;
  bool _hidden = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final email = _email.text.trim().toLowerCase();
    final String name;
    try {
      name = _register
          ? await Store.register(_name.text.trim(), email, _pass.text)
          : await Store.login(email, _pass.text);
    } on FirebaseAuthException catch (e) {
      if (mounted) _say(e.message ?? e.code);
      return;
    }
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardPage(name: name, email: email),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width > 900;
    return Scaffold(
      body: Row(
        children: [
          if (wide) const Expanded(child: _BrandPanel()),
          SizedBox(
            width: wide ? 480 : width,
            child: ListView(
              children: [
                Container(
                  color: blue,
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.local_shipping, color: yellow, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        _register ? 'Create account' : 'Truck Tracker',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Road lane line
                      Row(
                        children: List.generate(
                          8,
                          (_) => Expanded(
                            child: Container(
                              height: 5,
                              margin: const EdgeInsets.only(right: 12),
                              color: yellow,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _form,
                    child: Column(
                      children: [
                        if (_register) ...[
                          TextFormField(
                            controller: _name,
                            decoration: const InputDecoration(
                              labelText: 'Full name',
                            ),
                            validator: (v) =>
                                v!.trim().isEmpty ? 'Enter your name' : null,
                          ),
                          const SizedBox(height: 16),
                        ],
                        TextFormField(
                          controller: _email,
                          decoration: const InputDecoration(labelText: 'Email'),
                          validator: (v) =>
                              v!.contains('@') ? null : 'Enter a valid email',
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _pass,
                          obscureText: _hidden,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            suffixIcon: IconButton(
                              icon: Icon(
                                _hidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () =>
                                  setState(() => _hidden = !_hidden),
                            ),
                          ),
                          validator: (v) =>
                              v!.length >= 6 ? null : 'At least 6 characters',
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _submit,
                          child: Text(_register ? 'Register' : 'Sign in'),
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => _register = !_register),
                          child: Text(
                            _register
                                ? 'I already have an account'
                                : 'Create account',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  Widget _line(IconData icon, String text) => ListTile(
    leading: Icon(icon, color: yellow),
    title: Text(text, style: const TextStyle(color: Colors.white)),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(48),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [blue, Color(0xFF0A1547)],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.local_shipping, size: 140, color: yellow),
              const Text(
                'Your fleet, one screen.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),
              _line(Icons.route, 'See which trucks are on the road'),
              _line(Icons.person, 'Keep drivers and routes together'),
              _line(Icons.build, 'Spot trucks that need repair'),
            ],
          ),
        ),
      ),
    );
  }
}
