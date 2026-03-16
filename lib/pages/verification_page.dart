import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../controllers/verification_controller.dart';
import '../constants/assets.dart';

class VerificationPage extends StatelessWidget {
  const VerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VerificationController>();
    final statusBarTop = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isSmallScreen = screenWidth < 360;

    // Responsive dimensions
    const textFieldHeight = 50.0;
    final horizontalPadding = isSmallScreen ? 16.0 : 24.0;
    final cardPaddingAll = isSmallScreen ? 20.0 : 28.0;
    final topCircleSize = screenWidth * 0.95;
    final bottomCircleSize = screenWidth * 0.95;
    final headerHeight = screenHeight * 0.28;
    final imageHeight = screenHeight * 0.20;
    final imagePaddingTop = screenHeight * 0.05;
    final transformOffset = screenHeight * 0.018;

    // Responsive font sizes
    final titleFontSize = isSmallScreen ? 20.0 : 24.0;
    final labelFontSize = isSmallScreen ? 16.0 : 18.0;
    final inputTextFontSize = isSmallScreen ? 12.0 : 14.0;
    final hintTextFontSize = isSmallScreen ? 10.0 : 11.0;
    final linkTextFontSize = isSmallScreen ? 11.0 : 12.0;
    final separatorTextFontSize = isSmallScreen ? 10.0 : 11.0;
    final registerTextFontSize = isSmallScreen ? 14.0 : 16.0;
    final buttonTextFontSize = isSmallScreen ? 14.0 : 16.0;

    final buttonHeight = screenHeight * 0.065;
    final bottomCircleTop = screenHeight * 0.72;
    final bottomCircleLeft = screenWidth * 0.45;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: const Color(0xFFF5F5F5),
        extendBody: true,
        body: ColoredBox(
          color: const Color(0xFFF5F5F5),
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background decoration circles
                Positioned(
                  top: statusBarTop - 10,
                  left: -topCircleSize * 0.35,
                  child: Container(
                    width: topCircleSize,
                    height: topCircleSize,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF2196F3),
                          Color(0xFFC7E5FC),
                          Color(0xFFE9F5FF),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: bottomCircleTop,
                  left: bottomCircleLeft,
                  child: Container(
                    width: bottomCircleSize,
                    height: bottomCircleSize,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF2196F3),
                          Color(0xFFC7E5FC),
                          Color(0xFFE9F5FF),
                        ],
                      ),
                    ),
                  ),
                ),
                SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: bottomInset),
                    child: Column(
                      children: [
                        // Header dengan ilustrasi
                        Container(
                          height: headerHeight,
                          decoration: const BoxDecoration(
                            color: Colors.transparent,
                          ),
                          child: Stack(
                            children: [
                              // Back button
                              Positioned(
                                top: statusBarTop + 6,
                                left: 16,
                                child: IconButton(
                                  onPressed: () => Get.back(),
                                  icon: const Icon(
                                    Icons.arrow_back,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ),
                              // Image
                              Center(
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(top: imagePaddingTop),
                                  child: Image.asset(
                                    Assets.verifPage,
                                    height: imageHeight,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Form Content
                        Transform.translate(
                          offset: Offset(0, -transformOffset),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 225,
                                    spreadRadius: 10,
                                    offset: const Offset(0, 0),
                                  ),
                                ],
                              ),
                              padding: EdgeInsets.all(cardPaddingAll),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Title
                                  Center(
                                    child: Text(
                                      'Verifikasi Akun',
                                      style: TextStyle(
                                        fontSize: titleFontSize,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 30),
                                  // Email Input
                                  Text(
                                    'Email',
                                    style: TextStyle(
                                      fontSize: labelFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    height: textFieldHeight,
                                    child: TextField(
                                      onChanged: (value) =>
                                          controller.setEmail(value),
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      style: TextStyle(
                                        fontSize: inputTextFontSize,
                                        color: Colors.black,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Masukkan alamat email',
                                        hintStyle: TextStyle(
                                          color: const Color(0xFF848484),
                                          fontSize: hintTextFontSize,
                                        ),
                                        filled: true,
                                        fillColor: const Color(0xFFF4FAFF),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(28),
                                          borderSide: BorderSide.none,
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 0,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  // Password Input
                                  Text(
                                    'Password',
                                    style: TextStyle(
                                      fontSize: labelFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Obx(
                                    () => SizedBox(
                                      height: textFieldHeight,
                                      child: TextField(
                                        onChanged: (value) =>
                                            controller.setPassword(value),
                                        obscureText:
                                            controller.obscurePassword.value,
                                        textAlignVertical:
                                            TextAlignVertical.center,
                                        style: TextStyle(
                                          fontSize: inputTextFontSize,
                                          color: Colors.black,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Masukkan password',
                                          hintStyle: TextStyle(
                                            color: const Color(0xFF848484),
                                            fontSize: hintTextFontSize,
                                          ),
                                          filled: true,
                                          fillColor: const Color(0xFFF4FAFF),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              28,
                                            ),
                                            borderSide: BorderSide.none,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 0,
                                          ),
                                          suffixIcon: Padding(
                                            padding: const EdgeInsets.only(
                                              right: 8,
                                            ),
                                            child: IconButton(
                                              icon: Icon(
                                                controller.obscurePassword.value
                                                    ? Icons
                                                        .visibility_off_outlined
                                                    : Icons.visibility_outlined,
                                                color: Colors.black,
                                              ),
                                              onPressed: () {
                                                controller
                                                    .togglePasswordVisibility();
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // Lupa Password Link
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () =>
                                          controller.forgotPassword(),
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        'Lupa password?',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: linkTextFontSize,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  // Verifikasi Button
                                  SizedBox(
                                    width: double.infinity,
                                    height: buttonHeight,
                                    child: ElevatedButton(
                                      onPressed: () =>
                                          controller.verification(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF338FD9),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(28),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: Text(
                                        'Verifikasi',
                                        style: TextStyle(
                                          fontSize: buttonTextFontSize,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  // Atau Registrasi Dengan
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          height: 3,
                                          color: const Color(0xFFF4FAFF),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        child: Text(
                                          'atau registrasi dengan',
                                          style: TextStyle(
                                            fontSize: separatorTextFontSize,
                                            color: Colors.grey[600],
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Container(
                                          height: 3,
                                          color: const Color(0xFFF4FAFF),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  // Social Login Buttons
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _SocialButton(
                                        onPressed: () =>
                                            controller.loginWithFacebook(),
                                        child: SvgPicture.asset(
                                          Assets.facebook,
                                          width: 24,
                                          height: 24,
                                        ),
                                      ),
                                      _SocialButton(
                                        onPressed: () =>
                                            controller.loginWithGoogle(),
                                        child: SvgPicture.asset(
                                          Assets.google,
                                          width: 24,
                                          height: 24,
                                        ),
                                      ),
                                      _SocialButton(
                                        onPressed: () =>
                                            controller.loginWithApple(),
                                        child: SvgPicture.asset(
                                          Assets.apple,
                                          width: 24,
                                          height: 24,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        // Register Link
                        Center(
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: registerTextFontSize,
                                color: Colors.black,
                                fontFamily: 'Poppins',
                              ),
                              children: [
                                const TextSpan(text: 'Anda Peternak Baru?  '),
                                TextSpan(
                                  text: 'Daftar disini',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () => controller.goToRegister(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.onPressed, required this.child});

  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final buttonWidth = screenWidth * 0.195;
    final buttonHeight = buttonWidth * 0.57;

    return Container(
      width: buttonWidth,
      height: buttonHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFC7E5FC), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onPressed,
          child: Center(child: child),
        ),
      ),
    );
  }
}
