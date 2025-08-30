import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';

void main() {
  runApp(const TaskPlannerApp());
}

class TaskPlannerApp extends StatelessWidget {
  const TaskPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Akıllı Görev Planlayıcısı",
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.light,
        ),
        fontFamily: "Roboto",
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.dark,
        ),
        fontFamily: "Roboto",
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      themeMode: ThemeMode.system,
      home: const TaskPlannerHome(),
    );
  }
}

enum Priority {
  onemsiz(1, "Önemsiz", Color(0xFF64B5F6)),
  dusuk(2, "Düşük", Color(0xFF4FC3F7)),
  orta(3, "Orta", Color(0xFFFFB74D)),
  yuksek(4, "Yüksek", Color(0xFFFF8A65)),
  enOnemli(5, "En Önemli", Color(0xFFE57373));

  const Priority(this.level, this.name, this.color);
  final int level;
  final String name;
  final Color color;
}

enum TaskCategory {
  gunluk("Günlük", "📅", Color(0xFF42A5F5)),
  haftalik("Haftalık", "📊", Color(0xFF66BB6A)),
  aylik("Aylık", "📈", Color(0xFFFF7043)),
  genel("Genel", "⚡", Color(0xFFAB47BC)),
  yanHedefler("Yan Hedefler", "🎯", Color(0xFF26A69A));

  const TaskCategory(this.name, this.icon, this.color);
  final String name;
  final String icon;
  final Color color;
}

class Task {
  final int id;
  final String title;
  final String description;
  final TaskCategory category;
  final Priority priority;
  final DateTime? dueDate;
  final String icon;
  final DateTime createdAt;
  bool completed;
  bool notificationSent;
  DateTime? completedAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    this.dueDate,
    required this.icon,
    DateTime? createdAt,
    this.completed = false,
    this.notificationSent = false,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    int? id,
    String? title,
    String? description,
    TaskCategory? category,
    Priority? priority,
    DateTime? dueDate,
    String? icon,
    DateTime? createdAt,
    bool? completed,
    bool? notificationSent,
    DateTime? completedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
      completed: completed ?? this.completed,
      notificationSent: notificationSent ?? this.notificationSent,
      completedAt: completed == true ? (completedAt ?? DateTime.now()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'priority': priority.name,
      'dueDate': dueDate?.toIso8601String(),
      'icon': icon,
      'createdAt': createdAt.toIso8601String(),
      'completed': completed,
      'notificationSent': notificationSent,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      category: TaskCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => TaskCategory.genel,
      ),
      priority: Priority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => Priority.orta,
      ),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      icon: json['icon'] as String? ?? "📝",
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
      completed: json['completed'] as bool? ?? false,
      notificationSent: json['notificationSent'] as bool? ?? false,
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt']) 
          : null,
    );
  }

  bool get isUrgent {
    if (dueDate == null || completed) return false;
    final now = DateTime.now();
    final diff = dueDate!.difference(now);
    return (diff.inHours <= 24 && priority.level >= 4) || 
           (diff.inHours <= 6 && priority.level >= 3);
  }

  bool get isOverdue {
    if (dueDate == null || completed) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  String get remainingTime {
    if (dueDate == null || completed) return "";
    final now = DateTime.now();
    final diff = dueDate!.difference(now);
    
    if (diff.isNegative) return "Süresi geçti!";
    
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final minutes = diff.inMinutes % 60;
    final seconds = diff.inSeconds % 60;
    
    if (days > 0) {
      return "${days}g ${hours}s";
    } else if (hours > 0) {
      return "${hours}s ${minutes}d";
    } else if (minutes > 0) {
      return "${minutes}d";
    } else if (seconds > 0) {
      return "${seconds}sn";
    } else {
      return "Son dakika!";
    }
  }

  String get formattedDueDate {
    if (dueDate == null) return "";
    return "${dueDate!.day.toString().padLeft(2, '0')}/${dueDate!.month.toString().padLeft(2, '0')}/${dueDate!.year} ${dueDate!.hour.toString().padLeft(2, '0')}:${dueDate!.minute.toString().padLeft(2, '0')}";
  }
}

class TaskPlannerHome extends StatefulWidget {
  const TaskPlannerHome({super.key});

  @override
  State<TaskPlannerHome> createState() => _TaskPlannerHomeState();
}

class _TaskPlannerHomeState extends State<TaskPlannerHome> 
    with TickerProviderStateMixin {
  late PageController _pageController;
  late Timer _countdownTimer;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;
  
  final List<Task> tasks = [];
  TaskCategory? selectedCategory;
  int currentPageIndex = 0;
  int notificationHours = 2;
  bool _isLoading = true;
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.easeInOut)
    );
    _initializeApp();
    _startCountdownTimer();
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _countdownTimer.cancel();
    _fabAnimationController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    try {
      await Future.wait([
        _loadTasks(),
        _loadSettings(),
      ]);
      
      if (tasks.isEmpty) {
        _addSampleTasks();
      }
    } catch (e) {
      debugPrint('Uygulama başlatma hatası: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _startCountdownTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        setState(() {
          // Her 30 saniyede bir UI'yı güncelle
        });
      }
    });
  }

  void addTask(Task task) {
    setState(() {
      tasks.add(task);
    });
    _saveTasks();
    _showSuccessSnackBar("Görev başarıyla eklendi!");
  }

  void updateTask(Task updatedTask) {
    setState(() {
      final index = tasks.indexWhere((t) => t.id == updatedTask.id);
      if (index != -1) {
        tasks[index] = updatedTask;
      }
    });
    _saveTasks();
    _showSuccessSnackBar("Görev güncellendi!");
  }

  void deleteTask(int id) {
    setState(() {
      tasks.removeWhere((t) => t.id == id);
    });
    _saveTasks();
    _showSuccessSnackBar("Görev silindi!");
  }

  void toggleTask(int id) {
    setState(() {
      final index = tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        final task = tasks[index];
        tasks[index] = task.copyWith(
          completed: !task.completed,
          completedAt: !task.completed ? DateTime.now() : null,
        );
      }
    });
    _saveTasks();
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = tasks.map((task) => task.toJson()).toList();
      final tasksString = jsonEncode(tasksJson);
      await prefs.setString('tasks', tasksString);
    } catch (e) {
      debugPrint('Görevler kaydedilemedi: $e');
    }
  }

  Future<void> _loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksString = prefs.getString('tasks');
      
      if (tasksString != null && tasksString.isNotEmpty) {
        final List<dynamic> tasksJson = jsonDecode(tasksString);
        final loadedTasks = tasksJson.map((json) => Task.fromJson(json)).toList();
        
        if (mounted) {
          setState(() {
            tasks.clear();
            tasks.addAll(loadedTasks);
          });
        }
      }
    } catch (e) {
      debugPrint('Görevler yüklenemedi: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('notificationHours', notificationHours);
    } catch (e) {
      debugPrint('Ayarlar kaydedilemedi: $e');
    }
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedNotificationHours = prefs.getInt('notificationHours');
      
      if (savedNotificationHours != null && mounted) {
        setState(() {
          notificationHours = savedNotificationHours;
        });
      }
    } catch (e) {
      debugPrint('Ayarlar yüklenemedi: $e');
    }
  }

  void _addSampleTasks() {
    final now = DateTime.now();
    final sampleTasks = [
      Task(
        id: now.millisecondsSinceEpoch,
        title: "Proje sunumu hazırla",
        description: "Q4 raporunu tamamla ve sunum slaytlarını hazırla",
        category: TaskCategory.gunluk,
        priority: Priority.enOnemli,
        dueDate: now.add(const Duration(hours: 2)),
        icon: "📊",
      ),
      Task(
        id: now.millisecondsSinceEpoch + 1,
        title: "Spor yapmak",
        description: "Günlük 30 dakika koşu ve fitness",
        category: TaskCategory.haftalik,
        priority: Priority.orta,
        dueDate: now.add(const Duration(days: 1)),
        icon: "🏃‍♂️",
      ),
      Task(
        id: now.millisecondsSinceEpoch + 2,
        title: "Kitap okuma",
        description: "Ayda en az 2 kitap okuma hedefi",
        category: TaskCategory.yanHedefler,
        priority: Priority.dusuk,
        dueDate: now.add(const Duration(days: 7)),
        icon: "📚",
      ),
    ];
    
    setState(() {
      tasks.addAll(sampleTasks);
    });
    _saveTasks();
  }

  List<Task> getSortedTasks() {
    List<Task> filtered = tasks;
    
    if (selectedCategory != null) {
      filtered = filtered.where((t) => t.category == selectedCategory).toList();
    }
    
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((t) => 
        t.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
        t.description.toLowerCase().contains(searchQuery.toLowerCase())
      ).toList();
    }
    
    filtered.sort((a, b) {
      if (a.completed != b.completed) {
        return a.completed ? 1 : -1;
      }
      
      if (a.isOverdue != b.isOverdue) {
        return a.isOverdue ? -1 : 1;
      }
      
      if (a.isUrgent != b.isUrgent) {
        return a.isUrgent ? -1 : 1;
      }
      
      final priorityComparison = b.priority.level.compareTo(a.priority.level);
      if (priorityComparison != 0) return priorityComparison;
      
      if (a.dueDate != null && b.dueDate != null) {
        return a.dueDate!.compareTo(b.dueDate!);
      }
      
      return 0;
    });
    return filtered;
  }

  // Eksik olan metodları ekleyelim
  void showAddTaskDialog() {
    _showTaskDialog();
  }

  void _showEditTaskDialog(Task task) {
    _showTaskDialog(task: task);
  }

  void _showDeleteTaskDialog(Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 8),
            Text("Görevi Sil"),
          ],
        ),
        content: Text("'${task.title}' görevini silmek istediğinizden emin misiniz?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          FilledButton(
            onPressed: () {
              deleteTask(task.id);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Sil", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showTaskDialog({Task? task}) {
    final isEditing = task != null;
    final titleController = TextEditingController(text: task?.title ?? '');
    final descriptionController = TextEditingController(text: task?.description ?? '');
    TaskCategory selectedCategoryLocal = task?.category ?? TaskCategory.gunluk;
    Priority selectedPriority = task?.priority ?? Priority.orta;
    DateTime? selectedDate = task?.dueDate;
    String selectedIcon = task?.icon ?? "📝";
    
    final icons = ["📝", "💼", "🏠", "🛒", "📞", "💡", "🎯", "🚗", "🏃‍♂️", "📚", "💻", "📊"];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isEditing ? "Görevi Düzenle" : "Yeni Görev Ekle"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: "Görev Başlığı",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: "Açıklama",
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<TaskCategory>(
                  value: selectedCategoryLocal,
                  decoration: const InputDecoration(
                    labelText: "Kategori",
                    border: OutlineInputBorder(),
                  ),
                  items: TaskCategory.values.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Text(category.icon),
                          const SizedBox(width: 8),
                          Text(category.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedCategoryLocal = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Priority>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: "Öncelik",
                    border: OutlineInputBorder(),
                  ),
                  items: Priority.values.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Row(
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: priority.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(priority.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedPriority = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text("Son Tarih"),
                  subtitle: Text(selectedDate != null 
                    ? "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year} ${selectedDate!.hour}:${selectedDate!.minute.toString().padLeft(2, '0')}"
                    : "Tarih seçilmedi"),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(selectedDate ?? DateTime.now()),
                      );
                      if (time != null) {
                        setState(() {
                          selectedDate = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      }
                    }
                  },
                ),
                const SizedBox(height: 16),
                const Text("İkon Seç"),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: icons.map((icon) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedIcon = icon;
                        });
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: selectedIcon == icon ? Colors.blue : Colors.grey,
                            width: selectedIcon == icon ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(icon, style: const TextStyle(fontSize: 20)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İptal"),
            ),
            FilledButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) return;
                
                final newTask = Task(
                  id: task?.id ?? DateTime.now().millisecondsSinceEpoch,
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim(),
                  category: selectedCategoryLocal,
                  priority: selectedPriority,
                  dueDate: selectedDate,
                  icon: selectedIcon,
                  createdAt: task?.createdAt ?? DateTime.now(),
                  completed: task?.completed ?? false,
                  notificationSent: task?.notificationSent ?? false,
                  completedAt: task?.completedAt,
                );
                
                if (isEditing) {
                  updateTask(newTask);
                } else {
                  addTask(newTask);
                }
                
                Navigator.pop(context);
              },
              child: Text(isEditing ? "Güncelle" : "Ekle"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).colorScheme.primaryContainer,
                Theme.of(context).colorScheme.secondaryContainer,
              ],
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Uygulama yükleniyor...", style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            currentPageIndex = index;
          });
        },
        children: [
          _buildHomePage(),
          _buildAllTasksPage(),
          _buildSettingsPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentPageIndex,
        onDestinationSelected: (index) {
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Panel',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Görevler',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ayarlar',
          ),
        ],
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _fabAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _fabAnimation.value,
            child: FloatingActionButton.extended(
              onPressed: showAddTaskDialog,
              icon: const Icon(Icons.add_task),
              label: const Text('Yeni Görev'),
              elevation: 4,
            ),
          );
        },
      ),
    );
  }

  Widget _buildHomePage() {
    final totalTasks = tasks.length;
    final completedTasks = tasks.where((t) => t.completed).length;
    final urgentTasks = tasks.where((t) => t.isUrgent && !t.completed).length;
    final overdueTasks = tasks.where((t) => t.isOverdue && !t.completed).length;
    final todayTasks = tasks.where((t) => 
      t.dueDate != null && 
      !t.completed &&
      t.dueDate!.day == DateTime.now().day &&
      t.dueDate!.month == DateTime.now().month &&
      t.dueDate!.year == DateTime.now().year
    ).length;
    
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("🎯 Akıllı Planlayıcı", 
              style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.topRight,
              colors: [
                Theme.of(context).colorScheme.primaryContainer,
                Theme.of(context).colorScheme.secondaryContainer,
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hoşgeldin mesajı
              Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.waving_hand,
                          color: Theme.of(context).colorScheme.onPrimary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Merhaba!",
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                            ),
                            Text(
                              "Bugün ${todayTasks > 0 ? '$todayTasks göreviniz' : 'hiç göreviniz yok'} var.",
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // İstatistikler
              Text(
                "📊 Genel Bakış",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(child: _buildSummaryCard("Toplam", totalTasks.toString(), Icons.task_alt, Colors.blue)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSummaryCard("Bugün", todayTasks.toString(), Icons.today, Colors.green)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildSummaryCard("Tamamlanan", completedTasks.toString(), Icons.check_circle, Colors.green)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSummaryCard("Acil", urgentTasks.toString(), Icons.priority_high, Colors.orange)),
                ],
              ),
              
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildSummaryCard("Geciken", overdueTasks.toString(), Icons.schedule, Colors.red)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSummaryCard("Aktif", "${totalTasks - completedTasks}", Icons.play_arrow, Colors.purple)),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Son görevler
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "📋 Yaklaşan Görevler",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (tasks.isNotEmpty)
                    TextButton.icon(
                      onPressed: () {
                        _pageController.animateToPage(
                          1,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      icon: const Icon(Icons.arrow_forward, size: 16),
                      label: const Text("Tümü"),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              
              ...getSortedTasks().take(5).map((task) => _buildTaskCard(task)),
              
              if (tasks.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                      style: BorderStyle.solid,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.task_alt,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Henüz görev eklenmemiş",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "İlk görevinizi eklemek için + butonuna dokunun",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAllTasksPage() {
    final sortedTasks = getSortedTasks();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("📝 Tüm Görevler", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.topRight,
              colors: [
                Theme.of(context).colorScheme.primaryContainer,
                Theme.of(context).colorScheme.secondaryContainer,
              ],
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: "Görevlerde ara...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            searchQuery = "";
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Kategori filtreleri
          Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildCategoryChip("Tümü", "📋", Colors.grey, null),
                ...TaskCategory.values.map((category) {
                  final count = tasks.where((t) => t.category == category && !t.completed).length;
                  return _buildCategoryChip("${category.name} ($count)", category.icon, category.color, category);
                }),
              ],
            ),
          ),
          
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                    Theme.of(context).colorScheme.surface,
                  ],
                ),
              ),
              child: sortedTasks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            searchQuery.isNotEmpty ? "Arama sonucu bulunamadı" : "Henüz görev yok",
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            searchQuery.isNotEmpty 
                                ? "Farklı anahtar kelimeler deneyin"
                                : "Yeni görev eklemek için + butonunu kullanın",
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: sortedTasks.length,
                      itemBuilder: (context, index) => _buildTaskCard(sortedTasks[index]),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsPage() {
    return Scaffold(
      appBar: AppBar(
        title: const Text("⚙️ Ayarlar", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.topRight,
              colors: [
                Theme.of(context).colorScheme.primaryContainer,
                Theme.of(context).colorScheme.secondaryContainer,
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.notifications_active,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "Bildirim Ayarları",
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "Görevlerden kaç saat önce hatırlatma alınacak:",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Slider(
                            value: notificationHours.toDouble(),
                            min: 1,
                            max: 24,
                            divisions: 23,
                            label: "$notificationHours saat",
                            onChanged: (value) {
                              setState(() {
                                notificationHours = value.round();
                              });
                              _saveSettings();
                            },
                          ),
                          Text(
                            "Şu anda: $notificationHours saat önceden bildirim",
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.info_outline,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "Uygulama Bilgileri",
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow("Versiyon", "1.0.0"),
                    _buildInfoRow("Toplam Görev", "${tasks.length}"),
                    _buildInfoRow("Tamamlanan", "${tasks.where((t) => t.completed).length}"),
                    _buildInfoRow("Aktif Görev", "${tasks.where((t) => !t.completed).length}"),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.delete_forever,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "Veri Yönetimi",
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _showClearDataDialog,
                        icon: const Icon(Icons.cleaning_services, color: Colors.red),
                        label: const Text("Tüm Verileri Temizle", style: TextStyle(color: Colors.red)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 8),
            Text("Dikkat!"),
          ],
        ),
        content: const Text("Tüm görevler ve ayarlar silinecek. Bu işlem geri alınamaz. Emin misiniz?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          FilledButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              setState(() {
                tasks.clear();
                notificationHours = 2;
              });
              Navigator.pop(context);
              _showSuccessSnackBar("Tüm veriler temizlendi!");
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Sil", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.1),
              color.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String name, String icon, Color color, TaskCategory? category) {
    final isSelected = selectedCategory == category;
    
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            selectedCategory = selected ? category : null;
          });
        },
        selectedColor: color.withOpacity(0.2),
        checkmarkColor: color,
        elevation: isSelected ? 2 : 0,
        shadowColor: color.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: task.isUrgent ? 4 : 2,
        color: task.completed 
            ? Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5)
            : task.isOverdue 
                ? Colors.red.withOpacity(0.1)
                : task.isUrgent 
                    ? Colors.orange.withOpacity(0.1)
                    : null,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: task.category.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                task.icon,
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              decoration: task.completed ? TextDecoration.lineThrough : null,
              color: task.completed 
                  ? Theme.of(context).colorScheme.onSurfaceVariant
                  : null,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.description.isNotEmpty)
                Text(
                  task.description,
                  style: TextStyle(
                    decoration: task.completed ? TextDecoration.lineThrough : null,
                    color: task.completed 
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.8),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: task.priority.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      task.priority.name,
                      style: TextStyle(
                        fontSize: 10,
                        color: task.priority.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: task.category.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${task.category.icon} ${task.category.name}",
                      style: TextStyle(
                        fontSize: 10,
                        color: task.category.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              if (task.dueDate != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: task.completed
                        ? Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5)
                        : task.isOverdue 
                            ? Colors.red.withOpacity(0.2)
                            : task.isUrgent 
                                ? Colors.orange.withOpacity(0.2)
                                : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 12,
                        color: task.completed
                            ? Theme.of(context).colorScheme.onSurfaceVariant
                            : task.isOverdue 
                                ? Colors.red 
                                : task.isUrgent 
                                    ? Colors.orange 
                                    : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        task.completed 
                            ? task.formattedDueDate
                            : "${task.formattedDueDate} (${task.remainingTime})",
                        style: TextStyle(
                          fontSize: 11,
                          color: task.completed
                              ? Theme.of(context).colorScheme.onSurfaceVariant
                              : task.isOverdue 
                                  ? Colors.red 
                                  : task.isUrgent 
                                      ? Colors.orange 
                                      : Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: task.completed 
                      ? Colors.green.withOpacity(0.2)
                      : task.priority.color.withOpacity(0.1),
                ),
                child: Checkbox(
                  value: task.completed,
                  onChanged: (_) => toggleTask(task.id),
                  activeColor: task.priority.color,
                  shape: const CircleBorder(),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      _showEditTaskDialog(task);
                      break;
                    case 'delete':
                      _showDeleteTaskDialog(task);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 18),
                        SizedBox(width: 12),
                        Text('Düzenle'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red, size: 18),
                        SizedBox(width: 12),
                        Text('Sil', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                  ),
                  child: Icon(
                    Icons.more_vert,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}