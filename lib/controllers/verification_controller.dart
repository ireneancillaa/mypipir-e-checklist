import 'package:get/get.dart';

class VerificationController extends GetxController {
  RxString email = ''.obs;
  RxString password = ''.obs;
  RxBool obscurePassword = true.obs;

  void setEmail(String value) {
    email.value = value;
  }

  void setPassword(String value) {
    password.value = value;
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void verification() {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Error',
        'Email dan password harus diisi',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    Get.toNamed('/register-contact-verification');
  }

  void forgotPassword() {
    // Handle forgot password logic
    Get.snackbar(
      'Info',
      'Silakan cek email Anda',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void loginWithFacebook() {
    // Handle Facebook login
    Get.snackbar(
      'Info',
      'Login dengan Facebook',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void loginWithGoogle() {
    // Handle Google login
    Get.snackbar(
      'Info',
      'Login dengan Google',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void loginWithApple() {
    // Handle Apple login
    Get.snackbar(
      'Info',
      'Login dengan Apple',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void goToRegister() {
    Get.toNamed('/register-contact-verification');
  }
}
