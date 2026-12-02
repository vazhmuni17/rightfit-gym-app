import 'package:flutter/material.dart';
import '../../../services/challenge_service.dart';
import '../../../models/ChallengeModel.dart';
import '../../../config/app_colors.dart';

class AdminChallengesScreen extends StatefulWidget {
  const AdminChallengesScreen({super.key});

  @override
  State<AdminChallengesScreen> createState() => _AdminChallengesScreenState();
}

class _AdminChallengesScreenState extends State<AdminChallengesScreen> {
  List<ChallengeModel> _challenges = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChallenges();
  }

  Future<void> _loadChallenges() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await ChallengeService.getAllChallenges();
      if (!mounted) return;
      setState(() {
        _challenges = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _showAddDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final rewardCtrl = TextEditingController();
    String period = 'DAILY';
    String type = 'PUSH_UP';
    bool saving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create New Challenge'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title (e.g. 100 Push-ups)')),
                const SizedBox(height: 8),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: period,
                  items: ['DAILY', 'WEEKLY', 'MONTHLY'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setDialogState(() => period = v!),
                  decoration: const InputDecoration(labelText: 'Frequency'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: type,
                  items: ['PUSH_UP', 'SQUAT', 'RUNNING', 'STEP_COUNT', 'WATER_INTAKE', 'WORKOUT_COUNT']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setDialogState(() => type = v!),
                  decoration: const InputDecoration(labelText: 'Activity Type'),
                ),
                const SizedBox(height: 8),
                TextField(controller: targetCtrl, decoration: const InputDecoration(labelText: 'Target Value'), keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                TextField(controller: rewardCtrl, decoration: const InputDecoration(labelText: 'Reward Points'), keyboardType: TextInputType.number),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: const Text('CANCEL')),
            saving 
              ? const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange),
                  onPressed: () async {
                    if (titleCtrl.text.isEmpty) return;
                    setDialogState(() => saving = true);
                    try {
                      final data = {
                        'title': titleCtrl.text.trim(),
                        'description': descCtrl.text.trim(),
                        'period': period,
                        'type': type,
                        'targetValue': int.tryParse(targetCtrl.text) ?? 0,
                        'rewardPoints': int.tryParse(rewardCtrl.text) ?? 0,
                      };
                      await ChallengeService.createChallenge(data);
                      if (mounted) {
                        Navigator.pop(ctx);
                        _loadChallenges();
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Challenge created successfully!')));
                      }
                    } catch (e) {
                      setDialogState(() => saving = false);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
                    }
                  },
                  child: const Text('CREATE', style: TextStyle(color: Colors.white)),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Challenge?'),
        content: const Text('This will remove the challenge for all members. This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('NO')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true), 
            child: const Text('YES, DELETE'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ChallengeService.deleteChallenge(id);
        _loadChallenges();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Manage Challenges'),
        backgroundColor: AppColors.card,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadChallenges),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.orange))
          : RefreshIndicator(
              onRefresh: _loadChallenges,
              child: _challenges.isEmpty
                  ? const Center(child: Text('No challenges created yet.', style: TextStyle(color: AppColors.muted)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      itemCount: _challenges.length,
                      itemBuilder: (context, index) {
                        final c = _challenges[index];
                        return Card(
                          color: AppColors.card,
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.orange.withValues(alpha: 0.1),
                              child: Text(c.period[0], style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.bold)),
                            ),
                            title: Text(c.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            subtitle: Text(c.description, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('${c.rewardPoints} pts', style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.bold)),
                                    Text('Target: ${c.targetValue}', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                                  ],
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                  onPressed: () => _delete(c.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: AppColors.orange,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}
