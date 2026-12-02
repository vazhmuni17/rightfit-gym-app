import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/primary_button.dart';

class MeasurementsScreen extends StatefulWidget {
  const MeasurementsScreen({super.key});
  @override
  State<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> {
  late Future<Map<String, dynamic>> profileFuture;
  late Future<List<dynamic>> historyFuture;
  String _activeTab = 'Overview';
  bool _editing = false;
  bool _saving = false;

  final _weightCtrl = TextEditingController();
  final _chestCtrl = TextEditingController();
  final _waistCtrl = TextEditingController();
  final _armsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    profileFuture = GymService().profile();
    historyFuture = GymService().myProgress();
  }

  @override
  void dispose() {
    _weightCtrl.dispose(); _chestCtrl.dispose();
    _waistCtrl.dispose(); _armsCtrl.dispose();
    super.dispose();
  }

  void _startEditing(Map<String, dynamic> p) {
    _weightCtrl.text = '${p['weight'] ?? ''}';
    _chestCtrl.text = '${p['chest'] ?? ''}';
    _waistCtrl.text = '${p['waist'] ?? ''}';
    _armsCtrl.text = '${p['arms'] ?? ''}';
    setState(() => _editing = true);
  }

  Future<void> _saveMeasurements() async {
    final weight = double.tryParse(_weightCtrl.text);
    if (weight == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid weight')));
      return;
    }

    setState(() => _saving = true);
    try {
      await GymService().addProgress(
        weight: weight,
        chest: double.tryParse(_chestCtrl.text),
        waist: double.tryParse(_waistCtrl.text),
        arms: double.tryParse(_armsCtrl.text),
        notes: 'Updated via My Measurements',
      );
      if (mounted) {
        setState(() { _editing = false; _load(); });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Measurements saved!'), backgroundColor: AppColors.green));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  double _calcBmi(double? h, double? w) {
    if (h == null || w == null || h == 0) return 0;
    return w / ((h / 100) * (h / 100));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: const Text('My Measurements', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
          if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(_load));
          final p = snapshot.data ?? {};

          if (_editing) return _buildEditForm();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Tab bar
              Container(
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                child: Row(
                  children: ['Overview', 'History'].map((tab) {
                    final active = _activeTab == tab;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeTab = tab),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: active ? AppColors.orange : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(tab, textAlign: TextAlign.center, style: TextStyle(color: active ? Colors.white : AppColors.muted, fontWeight: active ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              if (_activeTab == 'Overview') _buildOverview(p) else _buildHistory(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOverview(Map<String, dynamic> p) {
    final height = (p['height'] as num?)?.toDouble();
    final weight = (p['weight'] as num?)?.toDouble();
    final bmi = _calcBmi(height, weight);

    return Column(children: [
      Row(children: [
        _MeasCard(label: 'Height', value: height != null ? '${height.toStringAsFixed(0)} cm' : '- cm', icon: Icons.height, color: AppColors.blue),
        const SizedBox(width: 10),
        _MeasCard(label: 'Weight', value: weight != null ? '${weight.toStringAsFixed(1)} kg' : '- kg', icon: Icons.monitor_weight_outlined, color: AppColors.orange),
        const SizedBox(width: 10),
        _MeasCard(label: 'BMI', value: bmi > 0 ? bmi.toStringAsFixed(1) : '-', icon: Icons.calculate_outlined, color: AppColors.green),
      ]),
      const SizedBox(height: 14),
      AppCard(child: Column(children: [
        _MeasRow(label: 'Chest', value: p['chest'] != null ? '${p['chest']} cm' : '- cm', icon: Icons.expand),
        const Divider(color: AppColors.border, height: 1),
        _MeasRow(label: 'Waist', value: p['waist'] != null ? '${p['waist']} cm' : '- cm', icon: Icons.straighten),
        const Divider(color: AppColors.border, height: 1),
        _MeasRow(label: 'Arms', value: p['arms'] != null ? '${p['arms']} cm' : '- cm', icon: Icons.accessibility_new),
      ])),
      const SizedBox(height: 24),
      PrimaryButton(text: 'Update Measurements', onPressed: () => _startEditing(p)),
    ]);
  }

  Widget _buildHistory() {
    return FutureBuilder<List<dynamic>>(
      future: historyFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
        final history = snapshot.data ?? [];
        if (history.isEmpty) return const Center(child: Text('No history found', style: TextStyle(color: AppColors.muted)));

        return Column(
          children: history.map((item) {
            final date = item['progressDate']?.toString() ?? '-';
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(child: ListTile(
                title: Text('Logged on $date'),
                subtitle: Text('Weight: ${item['weight']} kg'),
                trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
              )),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildEditForm() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _EditField(label: 'Weight (kg)', controller: _weightCtrl),
        _EditField(label: 'Chest (cm)', controller: _chestCtrl),
        _EditField(label: 'Waist (cm)', controller: _waistCtrl),
        _EditField(label: 'Arms (cm)', controller: _armsCtrl),
        const SizedBox(height: 20),
        _saving ? const Center(child: CircularProgressIndicator()) : PrimaryButton(text: 'Save', onPressed: _saveMeasurements),
        TextButton(onPressed: () => setState(() => _editing = false), child: const Text('Cancel')),
      ],
    );
  }
}

class _MeasCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _MeasCard({required this.label, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(child: AppCard(child: Column(children: [
    Icon(icon, color: color, size: 22),
    const SizedBox(height: 6),
    Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
  ])));
}

class _MeasRow extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _MeasRow({required this.label, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Row(children: [
    Icon(icon, color: AppColors.orange, size: 18),
    const SizedBox(width: 12),
    Text(label, style: const TextStyle(color: Colors.white70)),
    const Spacer(),
    Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
  ]));
}

class _EditField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  const _EditField({required this.label, required this.controller});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 16), child: TextField(
    controller: controller, keyboardType: TextInputType.number,
    decoration: InputDecoration(labelText: label, filled: true, fillColor: AppColors.card, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
  ));
}
