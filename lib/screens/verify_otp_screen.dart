// lib/screens/verify_otp_screen.dart

import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart'; // 1. Import pinput
import '../services/auth_service.dart';
import 'create_new_password_screen.dart'; // 2. Import หน้าจอถัดไป

class VerifyOtpScreen extends StatefulWidget {
  final String email; // รับอีเมลมาจากหน้า ForgotPasswordScreen

  const VerifyOtpScreen({
    Key? key,
    required this.email,
  }) : super(key: key);

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final _pinController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  bool _isLoading = false;

  /// ฟังก์ชันสำหรับตรวจสอบ OTP
  Future<void> _verifyOtp() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final otp = _pinController.text;
      final result = await _authService.verifyPasswordResetOtp(
        email: widget.email,
        otp: otp,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ยืนยันสำเร็จ!'), backgroundColor: Colors.green),
        );
        // ไปยังหน้าตั้งรหัสผ่านใหม่ พร้อมส่ง email และ otp ที่ถูกต้องไปด้วย
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => CreateNewPasswordScreen(
              email: widget.email,
              otp: otp,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'เกิดข้อผิดพลาด'), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// ฟังก์ชันสำหรับส่ง OTP อีกครั้ง
  Future<void> _resendOtp() async {
    // อาจจะเพิ่ม loading indicator สำหรับปุ่มนี้โดยเฉพาะ
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('กำลังส่งรหัสใหม่...')));
    await _authService.sendPasswordResetOtp(widget.email);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ส่งรหัสใหม่สำเร็จแล้ว'), backgroundColor: Colors.green));
  }


  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Theme สำหรับ Pinput
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 60,
      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.transparent),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('ยืนยันตัวตน'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'กรุณากรอกรหัส 6 หลัก',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'เราได้ส่งรหัสยืนยันไปที่อีเมล\n${widget.email}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 40),
              
              // --- 3. Pinput Widget ---
              Pinput(
                controller: _pinController,
                length: 6,
                validator: (value) {
                  return value?.length == 6 ? null : 'กรุณากรอกรหัสให้ครบ 6 หลัก';
                },
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: defaultPinTheme.copyWith(
                  decoration: defaultPinTheme.decoration!.copyWith(
                    border: Border.all(color: Theme.of(context).primaryColor),
                  ),
                ),
                errorPinTheme: defaultPinTheme.copyWith(
                  decoration: defaultPinTheme.decoration!.copyWith(
                    border: Border.all(color: Colors.red),
                  ),
                ),
                onCompleted: (pin) => _verifyOtp(),
              ),
              const SizedBox(height: 40),

              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _verifyOtp,
                      child: const Text('ยืนยันรหัส', style: TextStyle(fontSize: 16)),
                    ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("ไม่ได้รับรหัส?"),
                  TextButton(
                    onPressed: _resendOtp,
                    child: const Text("ส่งอีกครั้ง"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}