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
    print('Error parsing birthdate string in TinderSwipeView: $e');
    return 0;
  }
}

// --- TinderSwipeView Widget (Stateful) ---
class TinderSwipeView extends StatefulWidget {
  final List<Profile> profiles;
  const TinderSwipeView({Key? key, required this.profiles}) : super(key: key);

  @override
  _TinderSwipeViewState createState() => _TinderSwipeViewState();
}

class _TinderSwipeViewState extends State<TinderSwipeView> {
  final PageController _profilePageController = PageController();

  @override
  void dispose() {
    _profilePageController.dispose();
    super.dispose();
  }

  void _showProfileDetail(BuildContext context, Profile profile) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => ProfileDetailModal(profile: profile),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.profiles.isEmpty) {
      return const Center(child: Text('ไม่พบโปรไฟล์'));
    }

    return PageView.builder(
      scrollDirection: Axis.vertical,
      controller: _profilePageController,
      itemBuilder: (context, profileIndex) {
        final profile = widget.profiles[profileIndex % widget.profiles.length];
        return FullScreenProfilePage(
          key: ValueKey(profile.id + profileIndex.toString()),
          profile: profile,
          onShowDetail: () => _showProfileDetail(context, profile),
        );
      },
    );
  }
}

// --- FullScreenProfilePage Widget (Stateful) ---
class FullScreenProfilePage extends StatefulWidget {
  final Profile profile;
  final VoidCallback onShowDetail;
  const FullScreenProfilePage(
      {Key? key, required this.profile, required this.onShowDetail})
      : super(key: key);

  @override
  _FullScreenProfilePageState createState() => _FullScreenProfilePageState();
}

class _FullScreenProfilePageState extends State<FullScreenProfilePage> {
  int _currentImageIndex = 0;

  void _changeImage(int direction) {
    final imageCount = widget.profile.images.length;
    if (imageCount <= 1) return;
    setState(() {
      _currentImageIndex =
          (_currentImageIndex + direction + imageCount) % imageCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool hasImages = widget.profile.images.isNotEmpty;

    return GestureDetector(
      onTap: widget.onShowDetail,
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! > 100) {
          _changeImage(-1);
        } else if (details.primaryVelocity! < -100) {
          _changeImage(1);
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          hasImages
              ? AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Image.network(
                    widget.profile.images[_currentImageIndex],
                    key: ValueKey<String>(
                        '${widget.profile.id}_$_currentImageIndex'),
                    fit: BoxFit.cover,
                    height: double.infinity,
                    width: double.infinity,
                    alignment: Alignment.center,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                          child: Icon(Icons.broken_image,
                              color: Colors.grey.shade600, size: 60));
                    },
                  ),
                )
              : Container(
                  alignment: Alignment.center,
                  color: Colors.grey.shade800,
                  child:
                      Icon(Icons.person, color: Colors.grey.shade600, size: 100),
                ),
          _buildImageIndicators(),
          _buildGradientOverlay(),
          _buildProfileInfo(),
        ],
      ),
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withOpacity(0.85),
            Colors.black.withOpacity(0.4),
            Colors.transparent
          ],
          stops: const [0.0, 0.4, 1.0],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ),
      ),
    );
  }

  Widget _buildProfileInfo() {
    // ✅ 3. การเรียกใช้ฟังก์ชันที่แก้ไขแล้วด้วย birthdate ที่เป็น String?
    final age = _calculateAge(widget.profile.birthdate);

    return Positioned(
      bottom: 30,
      left: 20,
      right: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.profile.name}, $age',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(blurRadius: 3, color: Colors.black54)],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.volunteer_activism, color: Colors.white, size: 18),
              const SizedBox(width: 4),
              Expanded( // ใช้ Expanded กันข้อความล้น
                child: Text(
                  widget.profile.income.isNotEmpty ? widget.profile.income : 'ไม่ระบุ',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    shadows: [Shadow(blurRadius: 2, color: Colors.black45)],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageIndicators() {
    if (widget.profile.images.length <= 1) return const SizedBox.shrink();

    return Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: 10,
      right: 10,
      child: Row(
        children: List.generate(
          widget.profile.images.length,
          (index) => Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: _currentImageIndex == index
                    ? Colors.white
                    : Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}