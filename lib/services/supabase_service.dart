import 'dart:io';
import 'package:flutter_task_app/Models/task.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  // instence/object/ตัวเเทน ชอง supabase เพื่อใช้งาน
  final supabase = Supabase.instance.client;

  // เมธอดดึงข้อมูลงานทั้งหมด
  Future<List<Task>> getTasks() async {
    final data = await supabase.from('task_tb').select('*');
    return data.map((task) => Task.fromJson(task)).toList();
  }

  // อัปโหลด task_bk
  Future<String?> uploadFile(File file) async {
    //สร้างชื่อไฟล์ใหม่ให้ไฟล์เพื่อไม่ให้ซ้ำกัน
    final filename = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';

    //อัปโหลดไฟล์ไปยัง task_bk
    await supabase.storage.from('task_bk').upload(filename, file);

    //return ค่าข้อมูลที่อยู่รูป image url ที่ได้จากการอัปโหลดไปใช้งาน
    return supabase.storage.from('task_bk').getPublicUrl(filename);
  }

  // เพิ่มข้อมูลลง task_tb
  Future insertTask(Task task) async {
    await supabase.from('task_tb').insert(task.toJson());
  }

  // เมธอดลบไฟล์ใน task_bk
  Future deleteFile(String filename) async {
    filename = filename.split('/').last;
    await supabase.storage.from('task_bk').remove([filename]);
  }

  // เเก้ไขข้อมูลใน task_tb
  Future updateTask(String id, Task task) async {
    await supabase.from('task_tb').update(task.toJson()).eq('id', id);
  }

  // ลบข้อมูลใน task_tb (แก้ให้รับแค่ id)
  Future deleteTask(String id) async {
    await supabase.from('task_tb').delete().eq('id', id);
  }
}