import 'package:flutter/material.dart';
import 'auth_service.dart'; // Direct import since it's in the same folder

class AuthPage extends StatefulWidget {
  @override
  _AuthPageState createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  bool _isLogin = true;
  bool _isLoading = false;
  String _email = '', _password = '', _name = '';

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    final result = await _authService.authenticate(
      email: _email,
      password: _password,
      name: _name,
      isLogin: _isLogin,
    );

    setState(() => _isLoading = false);
    if (result['success']) {
      Navigator.pushReplacementNamed(
        context,
        '/home',
      ); // Navigate to round icon dashboard
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? "Error"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _isLogin ? "Login" : "Sign Up",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              if (!_isLogin)
                TextFormField(
                  decoration: InputDecoration(labelText: "Full Name"),
                  validator: (val) => val!.isEmpty ? 'Enter name' : null,
                  onSaved: (val) => _name = val!,
                ),
              TextFormField(
                decoration: InputDecoration(labelText: "Email"),
                validator: (val) =>
                    !val!.contains('@') ? 'Invalid email' : null,
                onSaved: (val) => _email = val!,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: "Password"),
                obscureText: true,
                validator: (val) => val!.length < 6 ? 'Min 6 chars' : null,
                onSaved: (val) => _password = val!,
              ),
              SizedBox(height: 20),
              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _submit,
                      child: Text(_isLogin ? "Login" : "Register"),
                    ),
              TextButton(
                onPressed: () => setState(() => _isLogin = !_isLogin),
                child: Text(
                  _isLogin ? "New here? Sign Up" : "Have account? Login",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
