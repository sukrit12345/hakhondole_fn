import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile.dart';
import '../services/profile_service.dart';
import 'edit_profile_screen.dart';
import 'full_screen_image_screen.dart';
import 'welcome_screen.dart';

// ฟังก์ชันสำหรับแปลงตัวอักษรแรกเป็นตัวใหญ่
String capitalizeText(String? text) {
  if (text == null || text.isEmpty) {
    return '';
  }
  return "${text[0].toUpperCase()}${text.substring(1).toLowerCase()}";
}

class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({Key? key}) : super(key: key);

  @override
  State<ProviderDashboardScreen> createState() =>
      _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends State<ProviderDashboardScreen> {
  final _profileService = ProfileService();
  Future<Profile>? _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<Profile> _loadProfile() async {
    try {
      final result = await _profileService.getMyProfile();
      if (result['success']) {
        return result['data'];
      } else {
        throw Exception(result['message']);
      }
    } catch (e) {
      // เพิ่มการตรวจสอบประเภทของ Exception
      if (e is Exception) {
         throw Exception('ไม่สามารถโหลดข้อมูลโปรไฟล์ได้: ${e.toString()}');
      }
      throw Exception('เกิดข้อผิดพลาดที่ไม่คาดคิดในการโหลดโปรไฟล์');
    }
  }

  Future<void> _logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('authToken');
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
        (Route<dynamic> route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('เกิดข้อผิดพลาดในการออกจากระบบ: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Profile>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _profileFuture = _loadProfile();
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('ลองอีกครั้ง'),
                    )
                  ],
                ),
              ),
            );
          } else if (snapshot.hasData) {
            final profile = snapshot.data!;

            // --- จัดการข้อมูลเพื่อการแสดงผล ---
            final String name = profile.name.isNotEmpty ? profile.name : 'ไม่มีชื่อ';
            final String gender = profile.gender.isNotEmpty ? profile.gender : '-';
            final String income = profile.income.isNotEmpty ? profile.income : '-';
            final String bio =
                profile.bio.isNotEmpty ? profile.bio : 'ยังไม่มีข้อมูลเกี่ยวกับฉัน';

            // ✅✅✅ แก้ไขส่วนนี้ให้สอดคล้องกับ Date ที่เป็น String ✅✅✅
            String birthdateDisplay = '-';
            if (profile.birthdate != null && profile.birthdate!.isNotEmpty) {
              try {
                // แปลง String 'yyyy-MM-dd' กลับเป็น DateTime เพื่อจัดรูปแบบการแสดงผล
                final DateTime parsedDate = DateFormat('yyyy-MM-dd').parse(profile.birthdate!);
                // ใช้ Locale 'th_TH' เพื่อให้แสดงชื่อเดือนเป็นภาษาไทย
                birthdateDisplay = DateFormat('d MMMM yyyy', 'th_TH').format(parsedDate);
              } catch (e) {
                // ถ้าข้อมูลที่มาไม่ใช่รูปแบบ yyyy-MM-dd ให้แสดงค่าดิบๆไปก่อน
                birthdateDisplay = profile.birthdate!;
              }
            }

            final String contactType = capitalizeText(profile.contact?['type']);
            final String displayContactType =
                contactType.isNotEmpty ? contactType : 'ติดต่อ';
            final String contactValue = profile.contact?['value'] ?? '-';

            final String profileImageUrl = profile.images.isNotEmpty
                ? profile.images[0]
                : 'https://via.placeholder.com/150'; // URL รูปภาพสำรอง

            final addressParts = [
              profile.subdistrict,
              profile.district,
              profile.province
            ]
                .where((part) => part != null && part.isNotEmpty)
                .toList();
            final String fullAddress = addressParts.isNotEmpty
                ? addressParts.join(', ')
                : 'ยังไม่ได้ระบุที่อยู่';

            return Scaffold(
              body: SafeArea(
                child: RefreshIndicator(
                  onRefresh: () async {
                    setState(() {
                      _profileFuture = _loadProfile();
                    });
                  },
                  child: ListView(
                    padding:
                        const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 120.0),
                    children: [
                      Center(
                          child: CircleAvatar(
                              radius: 60,
                              backgroundImage: NetworkImage(profileImageUrl))),
                      const SizedBox(height: 16),
                      Text(name,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      if (birthdateDisplay != '-')
                        Text('เกิดวันที่ $birthdateDisplay',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 16)),
                      const Divider(height: 48, thickness: 0.8),
                      _buildMinimalInfoRow(
                          Icons.person_outline, 'เพศ', gender),
                      _buildMinimalInfoRow(Icons.location_on_outlined,
                          'ที่อยู่', fullAddress),
                      _buildMinimalInfoRow(Icons.attach_money_outlined,
                          'ค่าดูแลต่อเดือน', income),
                      _buildMinimalInfoRow(
                          _getContactIcon(displayContactType),
                          displayContactType,
                          contactValue),
                      const SizedBox(height: 24),
                      Text('เกี่ยวกับฉัน',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(bio,
                          style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                              height: 1.5)),
                      const SizedBox(height: 24),
                      Text('แกลเลอรีรูปภาพ',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      _buildImageGallery(profile.images),
                    ],
                  ),
                ),
              ),
              floatingActionButton: Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FloatingActionButton(
                      heroTag: 'edit',
                      tooltip: 'แก้ไขโปรไฟล์',
                      backgroundColor: Colors.grey.shade800.withOpacity(0.7),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                EditProfileScreen(initialProfile: snapshot.data!),
                          ),
                        );
                        if (result == 'updated' && mounted) {
                          setState(() {
                            _profileFuture = _loadProfile();
                          });
                        }
                      },
                      child: const Icon(Icons.edit, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    FloatingActionButton(
                      heroTag: 'logout',
                      tooltip: 'ออกจากระบบ',
                      backgroundColor: Colors.red.shade400.withOpacity(0.7),
                      onPressed: _logout,
                      child: const Icon(Icons.logout, color: Colors.white),
                    ),
                  ],
                ),
              ),
            );
          } else {
            return const Center(child: Text('ไม่พบข้อมูลโปรไฟล์'));
          }
        },
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildMinimalInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey.shade600, size: 22),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getContactIcon(String type) {
    switch (type.toLowerCase()) {
      case 'facebook':
        return Icons.facebook_outlined;
      case 'instagram':
        return Icons.photo_camera_outlined;
      case 'line':
        return Icons.chat_bubble_outline;
      default:
        return Icons.chat_outlined;
    }
  }

  Widget _buildImageGallery(List<String> images) {
    if (images.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24.0),
          child: Text(
            'ยังไม่มีรูปภาพในแกลเลอรี',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }
    return SizedBox(
      height: 120, // กำหนดความสูงของแถวรูปภาพ
      child: ListView.builder(
        scrollDirection: Axis.horizontal, // ทำให้เลื่อนซ้าย-ขวาได้
        itemCount: images.length,
        itemBuilder: (context, index) {
          final imageUrl = images[index];
          final heroTag = 'gallery_image_$index';
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FullScreenImageScreen(
                      imageUrl: imageUrl,
                      heroTag: heroTag,
                    ),
                  ),
                );
              },
              child: Hero(
                tag: heroTag,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        width: 120,
                        height: 120,
                        color: Colors.grey.shade200,
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 120,
                      height: 120,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.broken_image_sharp,
                          color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}