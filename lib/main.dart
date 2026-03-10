import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:io'; // Để kiểm tra Platform
import 'package:flutter/foundation.dart' show kIsWeb;
import 'models/task.dart';
import 'widgets/todo_item_widget.dart';

// ==========================================
// 1. SERVICE: Quản lý Thông báo
// ==========================================
class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  // Khởi tạo hệ thống thông báo
  static Future<void> init() async {
    // Cấu hình cho Android
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    // Cấu hình cho iOS (cơ bản)
    const iosSettings = DarwinInitializationSettings();

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Khởi tạo múi giờ
    tz.initializeTimeZones();

    await _notifications.initialize(settings);

    // Xin quyền trên Android 13+ (chỉ trên nền tảng không phải web)
    if (!kIsWeb && Platform.isAndroid) {
      final androidImplementation = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidImplementation?.requestNotificationsPermission();
    }
  }

  // Lên lịch thông báo
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    // Nếu thời gian đã qua thì không báo nữa
    if (scheduledTime.isBefore(DateTime.now())) return;

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(
        scheduledTime,
        tz.local,
      ), // Chuyển đổi sang múi giờ thiết bị
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'todo_channel_id',
          'Nhắc nhở công việc',
          channelDescription: 'Thông báo khi đến hạn công việc',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // Hủy thông báo (khi xóa việc hoặc đã làm xong)
  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }
}

enum TodoFilter { all, active, overdue, completed }

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;
  Color _seedColor = Colors.blue;

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  void setSeedColor(Color color) {
    setState(() {
      _seedColor = color;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: _seedColor);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo List Notification',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: colorScheme.background,
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          elevation: 2,
          surfaceTintColor: colorScheme.surfaceTint,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: colorScheme.secondary,
          foregroundColor: colorScheme.onSecondary,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.all(colorScheme.primary),
            foregroundColor: MaterialStateProperty.all(colorScheme.onPrimary),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: ButtonStyle(
            side: MaterialStateProperty.all(
              BorderSide(color: colorScheme.outline),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: colorScheme.surfaceVariant,
          selectedColor: colorScheme.primaryContainer,
          secondarySelectedColor: colorScheme.primary,
          disabledColor: colorScheme.onSurface.withOpacity(0.12),
          labelStyle: TextStyle(color: colorScheme.onSurface),
          secondaryLabelStyle: TextStyle(color: colorScheme.onPrimaryContainer),
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          brightness: Brightness.light,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
          filled: true,
          fillColor: colorScheme.surfaceVariant,
        ),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: colorScheme.onBackground,
          displayColor: colorScheme.onBackground,
        ),
      ),
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('vi')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: TodoListPage(
        onLocaleChange: setLocale,
        currentLocale: _locale,
        onThemeChange: setSeedColor,
        activeSeedColor: _seedColor,
      ),
    );
  }
}

class TodoListPage extends StatefulWidget {
  final void Function(Locale) onLocaleChange;
  final void Function(Color) onThemeChange;
  final Locale? currentLocale;
  final Color activeSeedColor;

  const TodoListPage({
    super.key,
    required this.onLocaleChange,
    required this.onThemeChange,
    this.currentLocale,
    required this.activeSeedColor,
  });

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  final List<Task> _tasks = [];
  bool _sortByTime = false;
  TodoFilter _filter = TodoFilter.all;

  void _handleAddTask(String title, String desc, DateTime? date) {
    final newTask = Task(
      id: DateTime.now().toString(),
      title: title,
      description: desc,
      deadline: date,
    );

    setState(() {
      _tasks.add(newTask);
      _sortTasks();
    });

    if (date != null) {
      NotificationService.scheduleNotification(
        id: newTask.notifId,
        title: "Đến hạn: $title",
        body: desc.isNotEmpty ? desc : "Đã đến giờ thực hiện công việc này!",
        scheduledTime: date,
      );
    }
  }

  void _deleteTask(Task task) {
    NotificationService.cancelNotification(task.notifId);

    setState(() {
      _tasks.removeWhere((t) => t.id == task.id);
    });
  }

  void _toggleTask(Task task) {
    setState(() {
      task.isCompleted = !task.isCompleted;

      if (task.isCompleted) {
        NotificationService.cancelNotification(task.notifId);
      } else if (task.deadline != null && !task.isOverdue) {
        NotificationService.scheduleNotification(
          id: task.notifId,
          title: "Đến hạn: ${task.title}",
          body: task.description.isNotEmpty
              ? task.description
              : "Đừng quên làm việc này nhé!",
          scheduledTime: task.deadline!,
        );
      }

      _sortTasks();
    });
  }

  void _sortTasks() {
    if (_sortByTime) {
      _tasks.sort((a, b) {
        if (a.deadline == null && b.deadline == null) return 0;
        if (a.deadline == null) return 1;
        if (b.deadline == null) return -1;
        return a.deadline!.compareTo(b.deadline!);
      });
      return;
    }

    _tasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      if (a.deadline == null && b.deadline == null) return 0;
      if (a.deadline == null) return 1;
      if (b.deadline == null) return -1;
      return a.deadline!.compareTo(b.deadline!);
    });
  }

  List<Task> get _filteredTasks {
    List<Task> list;
    switch (_filter) {
      case TodoFilter.active:
        list = _tasks.where((t) => !t.isCompleted && !t.isOverdue).toList();
        list.sort((a, b) {
          if (a.deadline == null && b.deadline == null) return 0;
          if (a.deadline == null) return 1;
          if (b.deadline == null) return -1;
          return a.deadline!.compareTo(b.deadline!);
        });
        return list;
      case TodoFilter.overdue:
        list = _tasks.where((t) => t.isOverdue && !t.isCompleted).toList();
        list.sort((a, b) => a.deadline!.compareTo(b.deadline!));
        return list;
      case TodoFilter.completed:
        list = _tasks.where((t) => t.isCompleted).toList();
        return list;
      case TodoFilter.all:
      default:
        return _tasks;
    }
  }

  void _toggleSortMode() {
    setState(() {
      _sortByTime = !_sortByTime;
      _sortTasks();
    });
  }

  void _openAddDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AddTaskDialog(),
    ).then((result) {
      if (result != null && result is Map) {
        _handleAddTask(
          result['title'],
          result['description'],
          result['deadline'],
        );
      }
    });
  }

  void _showDetailDialog(Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.deadline != null) ...[
              Row(
                children: [
                  const Icon(
                    Icons.notifications_active,
                    size: 20,
                    color: Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDateTime(task.deadline!),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            const Text(
              "Mô tả:",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 4),
            Text(task.description.isEmpty ? "(Không có)" : task.description),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _openEditDialog(task);
            },
            child: const Text('Chỉnh sửa'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditDialog(Task task) async {
    final result = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EditTaskDialog(task: task),
    );

    if (result != null && result is Map) {
      setState(() {
        task.title = result['title'];
        task.description = result['description'];
        task.deadline = result['deadline'];
      });

      NotificationService.cancelNotification(task.notifId);
      if (task.deadline != null && !task.isCompleted) {
        NotificationService.scheduleNotification(
          id: task.notifId,
          title: "Đến hạn: ${task.title}",
          body: task.description.isNotEmpty
              ? task.description
              : "Đừng quên làm việc này nhé!",
          scheduledTime: task.deadline!,
        );
      }

      _sortTasks();
    }
  }

  Future<void> _confirmDelete(Task task) async {
    final should = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (should == true) _deleteTask(task);
  }

  @override
  Widget build(BuildContext context) {
    final incompleteCount = _tasks.where((t) => !t.isCompleted).length;
    final filtered = _filteredTasks;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(AppLocalizations.of(context).appBarTitle),
        actions: [
          IconButton(
            icon: Icon(_sortByTime ? Icons.access_time : Icons.sort),
            tooltip: _sortByTime
                ? AppLocalizations.of(context).sortTime
                : AppLocalizations.of(context).sortDefault,
            onPressed: _toggleSortMode,
          ),
          PopupMenuButton<Color>(
            icon: const Icon(Icons.palette),
            tooltip: 'Theme color',
            onSelected: (color) => widget.onThemeChange(color),
            itemBuilder: (context) {
              final colors = {
                'Blue': Colors.blue,
                'Green': Colors.green,
                'Red': Colors.red,
                'Purple': Colors.purple,
                'Orange': Colors.orange,
                'Teal': Colors.teal,
              };
              return colors.entries.map((e) {
                return PopupMenuItem<Color>(
                  value: e.value,
                  child: Row(
                    children: [
                      Container(width: 18, height: 18, color: e.value),
                      const SizedBox(width: 8),
                      Text(e.key),
                      const Spacer(),
                      if (widget.activeSeedColor.value == e.value.value)
                        const Icon(Icons.check, size: 18),
                    ],
                  ),
                );
              }).toList();
            },
          ),
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language),
            onSelected: (locale) => widget.onLocaleChange(locale),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: const Locale('vi'),
                child: Text(AppLocalizations.of(context).langVi),
              ),
              PopupMenuItem(
                value: const Locale('en'),
                child: Text(AppLocalizations.of(context).langEn),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Text(
                  AppLocalizations.of(context).remaining(incompleteCount),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ChoiceChip(
                      label: Text(AppLocalizations.of(context).all),
                      selected: _filter == TodoFilter.all,
                      onSelected: (_) =>
                          setState(() => _filter = TodoFilter.all),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(AppLocalizations.of(context).active),
                      selected: _filter == TodoFilter.active,
                      onSelected: (_) =>
                          setState(() => _filter = TodoFilter.active),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(AppLocalizations.of(context).overdue),
                      selected: _filter == TodoFilter.overdue,
                      onSelected: (_) =>
                          setState(() => _filter = TodoFilter.overdue),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(AppLocalizations.of(context).completed),
                      selected: _filter == TodoFilter.completed,
                      onSelected: (_) =>
                          setState(() => _filter = TodoFilter.completed),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: filtered.isEmpty
          ? Center(
              child: Text(
                _tasks.isEmpty
                    ? AppLocalizations.of(context).emptyTasks
                    : AppLocalizations.of(context).noTasksFilter,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final task = filtered[index];
                return TodoItemWidget(
                  task: task,
                  showCheckbox: !task.isOverdue,
                  onToggle: () => _toggleTask(task),
                  onEdit: () => _openEditDialog(task),
                  onDelete: () => _confirmDelete(task),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddDialog,
        icon: const Icon(Icons.alarm_add),
        label: const Text("Hẹn giờ"),
      ),
    );
  }
}

class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({super.key});
  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  DateTime? _selectedDate;
  bool _titleEmpty = false;

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    if (!mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _selectedDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context).addTask),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).titleLabel,
                errorText: _titleEmpty
                    ? '${AppLocalizations.of(context).titleLabel} không được để trống'
                    : null,
              ),
              onChanged: (_) {
                if (_titleEmpty) setState(() => _titleEmpty = false);
              },
            ),
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).descLabel,
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _pickDateTime,
              icon: const Icon(Icons.notifications),
              label: Text(
                _selectedDate == null
                    ? AppLocalizations.of(context).pickReminder
                    : _formatDateTime(_selectedDate!),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context).cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_titleController.text.trim().isEmpty) {
              setState(() => _titleEmpty = true);
              return;
            }
            Navigator.pop(context, {
              'title': _titleController.text.trim(),
              'description': _descController.text.trim(),
              'deadline': _selectedDate,
            });
          },
          child: Text(AppLocalizations.of(context).save),
        ),
      ],
    );
  }
}

String _formatDateTime(DateTime dt) {
  return "${dt.hour}:${dt.minute.toString().padLeft(2, '0')} - ${dt.day}/${dt.month}/${dt.year}";
}

class EditTaskDialog extends StatefulWidget {
  final Task task;
  const EditTaskDialog({super.key, required this.task});

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<EditTaskDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  DateTime? _selectedDate;
  bool _titleEmpty = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descController = TextEditingController(text: widget.task.description);
    _selectedDate = widget.task.deadline;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    if (!mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: _selectedDate != null
          ? TimeOfDay(hour: _selectedDate!.hour, minute: _selectedDate!.minute)
          : TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _selectedDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context).editTask),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).titleLabel,
                errorText: _titleEmpty
                    ? '${AppLocalizations.of(context).titleLabel} không được để trống'
                    : null,
              ),
              onChanged: (_) {
                if (_titleEmpty) setState(() => _titleEmpty = false);
              },
            ),
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).descLabel,
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _pickDateTime,
              icon: const Icon(Icons.notifications),
              label: Text(
                _selectedDate == null
                    ? AppLocalizations.of(context).pickReminder
                    : _formatDateTime(_selectedDate!),
              ),
            ),
            if (_selectedDate != null)
              TextButton(
                onPressed: () {
                  setState(() => _selectedDate = null);
                },
                child: Text('Xóa giờ hẹn'),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context).cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_titleController.text.trim().isEmpty) {
              setState(() => _titleEmpty = true);
              return;
            }
            Navigator.pop(context, {
              'title': _titleController.text.trim(),
              'description': _descController.text.trim(),
              'deadline': _selectedDate,
            });
          },
          child: Text(AppLocalizations.of(context).save),
        ),
      ],
    );
  }
}
