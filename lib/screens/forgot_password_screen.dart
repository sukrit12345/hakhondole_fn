// lib/screens/forgot_password_screen.dart

import 'package:flutter/material.dart';
// ----- 1. Import Service และหน้าจอถัดไป -----
import '../services/auth_service.dart';
import 'verify_otp_screen.dart'; // <-- Import หน้าสำหรับกรอก OTP

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final _authService = AuthService();
  bool _isLoading = false;

  // ----- 2. เปลี่ยนชื่อฟังก์ชันให้สื่อความหมายมากขึ้น -----
  Future<void> _sendOtpRequest() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final email = _emailController.text.trim();

      // ----- 3. เรียกใช้ฟังก์ชันใหม่จาก AuthService -----
      final result = await _authService.sendPasswordResetOtp(email);

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'ส่งคำขอสำเร็จ'),
            backgroundColor: Colors.green,
          ),
        );

        // ----- 4. ไปยังหน้ากรอก OTP พร้อมส่งอีเมลไปด้วย !!-----
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyOtpScreen(email: email), // ส่งอีเมลไปให้หน้าถัดไป
          ),
        );

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'เกิดข้อผิดพลาด'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ลืมรหัสผ่าน'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'กรุณากรอกอีเมลของคุณเพื่อรับรหัสยืนยัน (OTP) สำหรับตั้งรหัสผ่านใหม่', // <-- 5. ปรับปรุงข้อความ
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: InputDecoration(
                    labelText: 'อีเมล',
                    prefixIcon: Icon(Icons.email_outlined, color: Colors.grey[400]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'กรุณากรอกอีเมล';
                    }
                    if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                      return 'รูปแบบอีเมลไม่ถูกต้อง';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: _sendOtpRequest, // <-- 6. เรียกใช้ฟังก์ชันใหม่
                        child: const Text('ส่งรหัสยืนยัน', style: TextStyle(fontSize: 16)), // <-- 7. ปรับปรุงข้อความ
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}