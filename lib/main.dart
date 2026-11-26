import 'package:flutter/material.dart';
import 'models/todo.dart';
import 'screens/todo_screen.dart';

void main() {
  final a = Todo(userId: 1, id: 1, title: 'delectus aut autem', completed: false);
  final b = Todo(userId: 1, id: 1, title: 'delectus aut autem', completed: false);
  debugPrint('a == b: ${a == b}');
  debugPrint('json: ${a.toJson()}');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 4',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const TodoScreen(),
    );
  }
}