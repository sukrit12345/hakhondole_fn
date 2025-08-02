// lib/services/profile_service.dart

import 'dart:convert';
import 'dart:io'; // เพิ่มเข้ามาเพื่อจัดการ File
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart'; // เพิ่ม Dio เข้ามา
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile.dart'; // ตรวจสอบให้แน่ใจว่า path นี้ถูกต้อง
import '../config.dart'; //


class ProfileService {
  // --- เปลี่ยน URL นี้ให้ตรงกับ Backend ของคุณ ---
  // ใช้สำหรับ http และ dio

  static const String _baseUrl = AppConfig.baseUrl;
  
  // สร้าง instance ของ Dio ไว้ใช้งาน
  final Dio _dio = Dio();

  // --- ฟังก์ชันสำหรับ "ผู้หา" (Seeker) ---

  // ดึงโปรไฟล์ทั้งหมดพร้อม Filter
  Future<Map<String, dynamic>> getAllProfiles({
    String? gender,
    String? province,
    String? district,
    String? subdistrict,
    String? income,
  }) async {
    try {
      // สร้าง Query Parameters จาก Filter
      Map<String, String> queryParams = {};
      if (gender != null && gender.isNotEmpty && gender != 'ทั้งหมด') queryParams['gender'] = gender;
      if (province != null && province.isNotEmpty && province != 'ทุกจังหวัด') queryParams['province'] = province;
      if (district != null && district.isNotEmpty && district != 'ทุกอำเภอ') queryParams['district'] = district;
      if (subdistrict != null && subdistrict.isNotEmpty && subdistrict != 'ทุกตำบล') queryParams['subdistrict'] = subdistrict;
      if (income != null && income.isNotEmpty && income != 'ทั้งหมด') queryParams['income'] = income;

      // สร้าง URI พร้อม Query Parameters
      final uri = Uri.parse('$_baseUrl/api/profiles').replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = json.decode(response.body);
        final List<Profile> profiles = responseData
            .map((data) => Profile.fromJson(data))
            .toList();
        return {'success': true, 'data': profiles};
      } else {
        final responseData = json.decode(response.body);
        return {'success': false, 'message': responseData['message'] ?? 'เกิดข้อผิดพลาดในการดึงข้อมูลโปรไฟล์'};
      }
    } catch (e) {
      return {'success': false, 'message': 'ไม่สามารถเชื่อมต่อกับเซิร์ฟเวอร์ได้: $e'};
    }
  }

  // ดึงโปรไฟล์ด้วย ID
  Future<Map<String, dynamic>> getProfileById(String profileId) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/profiles/$profileId');
      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final profile = Profile.fromJson(responseData);
        return {'success': true, 'data': profile};
      } else {
        final responseData = json.decode(response.body);
        return {'success': false, 'message': responseData['message'] ?? 'ไม่พบโปรไฟล์'};
      }
    } catch (e) {
      return {'success': false, 'message': 'ไม่สามารถเชื่อมต่อกับเซิร์ฟเวอร์ได้: $e'};
    }
  }

  // --- ฟังก์ชันสำหรับ "ผู้ให้" (Provider) ---

  // ดึงโปรไฟล์ของตัวเอง
  Future<Map<String, dynamic>> getMyProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');

      if (token == null) {
        return {'success': false, 'message': 'กรุณาเข้าสู่ระบบอีกครั้ง'};
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/api/profiles/my-profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final profile = Profile.fromJson(responseData);
        return {'success': true, 'data': profile};
      } else {
        final responseData = json.decode(response.body);
        return {'success': false, 'message': responseData['message'] ?? 'เกิดข้อผิดพลาดในการโหลดโปรไฟล์'};
      }
    } catch (e) {
      return {'success': false, 'message': 'ไม่สามารถเชื่อมต่อกับเซิร์ฟเวอร์ได้: $e'};
    }
  }

  // อัปเดตโปรไฟล์ของตัวเอง (ส่งข้อมูล JSON)
  Future<Map<String, dynamic>> updateMyProfile(Profile profileToUpdate) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');

      if (token == null) {
        return {'success': false, 'message': 'กรุณาเข้าสู่ระบบอีกครั้ง'};
      }

      final response = await http.put(
        Uri.parse('$_baseUrl/api/profiles/my-profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(profileToUpdate.toJson()),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final updatedProfile = Profile.fromJson(responseData);
        return {'success': true, 'data': updatedProfile};
      } else {
         final responseData = json.decode(response.body);
        return {'success': false, 'message': responseData['message'] ?? 'เกิดข้อผิดพลาดในการบันทึกโปรไฟล์'};
      }
    } catch (e) {
      return {'success': false, 'message': 'ไม่สามารถเชื่อมต่อกับเซิร์ฟเวอร์ได้: $e'};
    }
  }

  // ✅✅✅ ฟังก์ชันใหม่สำหรับการอัปโหลดรูปภาพโดยเฉพาะ ✅✅✅
  Future<String> uploadProfileImage(File imageFile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');

      if (token == null) {
        throw Exception('ไม่พบ Token สำหรับการยืนยันตัวตน');
      }

      String fileName = imageFile.path.split('/').last;
      FormData formData = FormData.fromMap({
        // 'image' คือ key ที่ Backend (Multer) รอรับ
        "image": await MultipartFile.fromFile(imageFile.path, filename:fileName),
      });

      // ส่ง Request ไปที่ API ที่เราสร้างไว้สำหรับอัปโหลด
      final response = await _dio.post(
        '$_baseUrl/api/upload-image',
        data: formData,
        options: Options(
          headers: {
            // ส่ง Token ไปกับ Header เพื่อให้ Backend รู้ว่าเป็นใคร
            'Authorization': 'Bearer $token',
          }
        )
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        // ดึง URL ที่ได้จาก Cloudinary กลับไป
        return response.data['url'];
      } else {
        // กรณีที่ API คืนค่า error แต่ status code เป็น 200
        throw Exception(response.data['message'] ?? 'Failed to upload image from API');
      }
    } on DioException catch (e) {
      // จัดการข้อผิดพลาดจาก Dio ได้ดีขึ้น
      final errorMessage = e.response?.data['message'] ?? 'ไม่สามารถอัปโหลดรูปภาพได้';
      print('Dio error uploading image: ${e.response?.data}');
      throw Exception(errorMessage);
    } catch (e) {
      print('Generic error uploading image: $e');
      throw Exception('เกิดข้อผิดพลาดที่ไม่คาดคิด');
    }
  }
}