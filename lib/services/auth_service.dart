import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:walleto/main.dart';

class AuthService {
  // Sign in with Email and Password
  Future<AuthResponse> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Sign up with email, password, and send OTP
  Future<AuthResponse> signUpWithEmailAndPassword(
    String email,
    String password,
  ) async {
    // Sign up with email and password, which will send an OTP email
    return await supabase.auth.signUp(
      email: email,
      password: password,
      emailRedirectTo:
          "io.supabase.flutterquickstart://login-callback", // For mobile, we'll handle OTP manually
    );
  }

  // Verify OTP sent to email
  Future<AuthResponse> verifyEmailOTP(String email, String token) async {
    return await supabase.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.signup,
    );
  }

  // Resend OTP email
  Future<void> resendOTP(String email) async {
    await supabase.auth.resend(type: OtpType.signup, email: email);
  }

  // Sign Out
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }
}
