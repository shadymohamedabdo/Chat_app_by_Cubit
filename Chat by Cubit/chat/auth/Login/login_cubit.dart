import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:myapp/chat/Component/AwesomeDialog.dart';
part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  bool isPassword = false;
  var password = TextEditingController();
  var email = TextEditingController();
  LoginCubit() : super(LoginInitial());
  Future signInWithGoogle(BuildContext context) async {
    try {
      emit(LoginLoading());
      // دي بتفتح شاشة اختيار حساب جوجل، وبترجع بيانات الحساب اللي اختاره المستخدم
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        emit(LoginFailure("No account selected"));
        return;
        // if it is null ?? stop function (every thing after returning)
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      await userCredential.user!.reload();
      if (userCredential.user!.emailVerified) {
        emit(LoginSuccess());
      } else {
        emit(LoginEmailNotVerified());
      }
    } catch (e) {
      emit(LoginFailure("Failed to sign in with Google. Please try again."));    }
  }
  Future signInWithEmailAndPassword(BuildContext context) async {
    try {
      emit(LoginLoading());
      final data = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );

      await FirebaseAuth.instance.currentUser!.reload(); // ✅ تحديث بيانات المستخدم

      if (data.user!.emailVerified) {
        emit(LoginSuccess());
      } else {
        emit(LoginEmailNotVerified());
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential') {
        emit(LoginFailure('كلمة المرور غير صحيحة أو الحساب غير صالح.'));
    } else if (e.code == 'invalid-email') {
        emit(LoginFailure('صيغة البريد الإلكتروني غير صحيحة.'));
      } else if (e.code == 'user-not-found') {
        emit(LoginFailure('لا يوجد مستخدم بهذا البريد.'));
      } else if (e.code == 'too-many-requests') {
        emit(LoginFailure('عدد المحاولات كبير. حاول لاحقًا.'));
      } else {
        emit(LoginFailure('حدث خطأ غير متوقع: ${e.code}'));
      }
    } catch (e) {
      emit(LoginFailure('Unexpected error: $e'));
    }
  }
  Future sendPasswordResetEmail(BuildContext context) async {
    if (email.text.trim().isEmpty) {
      emit(LoginFailure('Please enter your email'));
      return;
    }
    try {
      emit(LoginLoading());
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.text.trim());
      email.clear();
      password.clear();
      await customDialog(context, 'success', 'Check your email to reset your password', DialogType.success);
      emit(PasswordResetSuccess());
    } catch (e) {
      emit(LoginFailure('This email is unavailable, please register'));
    }
  }
  void togglePasswordVisibility() {
    isPassword = !isPassword;
    emit(LoginPasswordToggled());  // rebuild ui after doing your function
  }

}
