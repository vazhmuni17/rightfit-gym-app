import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late Future<List<dynamic>> future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    future = GymService().myNotifications();
  }

  void _refresh() {
    setState(() {
      _load();
    });
  }

  Color typeColor(String type) {
    switch (type.toUpperCase()) {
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
        return AppColors.red;
      case 'GREETING':
        return Colors.deepPurpleAccent;
      case 'ANNOUNCEMENT':
        return Colors.purpleAccent;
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

  Future<void> _openNotification(Map<String, dynamic> item) async {
    final id = int.tryParse('${item['id']}') ?? 0;
    final isRead = item['readStatus'] == true;

    if (!isRead && id != 0) {
      try {
        await GymService().markNotificationRead(id);
      } catch (e) {
        debugPrint('Error marking notification as read: $e');
      }
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text('${item['title'] ?? 'Notification'}'),
        content: Text('${item['message'] ?? ''}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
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
    final isRead = item['readStatus'] == true;
    final timeStr = formatTime(item['createdAt']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openNotification(item),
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
                        maxLines: 2,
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
                          if (isRead)
                            const Icon(
                              Icons.check_circle_outline,
                              color: AppColors.green,
                              size: 18,
                            )
                          else
                            Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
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

          final items = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notifications (${items.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {},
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
              if (items.isEmpty)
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
                ...items.map((n) {
                  final item = Map<String, dynamic>.from(n);
                  return _notificationCard(item);
                }),
            ],
          );
        },
      ),
    );
  }
}
