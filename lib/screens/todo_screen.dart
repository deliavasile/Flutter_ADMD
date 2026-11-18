import 'package:flutter/material.dart';

class Todo {
  final int id;
  final String title;
  bool done;

  Todo({required this.id, required this.title, this.done = false});
}

class TodoTile extends StatelessWidget {
  final Todo todo;
  final ValueChanged<bool?> onChanged;

  const TodoTile({super.key, required this.todo, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: CheckboxListTile(
        value: todo.done,
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.done ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
    );
  }
}

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final _items = <Todo>[];
  final _input = TextEditingController();
  int _nextId = 0;
  String? _filter;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }
  //bug1
  int _doneCount() {
    var done = 0;
    //for (var i = 0; i <= _items.length; i++) {
    for (var i = 0; i < _items.length; i++) {
      done += _items[i].done ? 1 : 0;
    }
    return done;
  }

  void _add() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.add(Todo(id: _nextId++, title: text));
    });
    _input.clear();
  }
  //bug 2 without setState
  void _toggle(Todo todo, bool? value) {
    setState(() {
    todo.done = value ?? false;
    });
  }


  void _remove(Todo todo) {
    final index = _items.indexWhere((t) => t.id == todo.id);
    if (index == -1) return;
    setState(() {
      _items.removeAt(index);
    });
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('"${todo.title}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _items.insert(
                index > _items.length ? _items.length : index,
                todo,
              );
            });
          },
        ),
      ),
    );
  }

  void _showAddDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New todo'),
        content: TextField(
          controller: _input,
          autofocus: true,
          onSubmitted: (_) {
            _add();
            Navigator.pop(dialogContext);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _input.clear();
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _add();
              Navigator.pop(dialogContext);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    //bug3
    //final visible = _items.where((t) => t.title.contains(_filter!)).toList();

        final f = _filter;
        final visible = (f == null || f.isEmpty)
        ? _items : _items.where((t) => t.title.toLowerCase().contains(f.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Lab 3 (${_doneCount()}/${_items.length})'),),
      body: ListView.builder(
        //bug3
        /*itemCount: _items.length,
        itemBuilder: (context, i) {
          final todo = _items[i];*/
        itemCount: visible.length,
        itemBuilder: (context, i) {
          final todo = visible[i];
          return Dismissible(
            key: ValueKey(todo.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => _remove(todo),
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            child: TodoTile(
              todo: todo,
              onChanged: (value) => _toggle(todo, value),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}