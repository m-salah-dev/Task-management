import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:user_directory/models/user_model.dart';

class TaskManagementService {
  final List<TaskItem> _tasks = [];

  List<TaskItem> get tasks => _tasks;

  Future<List<UserItem>> fetchUsers() async {
    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/users'),
    );

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => UserItem.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }

  void addTask(String title, UserItem user) {
    _tasks.add(TaskItem(title: title, userId: user.id, userName: user.name));
  }

  void toggleTask(int index) {
    _tasks[index].done = !_tasks[index].done;
  }

  void deleteTask(int index) {
    _tasks.removeAt(index);
  }

  void deleteTasksByUserId(int userId) {
    _tasks.removeWhere((task) => task.userId == userId);
  }

  int get totalCount => _tasks.length;
  int get doneCount => _tasks.where((task) => task.done).length;
}
