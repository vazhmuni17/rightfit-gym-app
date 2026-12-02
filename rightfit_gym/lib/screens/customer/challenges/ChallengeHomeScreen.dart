import 'package:flutter/material.dart';
import '../../../services/challenge_service.dart';
import '../../../models/ChallengeModel.dart';
import '../../../models/UserChallengeModel.dart';
import '../../../widgets/challenges/ChallengeCard.dart';
import '../../../widgets/challenges/ChallengeProgressBar.dart';
import 'LeaderboardScreen.dart';
import 'BadgesScreen.dart';

class ChallengeHomeScreen extends StatefulWidget {
  const ChallengeHomeScreen({super.key});

  @override
  State<ChallengeHomeScreen> createState() => _ChallengeHomeScreenState();
}

class _ChallengeHomeScreenState extends State<ChallengeHomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<ChallengeModel> _availableChallenges = [];
  List<UserChallengeModel> _myChallenges = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final available = await ChallengeService.getAllChallenges();
      final my = await ChallengeService.getMyChallenges();
      setState(() {
        _availableChallenges = available;
        _myChallenges = my;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _join(int id) async {
    try {
      await ChallengeService.joinChallenge(id);
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Joined successfully!')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Challenges & Rewards'),
        actions: [
          IconButton(icon: const Icon(Icons.leaderboard), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen()))),
          IconButton(icon: const Icon(Icons.military_tech), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BadgesScreen()))),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('My Active Challenges', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          if (_myChallenges.isEmpty)
                            const Text('No active challenges. Join one below!')
                          else
                            ..._myChallenges.map((uc) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: ChallengeProgressBar(
                                    progress: uc.progress,
                                    label: uc.challenge.title,
                                  ),
                                )),
                        ],
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Text('Available Challenges', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final challenge = _availableChallenges[index];
                        return ChallengeCard(
                          challenge: challenge,
                          onJoin: () => _join(challenge.id),
                        );
                      },
                      childCount: _availableChallenges.length,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
