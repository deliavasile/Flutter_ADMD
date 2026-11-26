import 'package:flutter/material.dart';
import '../api/todo_api.dart';
import '../models/todo.dart';

class TodoTile extends StatelessWidget {
  final Todo todo;
  final ValueChanged<bool?> onChanged;

  const TodoTile({super.key, required this.todo, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: CheckboxListTile(
        value: todo.completed,
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.completed ? TextDecoration.lineThrough : null,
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
  final _api = TodoApi();
  final _items = <Todo>[];
  final _log = <String>[];
  final _input = TextEditingController();
  bool _loading = false;
  String? _error;
  int _nextId = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _addLog(String message) {
    if (!mounted) return;
    setState(() => _log.add(message));
  }

  Future<void> _load({String path = '/todos'}) async {
    setState(() {
      _loading = true;
      _error = null;
      _log.clear();
    });
    try {
      final todos = await _api.fetchTodos(path: path, onLog: _addLog);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(todos);
        _nextId = todos.fold<int>(0, (m, t) => t.id > m ? t.id : m) + 1;
        _log.add('Loaded ${todos.length} todos');
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Load failed after all attempts';
        _loading = false;
      });
    }
  }

  int _doneCount() => _items.where((t) => t.completed).length;

  void _add() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.insert(
        0,
        Todo(userId: 1, id: _nextId++, title: text, completed: false),
      );
    });
    _input.clear();
  }

  void _toggle(Todo todo, bool? value) {
    final i = _items.indexWhere((t) => t.id == todo.id);
    if (i == -1) return;
    setState(() {
      _items[i] = Todo(
        userId: todo.userId,
        id: todo.id,
        title: todo.title,
        completed: value ?? false,
      );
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
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Lab 4 (${_doneCount()}/${_items.length})'),
        actions: [
          IconButton(
            tooltip: 'Reload',
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : () => _load(),
          ),
          IconButton(
            tooltip: 'Test invalid path',
            icon: const Icon(Icons.bug_report),
            onPressed: _loading ? null : () => _load(path: '/nope'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(_error!, style: TextStyle(color: scheme.error)),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, i) {
                final todo = _items[i];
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
          ),
          if (_log.isNotEmpty)
            Container(
              width: double.infinity,
              height: 150,
              color: scheme.surfaceContainerHighest,
              padding: const EdgeInsets.all(8),
              child: ListView(
                children: [
                  for (final line in _log)
                    Text(
                      line,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}