// lib/widgets/filter_modal.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FilterModal extends StatefulWidget {
  // -----!! จุดแก้ไขที่ 1: เพิ่ม Constructor เพื่อรับค่าเริ่มต้น !!-----
  final Map<String, String?> initialFilters;

  const FilterModal({
    Key? key,
    required this.initialFilters, // ทำให้ต้องส่งค่าเข้ามาเสมอ
  }) : super(key: key);

  @override
  _FilterModalState createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  List<dynamic> _locationData = [];
  List<String> _provinces = ['ทุกจังหวัด'];
  String? _selectedProvince, _selectedDistrict, _selectedSubdistrict, _selectedGender, _selectedIncome;
  List<String> _availableDistricts = [], _availableSubdistricts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLocationDataAndInitializeState();
  }

  // -----!! จุดแก้ไขที่ 2: เปลี่ยนชื่อฟังก์ชันและเพิ่ม Logic การตั้งค่าเริ่มต้น !!-----
  Future<void> _loadLocationDataAndInitializeState() async {
    try {
      final String response = await rootBundle.loadString('assets/thailand_locations.json');
      final data = await json.decode(response);
      if (!mounted) return;

      setState(() {
        _locationData = data;
        _provinces = ['ทุกจังหวัด', ..._locationData.map((p) => p['name_th'].toString()).toList()];

        // --- ตั้งค่าเริ่มต้นจาก initialFilters ที่ส่งเข้ามา ---
        _selectedProvince = widget.initialFilters['province'] ?? 'ทุกจังหวัด';
        _selectedDistrict = widget.initialFilters['district'] ?? 'ทุกอำเภอ';
        _selectedSubdistrict = widget.initialFilters['subdistrict'] ?? 'ทุกตำบล';
        _selectedGender = widget.initialFilters['gender'] ?? 'ทั้งหมด';
        _selectedIncome = widget.initialFilters['income'] ?? 'ทั้งหมด';
        
        // --- อัปเดต Dropdown ที่ขึ้นต่อกันให้ถูกต้องตามค่าเริ่มต้น ---
        // 1. อัปเดตอำเภอตามจังหวัดที่เลือกไว้
        if (_selectedProvince != null && _selectedProvince != 'ทุกจังหวัด') {
          var provinceData = _locationData.firstWhere((p) => p['name_th'] == _selectedProvince, orElse: () => null);
          if (provinceData != null && provinceData['amphure'] != null) {
            _availableDistricts = ['ทุกอำเภอ', ...provinceData['amphure'].map((a) => a['name_th'].toString()).toList()];
          }
        } else {
           _availableDistricts = ['ทุกอำเภอ'];
        }

        // 2. อัปเดตตำบลตามอำเภอที่เลือกไว้
        if (_selectedDistrict != null && _selectedDistrict != 'ทุกอำเภอ' && _selectedProvince != 'ทุกจังหวัด') {
          var provinceData = _locationData.firstWhere((p) => p['name_th'] == _selectedProvince, orElse: () => null);
          if(provinceData != null) {
            var districtData = provinceData['amphure'].firstWhere((a) => a['name_th'] == _selectedDistrict, orElse: () => null);
            if (districtData != null && districtData['tambon'] != null) {
              _availableSubdistricts = ['ทุกตำบล', ...districtData['tambon'].map((t) => t['name_th'].toString()).toList()];
            }
          }
        } else {
           _availableSubdistricts = ['ทุกตำบล'];
        }
        
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  // ฟังก์ชัน _resetFilters ยังคงมีไว้สำหรับปุ่ม "ล้างค่า"
  void _resetFilters() {
    setState(() {
      _selectedProvince = 'ทุกจังหวัด';
      _selectedDistrict = 'ทุกอำเภอ';
      _selectedSubdistrict = 'ทุกตำบล';
      _selectedGender = 'ทั้งหมด';
      _selectedIncome = 'ทั้งหมด';
      _availableDistricts = ['ทุกอำเภอ'];
      _availableSubdistricts = ['ทุกตำบล'];
    });
  }

  // ... โค้ดส่วนที่เหลือของ FilterModal (onProvinceChanged, onDistrictChanged, build, etc.) เหมือนเดิมทุกประการ ...
  // (สามารถคัดลอกส่วนที่เหลือจากไฟล์เดิมของคุณมาวางต่อได้เลย)
  void _onProvinceChanged(String? newProvince) {
    setState(() {
      _selectedProvince = newProvince; _selectedDistrict = 'ทุกอำเภอ'; _selectedSubdistrict = 'ทุกตำบล';
      _availableSubdistricts = ['ทุกตำบล'];
      if (newProvince != null && newProvince != 'ทุกจังหวัด') {
        var provinceData = _locationData.firstWhere((p) => p['name_th'] == newProvince, orElse: () => null);
        if (provinceData != null && provinceData['amphure'] != null) {
          _availableDistricts = ['ทุกอำเภอ', ...provinceData['amphure'].map((a) => a['name_th'].toString()).toList()];
        } else { _availableDistricts = ['ทุกอำเภอ']; }
      } else { _availableDistricts = ['ทุกอำเภอ']; }
    });
  }

  void _onDistrictChanged(String? newDistrict) {
    setState(() {
      _selectedDistrict = newDistrict; _selectedSubdistrict = 'ทุกตำบล';
      if (newDistrict != null && newDistrict != 'ทุกอำเภอ' && _selectedProvince != 'ทุกจังหวัด') {
        var provinceData = _locationData.firstWhere((p) => p['name_th'] == _selectedProvince, orElse: () => null);
        if (provinceData != null) {
          var districtData = provinceData['amphure'].firstWhere((a) => a['name_th'] == newDistrict, orElse: () => null);
          if (districtData != null && districtData['tambon'] != null) {
            _availableSubdistricts = ['ทุกตำบล', ...districtData['tambon'].map((t) => t['name_th'].toString()).toList()];
          } else { _availableSubdistricts = ['ทุกตำบล']; }
        }
      } else { _availableSubdistricts = ['ทุกตำบล']; }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('คัดกรอง / ค้นหา', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context), tooltip: 'ปิด'),
              ],
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildDropdown(label: 'จังหวัด', icon: Icons.map_outlined, items: _provinces, selectedValue: _selectedProvince, onChanged: _onProvinceChanged),
                    Row(
                      children: [
                        Expanded(child: _buildDropdown(label: 'อำเภอ', icon: Icons.location_city_outlined, items: _availableDistricts, selectedValue: _selectedDistrict, onChanged: _onDistrictChanged)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildDropdown(label: 'ตำบล', icon: Icons.pin_drop_outlined, items: _availableSubdistricts, selectedValue: _selectedSubdistrict, onChanged: (val) => setState(() => _selectedSubdistrict = val))),
                      ],
                    ),
                    Row(
                      children: [
                         Expanded(child: _buildDropdown(label: 'เพศ', icon: Icons.wc_outlined, items: ['ทั้งหมด', 'ชาย', 'หญิง', 'LGBT'], selectedValue: _selectedGender, onChanged: (val) => setState(() => _selectedGender = val))),
                         const SizedBox(width: 12),
                         Expanded(
                           child: _buildDropdown(
                             label: 'ค่าเลี้ยงดู',
                             icon: Icons.wallet_outlined,
                             items: [
                               'ทั้งหมด',
                               '5,000-10,000',
                               '10,001-20,000',
                               '20,001-30,000',
                               '30,001-50,000',
                               '50,001-80,000',
                               '80,001-100,000',
                               '100,000+'
                             ],
                             selectedValue: _selectedIncome,
                             onChanged: (val) => setState(() => _selectedIncome = val)
                           )
                         ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required List<String> items,
    required String? selectedValue,
    required ValueChanged<String?> onChanged,
  }) {
    final isSelectedValueValid = selectedValue != null && items.toSet().contains(selectedValue);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: DropdownButtonFormField<String>(
        value: isSelectedValueValid ? selectedValue : items.first,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.grey[700]),
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        isExpanded: true,
        menuMaxHeight: MediaQuery.of(context).size.height * 0.4,
        items: items.toSet().toList().map((String value) {
          bool isSelected = value == selectedValue;
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.grey[800] : Colors.black87,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildBottomBar() {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: _resetFilters,
                  child: const Text('ล้างค่า'),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final filterResult = {
                      'province': _selectedProvince,
                      'district': _selectedDistrict,
                      'subdistrict': _selectedSubdistrict,
                      'gender': _selectedGender,
                      'income': _selectedIncome,
                    };
                    Navigator.pop(context, filterResult);
                  },
                  child: const Text('ค้นหา', style: TextStyle(fontSize: 16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}