// lib/services/auth_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart'; //

class AuthService {
  // --- เปลี่ยน URL นี้ให้เป็น IP Address หรือ Domain ของ Backend ของคุณ ---
  // ถ้าทดสอบใน Emulator ใช้ 'http://10.0.2.2:5000'
  // ถ้าทดสอบในเครื่องจริง ให้ใช้ IP Address ของคอมพิวเตอร์ในวง LAN เดียวกัน
  static const String _baseUrl = AppConfig.baseUrl;// <--- รวม /api/auth ไว้ที่นี่เลย

  /// สมัครสมาชิกผู้ใช้ใหม่
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 201) {
        // สมัครสำเร็จ
        return {'success': true, 'data': responseData};
      } else {
        // สมัครไม่สำเร็จ (เช่น อีเมลซ้ำ)
        return {'success': false, 'message': responseData['message'] ?? 'เกิดข้อผิดพลาดในการสมัคร'};
      }
    } catch (e) {
      // กรณีเชื่อมต่อ Server ไม่ได้
      return {'success': false, 'message': 'ไม่สามารถเชื่อมต่อกับเซิร์ฟเวอร์ได้'};
    }
  }

  /// เข้าสู่ระบบ
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        // --- ล็อกอินสำเร็จ: เก็บ Token ลงในเครื่อง ---
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('authToken', responseData['token']);
        
        return {'success': true, 'data': responseData};
      } else {
        // ล็อกอินไม่สำเร็จ (เช่น รหัสผ่านผิด)
        return {'success': false, 'message': responseData['message'] ?? 'เกิดข้อผิดพลาดในการเข้าสู่ระบบ'};
      }
    } catch (e) {
      // กรณีเชื่อมต่อ Server ไม่ได้
      return {'success': false, 'message': 'ไม่สามารถเชื่อมต่อกับเซิร์ฟเวอร์ได้'};
    }
  }
  
  // เปลี่ยนชื่อฟังก์ชันให้ชัดเจน
  Future<Map<String, dynamic>> sendPasswordResetOtp(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );
      return {'success': true, 'message': json.decode(response.body)['message']};
    } catch (e) {
      return {'success': false, 'message': 'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้'};
    }
  }

  // ฟังก์ชันใหม่สำหรับตรวจสอบ OTP
  Future<Map<String, dynamic>> verifyPasswordResetOtp({required String email, required String otp}) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'otp': otp}),
      );
      final responseData = json.decode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'message': responseData['message']};
      } else {
        return {'success': false, 'message': responseData['message'] ?? 'เกิดข้อผิดพลาด'};
      }
    } catch (e) {
      return {'success': false, 'message': 'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้'};
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String password,
    required String otp, // otp = token ที่ backend ใช้
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/api/auth/reset-password/$otp'), // เพิ่ม token ใน path
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      final responseData = json.decode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'message': responseData['message']};
      } else {
        return {'success': false, 'message': responseData['message'] ?? 'เกิดข้อผิดพลาด'};
      }
    } catch (e) {
      return {'success': false, 'message': 'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้'};
    }
  }

  
}