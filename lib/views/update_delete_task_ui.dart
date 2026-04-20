import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_task_app/Models/task.dart';
import 'package:flutter_task_app/services/supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class UpdateDeleteTaskUi extends StatefulWidget {
  final Task task;

  const UpdateDeleteTaskUi({super.key, required this.task});

  @override
  State<UpdateDeleteTaskUi> createState() => _UpdateDeleteTaskUiState();
}

class _UpdateDeleteTaskUiState extends State<UpdateDeleteTaskUi> {
  TextEditingController taskNameCtrl = TextEditingController();
  TextEditingController taskWhereCtrl = TextEditingController();
  TextEditingController taskPersonCtrl = TextEditingController();
  TextEditingController taskDueDateCtrl = TextEditingController();
  
  bool taskStatus = false;
  String? taskImageUrl = '';
  File? file;

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() {
        file = File(picked.path);
      });
    }
  }

  DateTime? selectedDate;
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
        taskDueDateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> update() async {
    if (taskNameCtrl.text.isEmpty ||
        taskWhereCtrl.text.isEmpty ||
        taskPersonCtrl.text.isEmpty ||
        taskDueDateCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาป้อนข้อมูลให้ครบทุกช่อง'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final service = SupabaseService();

    if (file != null) {
      if (widget.task.task_image_url != null && widget.task.task_image_url != '') {
        await service.deleteFile(widget.task.task_image_url!);
      }
      taskImageUrl = await service.uploadFile(file!);
    }

    final updatedTask = Task(
      task_name: taskNameCtrl.text,
      task_where: taskWhereCtrl.text,
      task_person: int.tryParse(taskPersonCtrl.text) ?? 1, 
      task_status: taskStatus,
      task_duedate: taskDueDateCtrl.text, 
      task_image_url: taskImageUrl ?? '', 
    );
    
    await service.updateTask(widget.task.id!, updatedTask);
    
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('แก้ไขข้อมูลสำเร็จ'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
    Navigator.pop(context);
  }

  Future<void> delete() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: const Text('คุณต้องการลบข้อมูลนี้หรือไม่?'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext); // ปิด dialog
            }, 
            child: const Text('ยกเลิก')
          ),
          ElevatedButton(
            onPressed: () async {
              final service = SupabaseService();
              await service.deleteTask(widget.task.id!); 
              
              if (!mounted) return;
              Navigator.pop(dialogContext); // ปิด dialog
              Navigator.pop(context); // ปิดหน้าแก้ไขกลับไปหน้าแรก
            }, 
            child: const Text('ยืนยัน')
          ),
        ]
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    taskNameCtrl.text = widget.task.task_name ?? '';
    taskWhereCtrl.text = widget.task.task_where ?? '';
    taskPersonCtrl.text = widget.task.task_person?.toString() ?? '1';
    taskStatus = widget.task.task_status ?? false;
    taskDueDateCtrl.text = widget.task.task_duedate ?? '';
    taskImageUrl = widget.task.task_image_url ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.green,
          title: const Text(
            'Task Krub V1 (เเก้ไข/ลบ)',
            style: TextStyle(color: Colors.white),
          ),
          centerTitle: true,
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
            ),
          )),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 30, left: 45, right: 45, bottom: 50),
          child: Center(
            child: Column(
              children: [
                InkWell(
                  onTap: () {
                    pickImage();
                  },
                  child: file != null
                      ? Image.file(
                          file!,
                          width: 150,
                          height: 150,
                          fit: BoxFit.cover,
                        )
                      : (taskImageUrl != null && taskImageUrl!.isNotEmpty)
                          ? Image.network(
                              taskImageUrl!,
                              width: 150,
                              height: 150,
                              fit: BoxFit.cover,
                            )
                          : Image.asset(
                              'assets/images/logo.png',
                              width: 150,
                              height: 150,
                              fit: BoxFit.cover,
                            ),
                ),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('ทำอะไร', style: TextStyle(fontSize: 18)),
                ),
                TextField(
                  controller: taskNameCtrl,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    hintText: 'เช่น ซักผ้า, ซ่อมหลอดไฟ',
                  ),
                ),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('ทำที่ไหน', style: TextStyle(fontSize: 18)),
                ),
                TextField(
                  controller: taskWhereCtrl,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    hintText: 'เช่น บ้าน, ที่ทำงาน',
                  ),
                ),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('ทำกันกี่คน', style: TextStyle(fontSize: 18)),
                ),
                TextField(
                  controller: taskPersonCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    hintText: 'เช่น 2, 5',
                  ),
                ),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('ทำเสร็จหรือยัง', style: TextStyle(fontSize: 18)),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          taskStatus = true;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            taskStatus == true ? Colors.green : Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5.0),
                        ),
                        fixedSize: Size(MediaQuery.of(context).size.width * 0.35, 50),
                      ),
                      child: const Text('เสร็จแล้ว', style: TextStyle(color: Colors.white)),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          taskStatus = false;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            taskStatus == false ? Colors.green : Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5.0),
                        ),
                        fixedSize: Size(MediaQuery.of(context).size.width * 0.35, 50),
                      ),
                      child: const Text('ยังไม่เสร็จ', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('เสร็จเมื่อไหร่', style: TextStyle(fontSize: 18)),
                ),
                TextField(
                  controller: taskDueDateCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    hintText: 'เช่น 2020-01-31',
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  onTap: () {
                    pickDate();
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: update,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    fixedSize: Size(MediaQuery.of(context).size.width, 50),
                  ),
                  child: const Text("บันทึกเเก้ไข", style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: delete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    fixedSize: Size(MediaQuery.of(context).size.width, 50),
                  ),
                  child: const Text("ลบ", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}