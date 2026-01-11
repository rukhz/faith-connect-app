import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class SignupScreen extends StatefulWidget {
  final String role;
  const SignupScreen({super.key, required this.role});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameCtrl = TextEditingController(); // ✅ NEW
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();

  final auth = AuthService();
  final userService = UserService();

  bool loading = false;
  bool showPassword = false;

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    confirmPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWorshipper = widget.role == 'worshipper';

    return Scaffold(
      appBar: AppBar(title: const Text("Sign Up")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 👤 NAME (ONLY FOR WORSHIPPERS)
            if (isWorshipper)
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: "Your Name",
                ),
              ),

            if (isWorshipper) const SizedBox(height: 12),

            // EMAIL
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            const SizedBox(height: 12),

            // PASSWORD
            TextField(
              controller: passCtrl,
              obscureText: !showPassword,
              decoration: InputDecoration(
                labelText: "Password",
                suffixIcon: IconButton(
                  icon: Icon(
                    showPassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() => showPassword = !showPassword);
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),

            // CONFIRM PASSWORD
            TextField(
              controller: confirmPassCtrl,
              obscureText: !showPassword,
              decoration: const InputDecoration(
                labelText: "Confirm Password",
              ),
            ),
            const SizedBox(height: 24),

            // SIGNUP BUTTON
            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    onPressed: () async {
                      if (passCtrl.text.trim() != confirmPassCtrl.text.trim()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Passwords do not match"),
                          ),
                        );
                        return;
                      }

                      if (isWorshipper && nameCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Please enter your name"),
                          ),
                        );
                        return;
                      }

                      setState(() => loading = true);

                      try {
                        final user = await auth.signUp(
                          emailCtrl.text.trim(),
                          passCtrl.text.trim(),
                        );

                        if (user != null) {
                          // ✅ SAVE USER PROFILE
                          await userService.saveUser(
                            AppUser(
                              uid: user.uid,
                              email: user.email ?? '',
                              role: widget.role,
                              name: isWorshipper ? nameCtrl.text.trim() : null,
                            ),
                          );

                          Navigator.pop(context); // back to login
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(e.toString()),
                          ),
                        );
                      }

                      setState(() => loading = false);
                    },
                    child: const Text("Create Account"),
                  ),

            const SizedBox(height: 16),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Already have an account? Login",
              ),
            )
          ],
        ),
      ),
    );
  }
}
