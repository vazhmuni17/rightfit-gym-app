import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/admin_crud_helpers.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<dynamic>> future;

  final templates = {
    '🏋️ Workout Reminder': {
      'message':
          "Hello! It's time for today's workout.\nStay consistent and complete your training.",
      'type': 'WORKOUT',
    },
    '🥗 Diet Reminder': {
      'message':
          "Please follow today's diet plan and stay hydrated.\nHealthy food leads to better results.",
      'type': 'DIET',
    },
    '💳 Membership Renewal': {
      'message':
          'Your membership will expire soon.\nPlease renew it to continue enjoying gym services.',
      'type': 'MEMBERSHIP',
    },
    '💰 Payment Reminder': {
      'message':
          'Your membership payment is pending.\nPlease complete it before the due date.',
      'type': 'PAYMENT',
    },
    '📅 Attendance Reminder': {
      'message':
          "We haven't seen you at the gym recently.\nLet's get back to your fitness routine.",
      'type': 'ATTENDANCE',
    },
    '🎉 Special Offer': {
      'message':
          'Limited Time Offer!\nGet 20% off on Annual Membership.\nVisit the front desk for details.',
      'type': 'OFFER',
    },
    '🎂 Birthday Wishes': {
      'message':
          'Happy Birthday!\nThe RightFit Gym team wishes you a healthy and successful year ahead.',
      'type': 'GREETING',
    },
    '📢 Gym Announcement': {
      'message':
          'Please note the updated gym timings this weekend.\nCheck the notice board for details.',
      'type': 'ANNOUNCEMENT',
    },
    '✍️ Custom Message': {'message': '', 'type': 'GENERAL'},
  };

  final notificationTypes = [
    'WORKOUT',
    'DIET',
    'MEMBERSHIP',
    'PAYMENT',
    'ATTENDANCE',
    'OFFER',
    'GREETING',
    'ANNOUNCEMENT',
    'GENERAL',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    future = AdminService().notifications();
  }
  void _refresh() {
    setState(() {
      _load();
    });
  }

  Future<void> _save() async {
    final userIdController = TextEditingController();
    final titleController = TextEditingController(text: '🏋️ Workout Reminder');
    final messageController = TextEditingController(
      text: templates['🏋️ Workout Reminder']!['message'],
    );
    String selectedTitle = '🏋️ Workout Reminder';
    String selectedType = 'WORKOUT';

    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isCustom = selectedTitle == '✍️ Custom Message';

            return AlertDialog(
              backgroundColor: AppColors.card,
              title: const Text('Send Notification'),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: userIdController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'User ID *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),

                      DropdownButtonFormField<String>(
                        initialValue: selectedTitle,
                        decoration: const InputDecoration(
                          labelText: 'Title *',
                          border: OutlineInputBorder(),
                        ),
                        items: templates.keys.map((title) {
                          return DropdownMenuItem(
                            value: title,
                            child: Text(title),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          final template = templates[value]!;

                          setDialogState(() {
                            selectedTitle = value;
                            selectedType = template['type']!;
                            titleController.text = value == '✍️ Custom Message'
                                ? ''
                                : value;
                            messageController.text = template['message']!;
                          });
                        },
                      ),

                      if (isCustom) ...[
                        const SizedBox(height: 14),
                        TextField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            labelText: 'Custom Title *',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],

                      const SizedBox(height: 14),
                      TextField(
                        controller: messageController,
                        maxLines: 4,
                        readOnly: !isCustom,
                        decoration: const InputDecoration(
                          labelText: 'Message *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),

                      DropdownButtonFormField<String>(
                        initialValue: selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Type *',
                          border: OutlineInputBorder(),
                        ),
                        items: notificationTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => selectedType = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                  ),
                  onPressed: () {
                    final userId =
                        int.tryParse(userIdController.text.trim()) ?? 0;
                    final title = titleController.text.trim();
                    final message = messageController.text.trim();

                    if (userId == 0 || title.isEmpty || message.isEmpty) {
                      showAppMessage(
                        context,
                        'Fill all required fields',
                        error: true,
                      );
                      return;
                    }

                    Navigator.pop(dialogContext, {
                      'userId': userId,
                      'title': title,
                      'message': message,
                      'type': selectedType,
                    });
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Send Notification'),
                ),
              ],
            );
          },
        );
      },
    );

    if (data == null) return;

    try {
      await AdminService().createNotification(data['userId'], {
        'title': data['title'],
        'message': data['message'],
        'type': data['type'],
      });

      if (!mounted) return;
      showAppMessage(context, 'Notification sent successfully');
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(
        context,
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    if (!await confirmDelete(context, '${item['title'] ?? 'notification'}')) {
      return;
    }

    try {
      await AdminService().deleteNotification(intValue(item['id']));
      if (!mounted) return;
      showAppMessage(context, 'Notification deleted');
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(
        context,
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    }
  }

  Color typeColor(String type) {
    switch (type) {
      case 'WORKOUT':
        return AppColors.green;
      case 'DIET':
        return Colors.blue;
      case 'MEMBERSHIP':
        return Colors.purple;
      case 'PAYMENT':
        return AppColors.orange;
      case 'ATTENDANCE':
        return Colors.cyan;
      case 'OFFER':
        return Colors.pink;
      default:
        return AppColors.green;
    }
  }

  String formatTime(dynamic value) {
    if (value == null) return '';
    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    final diff = DateTime.now().difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hour ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';

    return '${date.day}/${date.month}/${date.year}';
  }

  IconData typeIcon(String type) {
    switch (type.toUpperCase()) {
      case 'WORKOUT':
        return Icons.fitness_center;
      case 'DIET':
        return Icons.apple;
      case 'MEMBERSHIP':
        return Icons.credit_card;
      case 'PAYMENT':
        return Icons.paid;
      case 'ATTENDANCE':
        return Icons.calendar_month;
      case 'OFFER':
        return Icons.celebration;
      default:
        return Icons.notifications;
    }
  }

  Widget _notificationCard(Map<String, dynamic> item) {
    final title = '${item['title'] ?? 'Notification'}';
    final message = '${item['message'] ?? ''}';
    final type = '${item['type'] ?? 'GENERAL'}';
    final timeStr = formatTime(item['createdAt']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  typeIcon(type),
                  color: AppColors.orange,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            type.toUpperCase(),
                            style: TextStyle(
                              color: typeColor(type),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        message,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            timeStr.isEmpty ? 'Just now' : timeStr,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                            ),
                          ),
                          InkWell(
                            onTap: () => _delete(item),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(
                                Icons.delete,
                                color: AppColors.red,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const ApiLoading();
          }
          if (snapshot.hasError) {
            return ApiError(error: snapshot.error, onRetry: _refresh);
          }

          final rows = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notifications (${rows.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.send, size: 14),
                    label: const Text('Send', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (rows.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 50),
                    child: Text(
                      'No notifications found',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                )
              else
                ...rows.map((r) {
                  final item = Map<String, dynamic>.from(r);
                  return _notificationCard(item);
                }),
            ],
          );
        },
      ),
    );
  }
}
