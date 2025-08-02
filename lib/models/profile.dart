// lib/models/profile.dart

class Profile {
  final String id;
  final String name;
  final String? birthdate; // ใช้ String? สำหรับ 'Date'
  final String province;
  final String district;
  final String subdistrict;
  final String gender;
  final String income;
  final String bio;
  final List<String> images;
  final Map<String, String>? contact;

  Profile({
    required this.id,
    required this.name,
    this.birthdate,
    required this.province,
    required this.district,
    required this.subdistrict,
    required this.gender,
    required this.income,
    required this.bio,
    required this.images,
    this.contact,
  });

  // Factory Constructor ทำหน้าที่แปลง JSON เป็น Profile Object
  factory Profile.fromJson(Map<String, dynamic> json) {
    // ดึงค่าวันที่ดิบๆ ออกมาเป็น String ก่อน
    // การใช้ as String? เพื่อช่วยให้ Dart รู้ประเภทที่แน่นอน
    String? rawBirthdate = json['birthdate'] as String?;

    return Profile(
      id: json['_id'], // รับค่า _id จาก MongoDB
      name: json['name'] ?? '',
      // นำ String ที่ได้มาตัดส่วนเวลาทิ้ง (ถ้ามี)
      // ทำให้ไม่ว่า Server จะส่ง '2002-10-31' หรือ '2002-10-31T00:00:00.000Z'
      // ผลลัพธ์ที่ได้จะเป็น '2002-10-31' เสมอ
      birthdate: rawBirthdate?.split('T')[0],
      province: json['province'] ?? '',
      district: json['district'] ?? '',
      subdistrict: json['subdistrict'] ?? '',
      gender: json['gender'] ?? '',
      income: json['income'] ?? '',
      bio: json['bio'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      contact: json['contact'] != null
          ? Map<String, String>.from(json['contact'])
          : null,
    );
  }

  // เมธอดสำหรับแปลง Profile Object กลับเป็น JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      // ส่งค่า String ของวันที่กลับไปตรงๆ ไม่ต้องแปลง
      'birthdate': birthdate,
      'province': province,
      'district': district,
      'subdistrict': subdistrict,
      'gender': gender,
      'income': income,
      'bio': bio,
      'images': images,
      'contact': contact,
    };
  }
}