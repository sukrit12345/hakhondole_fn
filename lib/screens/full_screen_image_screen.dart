// lib/screens/full_screen_image_screen.dart

import 'package:flutter/material.dart';

class FullScreenImageScreen extends StatelessWidget {
  final String imageUrl;
  final String heroTag;

  const FullScreenImageScreen({
    Key? key,
    required this.imageUrl,
    required this.heroTag,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // เพิ่มไอคอน back ให้เป็นสีขาวเพื่อให้มองเห็นบนพื้นหลังสีดำ
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Hero(
          tag: heroTag, // ใช้ tag เดียวกับที่ส่งมาเพื่อสร้าง animation
          child: InteractiveViewer( // ทำให้สามารถซูมเข้า-ออก และเลื่อนดูรูปภาพได้
            panEnabled: true, // อนุญาตให้เลื่อน
            minScale: 0.5,
            maxScale: 4.0,
            child: Image.network(
                imageUrl,
                // เพิ่ม loadingBuilder เพื่อให้มี UX ที่ดีขณะโหลดรูปขนาดใหญ่
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(child: CircularProgressIndicator(color: Colors.white));
                },
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.error_outline, color: Colors.red, size: 40),
            ),
          ),
        ),
      ),
    );
  }
}