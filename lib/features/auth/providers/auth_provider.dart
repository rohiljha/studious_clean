import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider extends ChangeNotifier {

  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _verificationId;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;

  // 👇 THIS FIXES userName ERROR
  String get userName {
    return _auth.currentUser?.phoneNumber ?? "Student";
  }

  // 👇 THIS FIXES markAttendance ERROR
  Future<bool> markAttendance() async {
    // Simple dummy attendance for now
    return true;
  }

  // ---------------- SEND OTP ----------------

  Future<void> sendOtp(String phone) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (kIsWeb) {
        await _auth.signInWithPhoneNumber(phone);
      } else {
        await _auth.verifyPhoneNumber(
          phoneNumber: phone,
          verificationCompleted: (PhoneAuthCredential credential) async {
            await _auth.signInWithCredential(credential);
            _isLoggedIn = true;
            notifyListeners();
          },
          verificationFailed: (FirebaseAuthException e) {
            _isLoading = false;
            notifyListeners();
          },
          codeSent: (String verificationId, int? resendToken) {
            _verificationId = verificationId;
            _isLoading = false;
            notifyListeners();
          },
          codeAutoRetrievalTimeout: (String verificationId) {
            _verificationId = verificationId;
          },
        );
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------------- VERIFY OTP ----------------

  Future<void> verifyOtp(String otp) async {
    if (_verificationId == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      await _auth.signInWithCredential(credential);
      _isLoggedIn = true;
    } catch (e) {
      _isLoggedIn = false;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _auth.signOut();
    _isLoggedIn = false;
    notifyListeners();
  }
}
