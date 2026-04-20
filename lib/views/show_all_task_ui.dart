import 'package:flutter/material.dart';
import 'package:flutter_task_app/Models/task.dart';
import 'package:flutter_task_app/services/supabase_service.dart';
import 'package:flutter_task_app/views/add_task_ui.dart';
import 'package:flutter_task_app/views/update_delete_task_ui.dart';

class ShowAllTaskUi extends StatefulWidget {
  const ShowAllTaskUi({super.key});

  @override
  State<ShowAllTaskUi> createState() => _ShowAllTaskUiState();
}

class _ShowAllTaskUiState extends State<ShowAllTaskUi> {
  final service = SupabaseService();
  List<Task> tasks = [];

  void loadTasks() async {
    final data = await service.getTasks();
    setState(() {
      tasks = data;
    });
  }

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text(
          'Task Na Ja V1',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTaskUi(),
            ),
          ).then((value) {
            loadTasks(); // refresh หลังเพิ่ม task
          });
        },
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Column(
        children: [
          const SizedBox(height: 40),
          Image.asset(
            'assets/images/logo.png',
            width: 180,
            height: 180,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 20),

          // ส่วนของ ListView แสดงข้อมูล task_tb จาก Supabase
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UpdateDeleteTaskUi(
                            task: tasks[index],
                          ),
                        ),
                      ).then((value) {
                        loadTasks(); // refresh หลัง update/delete task
                      });
                    },
                    leading: (tasks[index].task_image_url != null && tasks[index].task_image_url != "")
                        ? Image.network(
                            tasks[index].task_image_url!,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            'assets/images/logo.png',
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                    title: Text(
                      'งาน: ${tasks[index].task_name ?? ""}',
                    ),
                    subtitle: Text(
                      'สถานะ: ${tasks[index].task_status == true ? 'สําเร็จ' : 'ยังไม่สําเร็จ'}',
                    ),
                    trailing: const Icon(
                      Icons.info,
                      color: Colors.red,
                    ),
                    tileColor: index % 2 == 0 ? Colors.green[50] : Colors.green,
                    contentPadding: const EdgeInsets.all(10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}