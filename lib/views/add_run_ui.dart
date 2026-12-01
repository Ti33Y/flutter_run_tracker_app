
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';

class AddRunUi extends StatefulWidget {
  const AddRunUi({super.key});

  @override
  State<AddRunUi> createState() => _AddRunUiState();
}

class _AddRunUiState extends State<AddRunUi> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController =
      TextEditingController();
  final TextEditingController distanceController =
      TextEditingController();
  final TextEditingController timeController =
      TextEditingController();

  DateTime? selectedDate;
  Uint8List? imageBytes;

  Future<void> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        imageBytes = bytes;
      });
    }
  }

  void showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('ถ่ายภาพ'),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('เลือกรูปภาพ'),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> selectDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  void saveRun() {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาเลือกวันที่')),
      );
      return;
    }

    final Map<String, dynamic> runData = {
      'name': nameController.text.trim(),
      'date': selectedDate!.toIso8601String(),
      'distance': double.parse(distanceController.text),
      'time': timeController.text.trim(),
      'imageBytes': imageBytes,
    };

    Navigator.pop(context, runData);
  }

  @override
  void dispose() {
    nameController.dispose();
    distanceController.dispose();
    timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text(
          'Run Tracker (เพิ่ม/บันทึก)',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_outlined,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),

              // รูปภาพการวิ่ง
              GestureDetector(
                onTap: showImagePicker,
                child: Container(
                  width: 130,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: imageBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(
                            imageBytes!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FaIcon(
                              FontAwesomeIcons.cameraRetro,
                              size: 55,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 5),
                            Text(
                              'เลือกรูปภาพ',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 25),

              // ชื่อการวิ่ง
              buildLabel('ชื่อการวิ่ง'),
              TextFormField(
                controller: nameController,
                decoration: inputDecoration('กรุณากรอกชื่อการวิ่ง'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณากรอกชื่อการวิ่ง';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              // วันที่
              buildLabel('วันที่วิ่ง'),
              InkWell(
                onTap: selectDate,
                child: InputDecorator(
                  decoration: inputDecoration('เลือกวันที่'),
                  child: Text(
                    selectedDate == null
                        ? 'เลือกวันที่'
                        : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ระยะทาง
              buildLabel('ระยะทาง'),
              TextFormField(
                controller: distanceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: inputDecoration('ระยะทาง (กิโลเมตร)'),
                validator: (value) {
                  final distance = double.tryParse(value ?? '');
                  if (distance == null || distance <= 0) {
                    return 'กรุณากรอกระยะทางให้ถูกต้อง';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              // เวลา
              buildLabel('เวลาในการวิ่ง'),
              TextFormField(
                controller: timeController,
                decoration: inputDecoration('เช่น 30 นาที หรือ 01:30:00'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณากรอกเวลาในการวิ่ง';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // ปุ่มบันทึก
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveRun,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('บันทึกข้อมูล'),
                ),
              ),

              const SizedBox(height: 8),

              // ปุ่มยกเลิก
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('ยกเลิก'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text(
          text,
          style: const TextStyle(fontSize: 13),
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      border: const OutlineInputBorder(),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
    );
  }
}
