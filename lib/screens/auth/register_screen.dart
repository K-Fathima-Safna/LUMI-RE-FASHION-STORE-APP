import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _cpass = TextEditingController();
  bool _obscureP = true;
  bool _obscureC = true;
  bool _agreed = false;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    _cpass.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please agree to Terms & Privacy Policy')));
      return;
    }

    setState(() => _loading = true);

    try {

      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _pass.text.trim(),
      );

      // Save user profile details to Firestore
      if (userCredential.user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
          'name': _name.text.trim(),
          'email': _email.text.trim(),
          'phone': _phone.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration Successful! Please Login.')),
      );

      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred';
      if (e.code == 'weak-password') {
        message = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        message = 'The account already exists for that email.';
      } else if (e.code == 'invalid-email') {
        message = 'The email address is not valid.';
      } else {
        message = e.message ?? message;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(title: const Text('Create Account'), leading: const BackButton()),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Join LUMIÈRE', style: AppTextStyles.h1),
                const SizedBox(height: 4),
                Text('Create your account below',
                    style: AppTextStyles.body.copyWith(color: AppColors.mocha)),
                const SizedBox(height: 24),
                _field(_name, 'Full name', Icons.person_outline),
                const SizedBox(height: 12),
                _field(_email, 'Email address', Icons.email_outlined,
                    keyboard: TextInputType.emailAddress),
                const SizedBox(height: 12),
                _field(_phone, 'Phone number', Icons.phone_outlined,
                    keyboard: TextInputType.phone),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pass,
                  obscureText: _obscureP,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline, color: AppColors.mocha, size: 18),
                    suffixIcon: IconButton(
                      icon: Icon(
                          _obscureP ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: AppColors.mocha, size: 18),
                      onPressed: () => setState(() => _obscureP = !_obscureP),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6) ? 'Min 6 characters' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cpass,
                  obscureText: _obscureC,
                  decoration: InputDecoration(
                    labelText: 'Confirm password',
                    prefixIcon: const Icon(Icons.lock_outline, color: AppColors.mocha, size: 18),
                    suffixIcon: IconButton(
                      icon: Icon(
                          _obscureC ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: AppColors.mocha, size: 18),
                      onPressed: () => setState(() => _obscureC = !_obscureC),
                    ),
                  ),
                  validator: (v) => v != _pass.text ? 'Passwords do not match' : null,
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => setState(() => _agreed = !_agreed),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Checkbox(value: _agreed, onChanged: (v) => setState(() => _agreed = v ?? false)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: RichText(text: TextSpan(
                          text: 'I agree to the ',
                          style: AppTextStyles.caption,
                          children: [
                            TextSpan(text: 'Terms',
                                style: AppTextStyles.caption.copyWith(
                                    color: AppColors.coral, fontWeight: FontWeight.w600)),
                            const TextSpan(text: ' and '),
                            TextSpan(text: 'Privacy Policy',
                                style: AppTextStyles.caption.copyWith(
                                    color: AppColors.coral, fontWeight: FontWeight.w600)),
                          ],
                        )),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(label: 'Create Account', onPressed: _submit, isLoading: _loading),
                const SizedBox(height: 16),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: RichText(text: TextSpan(
                      text: 'Already have an account? ',
                      style: AppTextStyles.caption,
                      children: [
                        TextSpan(text: 'Sign In',
                            style: AppTextStyles.caption.copyWith(
                                color: AppColors.coral, fontWeight: FontWeight.w700)),
                      ],
                    )),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TextFormField _field(TextEditingController ctrl, String label, IconData icon,
      {TextInputType keyboard = TextInputType.text}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.mocha, size: 18),
      ),
      validator: (v) => (v == null || v.isEmpty) ? '$label is required' : null,
    );
  }
}