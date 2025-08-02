import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reorderables/reorderables.dart';
import 'package:intl/intl.dart';

import '../models/profile.dart';
import '../services/profile_service.dart';

// คลาสสำหรับจัดการสถานะของรูปภาพแต่ละช่อง
class ImageSlot {
  final UniqueKey id;
  String? imageUrl;
  File? imageFile;
  ImageSlot({required this.id, this.imageUrl, this.imageFile});
}

class EditProfileScreen extends StatefulWidget {
  final Profile initialProfile;
  const EditProfileScreen({Key? key, required this.initialProfile})
      : super(key: key);

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Services & Keys
  final _profileService = ProfileService();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  // Controllers
  late final TextEditingController _nameController;
  late final TextEditingController _birthdateController;
  late final TextEditingController _bioController;
  late final TextEditingController _contactValueController;

  // State
  String? _selectedGender;
  String? _selectedIncome;
  String? _selectedContactType;
  late final List<ImageSlot> _imageSlots;
  int? _uploadingImageIndex;

  // Location State
  List<Map<String, dynamic>> _locationData = [];
  bool _isLoadingLocations = true;
  List<String> _provinces = [];
  List<String> _districts = [];
  List<String> _subdistricts = [];
  String? _selectedProvince;
  String? _selectedDistrict;
  String? _selectedSubdistrict;

  @override
  void initState() {
    super.initState();
    _initializeFields();
    _loadLocations();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthdateController.dispose();
    _bioController.dispose();
    _contactValueController.dispose();
    super.dispose();
  }

  void _initializeFields() {
    final profile = widget.initialProfile;
    _nameController = TextEditingController(text: profile.name);
    _birthdateController = TextEditingController(text: profile.birthdate ?? '');
    _bioController = TextEditingController(text: profile.bio);
    _contactValueController =
        TextEditingController(text: profile.contact?['value'] ?? '');
    _selectedContactType = profile.contact?['type']?.capitalize();
    _selectedGender = profile.gender;
    _selectedIncome = profile.income;
    _selectedProvince = profile.province?.trim();
    _selectedDistrict = profile.district?.trim();
    _selectedSubdistrict = profile.subdistrict?.trim();
    _imageSlots = List.generate(6, (i) => ImageSlot(id: UniqueKey()));
    for (int i = 0; i < profile.images.length && i < 6; i++) {
      _imageSlots[i].imageUrl = profile.images[i];
    }
  }

  // --- Location Handling Methods (for Nested JSON) ---

  Future<void> _loadLocations() async {
    try {
      final String response = await DefaultAssetBundle.of(context)
          .loadString('assets/thailand_locations.json');
      final List<dynamic> rawData = json.decode(response);

      setState(() {
        _locationData = List<Map<String, dynamic>>.from(rawData);
        _provinces = _locationData
            .map((province) => province['name_th'].toString().trim())
            .toList();
        _provinces.sort((a, b) => a.compareTo(b));
        _isLoadingLocations = false;

        if (_selectedProvince != null && _provinces.contains(_selectedProvince)) {
          _onProvinceChanged(_selectedProvince, isInitializing: true);
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingLocations = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('ไม่สามารถโหลดข้อมูลที่อยู่ได้: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  void _onProvinceChanged(String? newValue, {bool isInitializing = false}) {
    if (newValue == null) return;
    final selectedProvinceData = _locationData.firstWhere(
        (p) => p['name_th'] == newValue,
        orElse: () => {});
    if (selectedProvinceData.isEmpty) return;
    final List<dynamic> amphureList = selectedProvinceData['amphure'] ?? [];
    final districtsList = amphureList
        .map((amphure) => amphure['name_th'].toString().trim())
        .toList();
    districtsList.sort((a, b) => a.compareTo(b));

    setState(() {
      _selectedProvince = newValue;
      _districts = districtsList;
      if (!isInitializing) {
        _selectedDistrict = null;
        _selectedSubdistrict = null;
        _subdistricts = [];
      } else if (_selectedDistrict != null &&
          _districts.contains(_selectedDistrict)) {
        _onDistrictChanged(_selectedDistrict, isInitializing: true);
      } else {
        _selectedDistrict = null;
        _selectedSubdistrict = null;
        _subdistricts = [];
      }
    });
  }

  void _onDistrictChanged(String? newValue, {bool isInitializing = false}) {
    if (newValue == null || _selectedProvince == null) return;
    final selectedProvinceData = _locationData.firstWhere(
        (p) => p['name_th'] == _selectedProvince,
        orElse: () => {});
    if (selectedProvinceData.isEmpty) return;
    final List<dynamic> amphureList = selectedProvinceData['amphure'] ?? [];
    final selectedAmphureData =
        amphureList.firstWhere((a) => a['name_th'] == newValue, orElse: () => {});
    if (selectedAmphureData.isEmpty) return;
    final List<dynamic> tambonList = selectedAmphureData['tambon'] ?? [];
    final subdistrictsList =
        tambonList.map((tambon) => tambon['name_th'].toString().trim()).toList();
    subdistrictsList.sort((a, b) => a.compareTo(b));

    setState(() {
      _selectedDistrict = newValue;
      _subdistricts = subdistrictsList;
      if (!isInitializing) {
        _selectedSubdistrict = null;
      } else if (_selectedSubdistrict != null &&
          !_subdistricts.contains(_selectedSubdistrict)) {
        _selectedSubdistrict = null;
      }
    });
  }

  // --- Other Methods ---

  Future<void> _selectDate() async {
    DateTime initialDate;
    try {
      initialDate = _birthdateController.text.isNotEmpty
          ? DateFormat('yyyy-MM-dd').parse(_birthdateController.text)
          : DateTime.now();
    } catch (e) {
      initialDate = DateTime.now();
    }
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      String formattedDate = DateFormat('yyyy-MM-dd').format(picked);
      setState(() {
        _birthdateController.text = formattedDate;
      });
    }
  }

  Future<void> _pickImage(int index) async {
    if (_uploadingImageIndex != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณารอรูปภาพปัจจุบันอัปโหลดให้เสร็จก่อน')),
      );
      return;
    }
    try {
      final XFile? pickedFile = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (pickedFile != null) {
        final imageFile = File(pickedFile.path);
        setState(() {
          _imageSlots[index].imageFile = imageFile;
          _imageSlots[index].imageUrl = null;
          _uploadingImageIndex = index;
        });
        final imageUrl = await _profileService.uploadProfileImage(imageFile);
        if (mounted) {
          setState(() {
            _imageSlots[index].imageUrl = imageUrl;
            _imageSlots[index].imageFile = null;
            _uploadingImageIndex = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('อัปโหลดรูปภาพสำเร็จ'), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _uploadingImageIndex = null;
          _imageSlots[index].imageFile = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('เกิดข้อผิดพลาดในการอัปโหลด: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imageSlots[index].imageUrl = null;
      _imageSlots[index].imageFile = null;
    });
  }

  Future<void> _saveProfile() async {
    if (_uploadingImageIndex != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณารอรูปภาพอัปโหลดให้เสร็จก่อนบันทึก')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('กรุณากรอกข้อมูลให้ครบถ้วน'),
            backgroundColor: Colors.red),
      );
      return;
    }
    setState(() => _isSaving = true);
    final updatedProfile = Profile(
      id: widget.initialProfile.id,
      name: _nameController.text,
      birthdate:
          _birthdateController.text.isNotEmpty ? _birthdateController.text : null,
      province: _selectedProvince ?? '',
      district: _selectedDistrict ?? '',
      subdistrict: _selectedSubdistrict ?? '',
      gender: _selectedGender ?? '',
      income: _selectedIncome ?? '',
      bio: _bioController.text,
      images: _imageSlots
          .map((s) => s.imageUrl)
          .where((url) => url != null && url.isNotEmpty)
          .toList()
          .cast<String>(),
      contact:
          (_selectedContactType != null && _contactValueController.text.isNotEmpty)
              ? {
                  'type': _selectedContactType!.toLowerCase(),
                  'value': _contactValueController.text
                }
              : null,
    );
    final result = await _profileService.updateMyProfile(updatedProfile);
    setState(() => _isSaving = false);
    if (!mounted) return;
    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('บันทึกข้อมูลโปรไฟล์เรียบร้อยแล้ว'),
            backgroundColor: Colors.green),
      );
      Navigator.pop(context, 'updated');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('เกิดข้อผิดพลาด: ${result['message']}'),
            backgroundColor: Colors.red),
      );
    }
  }

  // --- Build Method ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: FloatingActionButton(
          onPressed: _isSaving ? null : _saveProfile,
          tooltip: 'บันทึก',
          backgroundColor:
              _isSaving ? Colors.grey : Colors.grey.shade800.withOpacity(0.7),
          child: _isSaving
              ? const CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 3.0)
              : const Icon(Icons.save, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 80.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCustomAppBar(context),
                const SizedBox(height: 16),
                _buildImageGridSection(),
                const SizedBox(height: 24),
                _buildSectionTitle('ข้อมูลส่วนตัว'),
                _buildTextField(
                    controller: _nameController,
                    label: 'ชื่อ *',
                    validator: (val) => val!.isEmpty ? 'กรุณากรอกชื่อ' : null),
                _buildBirthdatePicker(),
                _buildDropdown(
                    value: _selectedGender,
                    items: ['ชาย', 'หญิง', 'LGBT'],
                    label: 'เพศ',
                    onChanged: (val) => setState(() => _selectedGender = val)),
                _buildTextField(
                    controller: _bioController, label: 'เกี่ยวกับฉัน', maxLines: 4),
                const SizedBox(height: 24),
                _buildSectionTitle('ที่อยู่'),
                _buildLocationDropdown(
                    label: 'จังหวัด',
                    value: _selectedProvince,
                    items: _provinces,
                    onChanged: _isLoadingLocations
                        ? null
                        : (val) => _onProvinceChanged(val),
                    hint:
                        _isLoadingLocations ? 'กำลังโหลด...' : 'ยังไม่เลือกจังหวัด'),
                _buildLocationDropdown(
                    label: 'อำเภอ/เขต',
                    value: _selectedDistrict,
                    items: _districts,
                    onChanged: _selectedProvince == null
                        ? null
                        : (val) => _onDistrictChanged(val),
                    hint: 'กรุณาเลือกจังหวัดก่อน'),
                _buildLocationDropdown(
                    label: 'ตำบล/แขวง',
                    value: _selectedSubdistrict,
                    items: _subdistricts,
                    onChanged: _selectedDistrict == null
                        ? null
                        : (newValue) =>
                            setState(() => _selectedSubdistrict = newValue),
                    hint: 'กรุณาเลือกอำเภอก่อน'),
                const SizedBox(height: 24),
                _buildSectionTitle('ข้อมูลเพิ่มเติม'),
                _buildContactField(),
                _buildDropdown(
                    value: _selectedIncome,
                    items: [
                      '5,000-10,000', '10,001-20,000', '20,001-30,000',
                      '30,001-50,000', '50,001-80,000', '80,001-100,000', '100,000+'
                    ],
                    label: 'ค่าดูแลต่อเดือน',
                    onChanged: (val) => setState(() => _selectedIncome = val)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildImageGridSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildSectionTitle('รูปภาพโปรไฟล์'),
      const Text('กดค้างเพื่อลากสลับตำแหน่ง', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 16),
      ReorderableWrap(
          spacing: 8.0,
          runSpacing: 8.0,
          needsLongPressDraggable: true,
          onReorder: (int oldIndex, int newIndex) {
            if (_uploadingImageIndex != null) return;
            setState(() {
              final item = _imageSlots.removeAt(oldIndex);
              _imageSlots.insert(newIndex, item);
            });
          },
          buildDraggableFeedback: (context, constraints, child) =>
              Transform.scale(
                scale: 1.05,
                child: Material(
                  elevation: 8.0,
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                      width: 100,
                      height: 150,
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: child)),
                ),
              ),
          children: _imageSlots.map((slot) {
            final int currentIndex = _imageSlots.indexOf(slot);
            if (slot.imageUrl == null && slot.imageFile == null) {
              return GestureDetector(
                  key: ValueKey(slot.id),
                  onTap: () => _pickImage(currentIndex),
                  child: Container(
                      width: 100,
                      height: 150,
                      decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.grey.shade300, width: 1.5)),
                      child: Icon(Icons.add_a_photo_outlined,
                          color: Colors.grey.shade500, size: 32)));
            }
            return SizedBox(
                key: ValueKey(slot.id),
                width: 100,
                height: 150,
                child: Stack(fit: StackFit.expand, children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: slot.imageFile != null
                          ? Image.file(slot.imageFile!, fit: BoxFit.cover)
                          : Image.network(slot.imageUrl!,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) =>
                                      loadingProgress == null
                                          ? child
                                          : const Center(
                                              child:
                                                  CircularProgressIndicator()),
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.error_outline,
                                      color: Colors.red))),
                  if (_uploadingImageIndex != currentIndex)
                    Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                            onTap: () => _removeImage(currentIndex),
                            child: const CircleAvatar(
                                radius: 12,
                                backgroundColor: Colors.black54,
                                child: Icon(Icons.close,
                                    color: Colors.white, size: 16)))),
                  if (_uploadingImageIndex == currentIndex)
                    Container(
                        decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(12)),
                        child: const Center(
                            child: CircularProgressIndicator(
                                strokeWidth: 3.0, color: Colors.white)))
                ]));
          }).toList())
    ]);
  }

  Widget _buildTextField(
          {required TextEditingController controller,
          required String label,
          int maxLines = 1,
          String? Function(String?)? validator}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
          validator: validator,
        ),
      );

  Widget _buildCustomAppBar(BuildContext context) => Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
            tooltip: 'กลับ',
          ),
          const SizedBox(width: 8),
          Text('แก้ไขโปรไฟล์',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ],
      );

  Widget _buildContactField() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: _buildDropdown(
                value: _selectedContactType,
                items: ['Line', 'Facebook', 'Instagram'],
                onChanged: (val) => setState(() => _selectedContactType = val),
                label: 'ช่องทาง',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
                child: _buildTextField(
                    controller: _contactValueController,
                    label: 'ID / Username')),
          ],
        ),
      );

  Widget _buildBirthdatePicker() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: TextFormField(
          controller: _birthdateController,
          readOnly: true,
          onTap: _selectDate,
          decoration: const InputDecoration(
            labelText: 'วันเกิด',
            border: OutlineInputBorder(),
            suffixIcon: Icon(Icons.calendar_today),
          ),
        ),
      );

  Widget _buildSectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
        child: Text(title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
      );

  Widget _buildDropdown(
          {required String? value,
          required List<String> items,
          String? label,
          required ValueChanged<String?> onChanged}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: DropdownButtonFormField<String>(
          value: (value != null && value.isNotEmpty && items.contains(value))
              ? value
              : null,
          items: items
              .map((item) =>
                  DropdownMenuItem<String>(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
        ),
      );

  Widget _buildLocationDropdown(
          {required String label,
          required String? value,
          required List<String> items,
          required ValueChanged<String?>? onChanged,
          required String hint}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: DropdownButtonFormField<String>(
          hint: Text(hint),
          value: (value != null && value.isNotEmpty && items.contains(value))
              ? value
              : null,
          items: items
              .map((item) =>
                  DropdownMenuItem<String>(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
          isExpanded: true,
        ),
      );
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}