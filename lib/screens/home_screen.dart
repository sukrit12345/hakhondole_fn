// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../widgets/profile_grid_view.dart';
import '../widgets/tinder_swipe_view.dart'; 
import '../widgets/filter_modal.dart';
import '../models/profile.dart';
import '../services/profile_service.dart'; // NEW: Import a profile service

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSwipeView = true; 

  // --- REFACTORED: จัดการข้อมูลด้วย State ---
  final ProfileService _profileService = ProfileService();
  late Future<List<Profile>> _profilesFuture; // NEW: ตัวแปรสำหรับเก็บ Future ของข้อมูล
  
  // NEW: ตัวแปรสำหรับเก็บค่า Filter ที่เลือก
  Map<String, String?> _currentFilters = {};

  @override
  void initState() {
    super.initState();
    // โหลดข้อมูลครั้งแรกเมื่อเปิดหน้าจอ
    _loadProfiles();
  }

  // NEW: ฟังก์ชันสำหรับโหลดหรือโหลดข้อมูลใหม่
  void _loadProfiles() {
    setState(() {
      // เรียกใช้ Service และจัดการผลลัพธ์
      _profilesFuture = _profileService.getAllProfiles(
        gender: _currentFilters['gender'],
        province: _currentFilters['province'],
        district: _currentFilters['district'],
        subdistrict: _currentFilters['subdistrict'],
        income: _currentFilters['income'],
      ).then((result) {
        // ตรวจสอบผลลัพธ์จาก Service ที่คืนค่าเป็น Map
        if (result['success']) {
          // ถ้าสำเร็จ, คืนค่า List<Profile>
          return result['data'] as List<Profile>;
        } else {
          // ถ้าไม่สำเร็จ, โยน Exception เพื่อให้ FutureBuilder จับได้
          throw Exception(result['message']);
        }
      });
    });
  }

  // NEW: ฟังก์ชันสำหรับเปิด Filter Modal และรับค่ากลับมา
  void _showFilterModal() async {
    final result = await showModalBottomSheet<Map<String, String?>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      // -----!! จุดแก้ไขที่ 3: ส่งค่า filter ปัจจุบันเข้าไปใน Modal !!-----
      builder: (context) => FilterModal(initialFilters: _currentFilters),
    );

    if (result != null) {
      setState(() {
        _currentFilters = result;
      });
      _loadProfiles();
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        // REFACTORED: ใช้ FutureBuilder เพื่อจัดการการแสดงผล
        child: FutureBuilder<List<Profile>>(
          future: _profilesFuture,
          builder: (context, snapshot) {
            // กรณี: กำลังโหลดข้อมูล
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } 
            // กรณี: เกิดข้อผิดพลาด
            else if (snapshot.hasError) {
              return _buildErrorWidget(snapshot.error.toString());
            } 
            // กรณี: โหลดสำเร็จแต่ไม่มีข้อมูล
            else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _buildEmptyWidget();
            } 
            // กรณี: โหลดข้อมูลสำเร็จ
            else {
              final profiles = snapshot.data!;
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _isSwipeView
                    ? TinderSwipeView(key: ValueKey('swipe_${profiles.length}'), profiles: profiles)
                    // ใช้ ValueKey เพื่อช่วยให้ AnimatedSwitcher รู้ว่า Widget เปลี่ยนไปเมื่อข้อมูลอัปเดต
                    : ProfileGridView(key: ValueKey('grid_${profiles.length}'), profiles: profiles),
              );
            }
          },
        ),
      ),
      bottomNavigationBar: _buildBottomControlBar(),
    );
  }

  // --- Helper Widgets ---

  Widget _buildBottomControlBar() {
    return BottomAppBar(
      color: Colors.transparent,
      elevation: 0,
      child: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildControlButton(
                icon: Icons.filter_list,
                onPressed: _showFilterModal,
                tooltip: 'คัดกรอง / ค้นหา',
              ),
              const SizedBox(width: 8),
              _buildControlButton(
                icon: _isSwipeView ? Icons.grid_view_outlined : Icons.style_outlined,
                onPressed: () {
                  setState(() {
                    _isSwipeView = !_isSwipeView;
                  });
                },
                tooltip: 'สลับมุมมอง',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ใช้ Container ครอบ IconButton เพื่อให้ style ทำงานได้ใน Flutter 3.3.2
  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon),
        onPressed: onPressed,
        tooltip: tooltip,
        color: Colors.white,
        iconSize: 28,
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, color: Colors.grey, size: 60),
            const SizedBox(height: 20),
            const Text('เกิดข้อผิดพลาด', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'ไม่สามารถโหลดข้อมูลได้ในขณะนี้\nกรุณาตรวจสอบการเชื่อมต่ออินเทอร์เน็ต',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
             const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              onPressed: _loadProfiles,
              label: const Text('ลองอีกครั้ง'),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
     return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, color: Colors.grey, size: 60),
            const SizedBox(height: 20),
            const Text('ไม่พบโปรไฟล์', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'ลองปรับเปลี่ยนเงื่อนไขการค้นหาของคุณ',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}