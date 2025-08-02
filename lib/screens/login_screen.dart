// lib/screens/login_screen.dart

import 'package:flutter/material.dart';
import '../services/auth_service.dart'; // import service
import 'provider_dashboard_screen.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // --- เปลี่ยนชื่อ Controller เพื่อความชัดเจน ---
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _authService = AuthService();
  bool _isLoading = false;

  // --- การเปลี่ยนแปลง: ยกเครื่องฟังก์ชันนี้ใหม่ทั้งหมด ---
  Future<void> _performLogin() async {
    // ซ่อนคีย์บอร์ด
    FocusScope.of(context).unfocus();
    
    // 1. ตรวจสอบข้อมูลเบื้องต้น
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกอีเมลและรหัสผ่าน')),
      );
      return;
    }

    // 2. แสดงสถานะกำลังโหลดและเรียกใช้ API
    setState(() => _isLoading = true);

    final result = await _authService.login(
      email: email,
      password: password,
    );
    
    // 3. จัดการกับผลลัพธ์
    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success']) {
      // ล็อกอินสำเร็จ: นำทางไปยังหน้า Dashboard
      // ใช้ pushAndRemoveUntil เพื่อไม่ให้ผู้ใช้กด back กลับมาหน้า login ได้อีก
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const ProviderDashboardScreen()),
        (Route<dynamic> route) => false,
      );
    } else {
      // ไม่สำเร็จ, แสดงข้อความ Error จาก Server
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'สำหรับผู้ให้การดูแล',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.pink, 
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'เข้าสู่ระบบเพื่อจัดการโปรไฟล์ของคุณ',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 40),
              _buildTextField(
                // --- เปลี่ยน controller ---
                controller: _emailController,
                labelText: 'อีเมล',
                icon: Icons.email_outlined, // เปลี่ยน icon ให้ตรงกับ label
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _passwordController,
                labelText: 'รหัสผ่าน',
                icon: Icons.lock_outline,
                isPassword: true,
              ),
              const SizedBox(height: 32),
              // --- การเปลี่ยนแปลง: แสดงปุ่มหรือ Progress Indicator ---
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _performLogin,
                      child: const Text('เข้าสู่ระบบ', style: TextStyle(fontSize: 16)),
                    ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   _buildTextButton(
                    text: 'ลืมรหัสผ่าน?',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                      );
                    },
                   ),
                   Text(
                    '|',
                    style: TextStyle(color: Colors.grey.shade400),
                   ),
                   _buildTextButton(
                    text: 'สมัครสมาชิก',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextButton({required String text, required VoidCallback onPressed}) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: Colors.grey.shade600, 
      ),
      child: Text(text),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(icon, color: Colors.grey[400]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.pink, width: 2),
        ),
      ),
    );
  }
}