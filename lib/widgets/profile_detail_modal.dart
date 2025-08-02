import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // ✅ 1. เพิ่ม import นี้เข้ามาเผื่อต้องใช้ในอนาคต
import '../models/profile.dart';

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
    // ถ้าข้อมูลที่มาไม่ถูกต้อง ให้คืนค่า 0 และอาจจะ log error ไว้
    print('Error parsing birthdate string: $e');
    return 0;
  }
}

class ProfileDetailModal extends StatefulWidget {
  final Profile profile;
  const ProfileDetailModal({Key? key, required this.profile}) : super(key: key);
  @override
  _ProfileDetailModalState createState() => _ProfileDetailModalState();
}

class _ProfileDetailModalState extends State<ProfileDetailModal> {
  bool _showContact = false;
  int _currentImageIndex = 0;

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 10),
            Text('ยืนยัน')
          ]),
          content: const Text(
              'ควรพิจารณาให้รอบคอบก่อนติดต่อกับบุคคลแปลกหน้า?'),
          actions: <Widget>[
            TextButton(
                child:
                    const Text('ยกเลิก', style: TextStyle(color: Colors.grey)),
                onPressed: () => Navigator.of(context).pop()),
            ElevatedButton(
              style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all(
                      Theme.of(context).primaryColor)),
              child: const Text('ยืนยัน'),
              onPressed: () {
                setState(() => _showContact = true);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ 3. การเรียกใช้ฟังก์ชัน _calculateAge ด้วย birthdate ที่เป็น String?
    final age = _calculateAge(widget.profile.birthdate);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
          child: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildImageGallery(),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('${widget.profile.name}, $age',
                            style: const TextStyle(
                                fontSize: 26, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        Text(
                            '${widget.profile.province}, ${widget.profile.district}',
                            style: TextStyle(
                                fontSize: 16, color: Colors.grey[600]),
                            textAlign: TextAlign.center),
                        const SizedBox(height: 4),
                        Text('ค่าเลี้ยงดู: ${widget.profile.income}',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[800],
                                fontWeight: FontWeight.w500),
                            textAlign: TextAlign.center),
                        const Divider(height: 32),
                        Text(widget.profile.bio.isNotEmpty ? widget.profile.bio : 'ยังไม่มีข้อมูลแนะนำตัว',
                            style: const TextStyle(fontSize: 16, height: 1.5)),
                        const SizedBox(height: 24),
                        _buildContactSection(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('ปิด',
                        style: TextStyle(color: Colors.grey, fontSize: 16)))),
          ),
        ),
      ),
    );
  }

  Widget _buildImageGallery() {
    if (widget.profile.images.isEmpty) {
      return Container(
        height: 300,
        color: Colors.grey.shade300,
        child: const Center(
          child: Icon(Icons.person, size: 80, color: Colors.white),
        ),
      );
    }
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: widget.profile.images.length,
            onPageChanged: (index) =>
                setState(() => _currentImageIndex = index),
            itemBuilder: (context, index) {
              return Image.network(widget.profile.images[index],
                  fit: BoxFit.cover, width: double.infinity);
            },
          ),
          if (widget.profile.images.length > 1)
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.profile.images.length,
                  (index) => Container(
                    width: 8.0,
                    height: 8.0,
                    margin: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 4.0),
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(
                            _currentImageIndex == index ? 0.9 : 0.4)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    final contactInfo = widget.profile.contact;
    if (contactInfo == null || (contactInfo['value'] ?? '').isEmpty) {
      return const SizedBox.shrink(); // ถ้าไม่มีข้อมูลติดต่อ ก็ไม่ต้องแสดงอะไรเลย
    }

    if (_showContact) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.pink[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.pink.shade100)),
        child: Column(
          children: [
            Text(contactInfo['type']?.capitalize() ?? 'ข้อมูลติดต่อ',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              contactInfo['value'] ?? 'ไม่มีข้อมูล',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.pink[800],
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    } else {
      return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
              onPressed: _showConfirmationDialog,
              child: const Text('กดเพื่อดูข้อมูลติดต่อ',
                  style: TextStyle(fontSize: 16))));
    }
  }
}

// เพิ่ม extension สำหรับ capitalize (ถ้าไม่ได้ประกาศไว้ที่อื่น)
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}