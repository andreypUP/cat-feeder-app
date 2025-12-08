import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'dart:async';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cat Feeder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const CatFeederHome(),
    );
  }
}

class CatFeederHome extends StatefulWidget {
  const CatFeederHome({super.key});

  @override
  State<CatFeederHome> createState() => _CatFeederHomeState();
}

class _CatFeederHomeState extends State<CatFeederHome> {
  final DatabaseReference _database = FirebaseDatabase.instance.ref('cat_feeder');
  bool _isFeedButtonDisabled = false;
  int _countdown = 0;
  Timer? _countdownTimer;

  Map<String, dynamic> _schedules = {};
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _listenToSchedules();
    _listenToHistory();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _listenToSchedules() {
    _database.child('schedules').onValue.listen((event) {
      if (event.snapshot.value != null) {
        setState(() {
          _schedules = Map<String, dynamic>.from(event.snapshot.value as Map);
        });
      }
    });
  }

  void _listenToHistory() {
    _database.child('history').onValue.listen((event) {
      if (event.snapshot.value != null) {
        final historyMap = Map<String, dynamic>.from(event.snapshot.value as Map);
        final historyList = historyMap.entries.map((entry) {
          return {
            'id': entry.key,
            ...Map<String, dynamic>.from(entry.value as Map),
          };
        }).toList();

        // Sort by timestamp descending
        historyList.sort((a, b) =>
          (b['timestamp'] as String).compareTo(a['timestamp'] as String)
        );

        setState(() {
          _history = historyList;
        });
      }
    });
  }

  Future<void> _feedNow() async {
    if (_isFeedButtonDisabled) return;

    setState(() {
      _isFeedButtonDisabled = true;
      _countdown = 5;
    });

    // Set feed_now to true in Firebase
    await _database.child('feeder_control/feed_now').set(true);

    // Start countdown
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _countdown--;
        if (_countdown <= 0) {
          _isFeedButtonDisabled = false;
          timer.cancel();
        }
      });
    });

    // Reset feed_now after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      _database.child('feeder_control/feed_now').set(false);
    });
  }

  Future<void> _toggleSchedule(String scheduleId, bool currentState) async {
    await _database.child('schedules/$scheduleId/isEnabled').set(!currentState);
  }

  Future<void> _addSchedule() async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      final TextEditingController labelController = TextEditingController();

      if (!mounted) return;

      final String? label = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Schedule Label'),
          content: TextField(
            controller: labelController,
            decoration: const InputDecoration(
              hintText: 'e.g., Morning Feed',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, labelController.text),
              child: const Text('Add'),
            ),
          ],
        ),
      );

      if (label != null && label.isNotEmpty) {
        final now = DateTime.now();
        final scheduleTime = DateTime(
          now.year,
          now.month,
          now.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        final scheduleId = 'schedule_${DateTime.now().millisecondsSinceEpoch}';
        await _database.child('schedules/$scheduleId').set({
          'time': scheduleTime.toString().substring(0, 16),
          'isEnabled': true,
          'label': label,
          'created_at': DateTime.now().toString().substring(0, 16),
        });
      }
    }
  }

  Future<void> _deleteSchedule(String scheduleId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Schedule'),
        content: const Text('Are you sure you want to delete this schedule?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _database.child('schedules/$scheduleId').remove();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.pets, size: 28),
            SizedBox(width: 12),
            Text('Cat Feeder', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Feed Now Card
            _buildFeedNowCard(),

            const SizedBox(height: 24),

            // Schedules Section
            _buildSchedulesSection(),

            const SizedBox(height: 24),

            // History Section
            _buildHistorySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedNowCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.secondaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.food_bank_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Feed Your Cat',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the button below to dispense food',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                onPressed: _isFeedButtonDisabled ? null : _feedNow,
                icon: Icon(
                  _isFeedButtonDisabled ? Icons.timer : Icons.restaurant,
                  size: 28,
                ),
                label: Text(
                  _isFeedButtonDisabled
                    ? 'Wait $_countdown seconds...'
                    : 'Feed Now',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: _isFeedButtonDisabled
                    ? Colors.grey
                    : Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSchedulesSection() {
    final sortedSchedules = _schedules.entries.toList()
      ..sort((a, b) {
        final aTime = (a.value as Map)['time'] as String;
        final bTime = (b.value as Map)['time'] as String;
        return aTime.compareTo(bTime);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.schedule, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Feeding Schedules',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            IconButton.filled(
              onPressed: _addSchedule,
              icon: const Icon(Icons.add),
              tooltip: 'Add Schedule',
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (sortedSchedules.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.event_busy, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      'No schedules yet',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap the + button to add one',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...sortedSchedules.map((entry) {
            final schedule = Map<String, dynamic>.from(entry.value as Map);
            final isEnabled = schedule['isEnabled'] as bool;
            final time = schedule['time'] as String;
            final label = schedule['label'] as String;

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isEnabled
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Colors.grey[300],
                  child: Icon(
                    Icons.alarm,
                    color: isEnabled
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey[600],
                  ),
                ),
                title: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  time.substring(11),
                  style: TextStyle(
                    color: isEnabled ? Colors.black87 : Colors.grey,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: isEnabled,
                      onChanged: (value) => _toggleSchedule(entry.key, isEnabled),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.red[400],
                      onPressed: () => _deleteSchedule(entry.key),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Feeding History',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (_history.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      'No feeding history yet',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _history.length > 10 ? 10 : _history.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final log = _history[index];
                final timestamp = log['timestamp'] as String;
                final action = log['action'] as String;
                final status = log['status'] as String;
                final label = log['label'] as String?;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: status == 'Success'
                      ? Colors.green[100]
                      : Colors.red[100],
                    child: Icon(
                      status == 'Success' ? Icons.check : Icons.error_outline,
                      color: status == 'Success' ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Text(
                    label ?? action,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(timestamp),
                  trailing: Chip(
                    label: Text(
                      action,
                      style: const TextStyle(fontSize: 11),
                    ),
                    backgroundColor: action.contains('Manual')
                      ? Colors.blue[100]
                      : Colors.orange[100],
                    visualDensity: VisualDensity.compact,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
