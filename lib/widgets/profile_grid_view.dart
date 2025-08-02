import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // ✅ 1. เพิ่ม import นี้เข้ามา
import '../models/profile.dart';
import 'profile_detail_modal.dart';

// ✅ 2. แก้ไขฟังก์ชันคำนวณอายุให้รับ String? และแปลงค่าภายใน
int _calculateAge(String? birthdateString) {
  if (birthdateString == null || birthdateString.isEmpty) {
    return 0;
  }
  try {
    // แปลง String 'yyyy-MM-dd' เป็น DateTime เพื่อใช้คำนวณ
    final DateTime birthDate = DateFormat('yyyy-MM-dd').parse(birthdateString);
    final DateTime currentDate = DateTime.now();
    int age = currentDate.year - birthDate.year;
    if (currentDate.month < birthDate.month ||
        (currentDate.month == birthDate.month &&
            currentDate.day < birthDate.day)) {
      age--;
    }
    return age > 0 ? age : 0;
  } catch (e) {
    // ถ้าข้อมูลที่มาไม่ถูกต้อง ให้คืนค่า 0
    print('Error parsing birthdate string in ProfileGridView: $e');
    return 0;
  }
}

class ProfileGridView extends StatelessWidget {
  final List<Profile> profiles;
  const ProfileGridView({Key? key, required this.profiles}) : super(key: key);

  void _showProfileDetail(BuildContext context, Profile profile) {
    showDialog(
      context: context,
      barrierDismissible: true, // ทำให้ปิดง่ายขึ้น
      builder: (_) => ProfileDetailModal(profile: profile),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.7), // อัตราส่วนของการ์ด
        itemCount: profiles.length,
        itemBuilder: (context, index) {
          final profile = profiles[index];
          
          // ✅ 3. การเรียกใช้ฟังก์ชัน _calculateAge ด้วย birthdate ที่เป็น String?
          final age = _calculateAge(profile.birthdate);

          return GestureDetector(
            onTap: () => _showProfileDetail(context, profile),
            child: Card(
              clipBehavior: Clip.antiAlias,
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: (profile.images.isNotEmpty)
                        ? Image.network(
                            profile.images.first,
                            fit: BoxFit.cover,
                            // เพิ่ม loading & error builder เพื่อประสบการณ์ที่ดี
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: Colors.grey.shade200,
                                child: const Center(
                                    child: CircularProgressIndicator()),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade200,
                                child: Icon(Icons.broken_image,
                                    size: 40, color: Colors.grey.shade400),
                              );
                            },
                          )
                        : Container(
                            // แสดง placeholder ถ้าไม่มีรูป
                            color: Colors.grey[200],
                            child: Icon(Icons.person,
                                size: 50, color: Colors.grey[400]),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, // จัดชิดซ้าย
                      children: [
                        Text(
                          '${profile.name}, $age',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row( // เพิ่มไอคอน
                          children: [
                            Icon(Icons.volunteer_activism, size: 12, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Expanded( // ใช้ Expanded กันข้อความล้น
                              child: Text(
                                profile.income.isNotEmpty ? profile.income : 'ไม่ระบุ',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}