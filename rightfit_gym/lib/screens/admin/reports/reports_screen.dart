import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/admin_crud_helpers.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late Future<List<dynamic>> future;
  String selectedCategory = 'All Reports';
  final categories = ['All Reports', 'Members', 'Attendance', 'Finance'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    future = AdminService().reports();
  }
  void _refresh() {
    setState(() {
      _load();
    });
  }

  Future<void> _addReport() async {
    final data = await showCrudForm(
      context,
      title: 'Add Report',
      fields: [
        CrudField(key: 'name', label: 'Report Name'),
        CrudField(key: 'description', label: 'Description'),
        CrudField(
          key: 'type',
          label: 'Category',
          initial: 'MEMBERS',
          options: const ['MEMBERS', 'ATTENDANCE', 'FINANCE', 'MEMBERSHIP'],
        ),
        CrudField(
          key: 'status',
          label: 'Status',
          initial: 'Completed',
          options: const ['Completed', 'In Progress', 'Failed'],
        ),
      ],
    );
    if (data == null) return;

    try {
      await AdminService().createReport(data);
      if (!mounted) return;
      showAppMessage(context, 'Report added successfully');
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  Future<void> _deleteReport(int id, String name) async {
    if (!await confirmDelete(context, name)) return;
    try {
      await AdminService().deleteReport(id);
      if (!mounted) return;
      showAppMessage(context, 'Report deleted');
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Reports', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: ElevatedButton.icon(
              onPressed: _addReport,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Report', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const TextField(
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search reports...',
                        hintStyle: TextStyle(color: AppColors.muted),
                        prefixIcon: Icon(Icons.search, color: AppColors.muted),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.tune, color: Colors.white, size: 20),
                ),
              ],
            ),
          ),

          // Categories
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: categories.map((cat) {
                final isSelected = selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.orange : AppColors.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: isSelected ? AppColors.orange : AppColors.border),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.muted,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Reports List
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
                if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: _refresh);
                
                var reports = snapshot.data ?? [];
                if (selectedCategory != 'All Reports') {
                   reports = reports.where((r) => r['type']?.toString().toUpperCase() == selectedCategory.toUpperCase() || 
                                                 (selectedCategory == 'Finance' && r['type']?.toString().toUpperCase() == 'FINANCE')).toList();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    final r = reports[index];
                    return _ReportCard(
                      report: r,
                      onDelete: () => _deleteReport(intValue(r['id']), r['name'] ?? 'Report'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final dynamic report;
  final VoidCallback onDelete;
  const _ReportCard({required this.report, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final status = report['status']?.toString() ?? 'Completed';
    final isCompleted = status == 'Completed';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(_getIcon(report['type']), color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report['name'] ?? 'Report',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    report['desc'] ?? report['description'] ?? 'No description available',
                    style: const TextStyle(color: AppColors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${report['date'] ?? ''}  •  ${report['time'] ?? ''}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isCompleted ? AppColors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: isCompleted ? AppColors.green : Colors.orange,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: AppColors.muted, size: 20),
                  color: AppColors.card,
                  onSelected: (val) {
                    if (val == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'view', child: Text('View Details', style: TextStyle(color: Colors.white))),
                    const PopupMenuItem(value: 'delete', child: Text('Delete Report', style: TextStyle(color: AppColors.red))),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon(dynamic type) {
    switch (type?.toString().toUpperCase()) {
      case 'MEMBERS': return Icons.group_outlined;
      case 'ATTENDANCE': return Icons.calendar_today_outlined;
      case 'FINANCE': return Icons.account_balance_wallet_outlined;
      case 'MEMBERSHIP': return Icons.badge_outlined;
      default: return Icons.description_outlined;
    }
  }
}
