import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  bool otpSent = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Text(
              "Studious Login",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            if (!otpSent)
              TextField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: "Phone (+91XXXXXXXXXX)",
                  border: OutlineInputBorder(),
                ),
              ),

            if (otpSent)
              TextField(
                controller: _otpController,
                decoration: const InputDecoration(
                  labelText: "Enter OTP",
                  border: OutlineInputBorder(),
                ),
              ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: auth.isLoading
                    ? null
                    : () async {
                        if (!otpSent) {
                          await auth.sendOtp(_phoneController.text.trim());
                          setState(() => otpSent = true);
                        } else {
                          await auth.verifyOtp(_otpController.text.trim());
                        }
                      },
                child: auth.isLoading
                    ? const CircularProgressIndicator()
                    : Text(otpSent ? "Verify OTP" : "Send OTP"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
