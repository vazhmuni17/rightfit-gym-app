import 'dart:io';

import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/admin_crud_helpers.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  late Future<List<dynamic>> future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    future = AdminService().workouts();
  }

  void _refresh() {
    setState(() {
      _load();
    });
  }

  Future<void> _save({
    Map<String, dynamic>? item,
  }) async {
    final bool isEdit = item != null;

    final String initialDay = (
        item?['dayLabel'] ??
            item?['day_label'] ??
            ''
    ).toString();

    final data = await showCrudForm(
      context,
      title: isEdit
          ? 'Edit Workout Plan'
          : 'Add Workout Plan',
      fields: [
        CrudField(
          key: 'title',
          label: 'Workout Name',
          initial: '${item?['title'] ?? ''}',
        ),

        // Manual Day Label field
        CrudField(
          key: 'dayLabel',
          label: 'Day Label',
          initial: initialDay,
        ),

        CrudField(
          key: 'goal',
          label: 'Goal',
          initial: '${item?['goal'] ?? 'Muscle Gain'}',
          options: const [
            'Muscle Gain',
            'Fat Loss',
            'Endurance',
            'Flexibility',
          ],
        ),

        CrudField(
          key: 'level',
          label: 'Level',
          initial: '${item?['level'] ?? 'Beginner'}',
          options: const [
            'Beginner',
            'Intermediate',
            'Advanced',
          ],
        ),

        CrudField(
          key: 'imageUrl',
          label: 'Workout Image',
          initial: '${item?['imageUrl'] ?? ''}',
          type: CrudFieldType.image,
          requiredField: false,
        ),
      ],
      extra: {
        'active': item?['active'] ?? true,
      },
    );

    if (data == null) {
      return;
    }

    try {
      if (isEdit) {
        await AdminService().updateWorkout(
          intValue(item['id']),
          data,
        );

        if (!mounted) {
          return;
        }

        showAppMessage(
          context,
          'Workout updated successfully',
        );
      } else {
        await AdminService().createWorkout(data);

        if (!mounted) {
          return;
        }

        showAppMessage(
          context,
          'Workout added successfully',
        );
      }

      _refresh();
    } catch (error) {
      if (!mounted) {
        return;
      }

      showAppMessage(
        context,
        error.toString().replaceFirst(
          'Exception: ',
          '',
        ),
        error: true,
      );
    }
  }

  Future<void> _delete(
      Map<String, dynamic> item,
      ) async {
    final confirmed = await confirmDelete(
      context,
      '${item['title'] ?? 'workout'}',
    );

    if (!confirmed) {
      return;
    }

    try {
      await AdminService().deleteWorkout(
        intValue(item['id']),
      );

      if (!mounted) {
        return;
      }

      showAppMessage(
        context,
        'Workout deleted successfully',
      );

      _refresh();
    } catch (error) {
      if (!mounted) {
        return;
      }

      showAppMessage(
        context,
        error.toString().replaceFirst(
          'Exception: ',
          '',
        ),
        error: true,
      );
    }
  }

  Widget _buildWorkoutImage(String imagePath) {
    if (imagePath.isEmpty) {
      return const Icon(
        Icons.fitness_center,
        color: AppColors.orange,
        size: 24,
      );
    }

    if (imagePath.startsWith('http://') ||
        imagePath.startsWith('https://')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imagePath,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (
              context,
              error,
              stackTrace,
              ) {
            return const Icon(
              Icons.broken_image,
              color: AppColors.muted,
              size: 24,
            );
          },
        ),
      );
    }

    final file = File(imagePath);

    if (!file.existsSync()) {
      return const Icon(
        Icons.broken_image,
        color: AppColors.muted,
        size: 24,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(
        file,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        errorBuilder: (
            context,
            error,
            stackTrace,
            ) {
          return const Icon(
            Icons.broken_image,
            color: AppColors.muted,
            size: 24,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Workouts'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: future,
        builder: (
            context,
            snapshot,
            ) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const ApiLoading();
          }

          if (snapshot.hasError) {
            return ApiError(
              error: snapshot.error,
              onRetry: _refresh,
            );
          }

          final List<dynamic> rows =
              snapshot.data ?? [];

          return RefreshIndicator(
            onRefresh: () async {
              _refresh();
              await future;
            },
            child: ListView(
              physics:
              const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              children: [
                AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Workout Plans (${rows.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          AppColors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _save(),
                        icon: const Icon(
                          Icons.add,
                          size: 18,
                        ),
                        label: const Text(
                          'Add Workout',
                          style: TextStyle(
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 50),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.fitness_center,
                            size: 56,
                            color: AppColors.muted,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No workout plans found',
                            style: TextStyle(
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...rows.map(
                        (row) {
                      if (row is! Map) {
                        return const SizedBox.shrink();
                      }

                      final item =
                      Map<String, dynamic>.from(row);

                      final String title =
                          '${item['title'] ?? 'Workout'}';

                      final String day =
                          '${item['dayLabel'] ?? item['day_label'] ?? ''}';

                      final String level =
                          '${item['level'] ?? ''}';

                      final String goal =
                          '${item['goal'] ?? ''}';

                      final bool isActive =
                          item['active'] == true ||
                              item['active']
                                  .toString()
                                  .toLowerCase() ==
                                  'true';

                      final String imagePath =
                          item['imageUrl']
                              ?.toString() ??
                              item['image_url']
                                  ?.toString() ??
                              '';

                      return Padding(
                        padding:
                        const EdgeInsets.only(
                          bottom: 12,
                        ),
                        child: AppCard(
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            contentPadding:
                            const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            leading: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: AppColors.orange
                                    .withOpacity(0.1),
                                borderRadius:
                                BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: _buildWorkoutImage(
                                  imagePath,
                                ),
                              ),
                            ),
                            title: Text(
                              title,
                              style: const TextStyle(
                                fontWeight:
                                FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 5),
                                if (day.isNotEmpty ||
                                    level.isNotEmpty)
                                  Text(
                                    [
                                      if (day.isNotEmpty)
                                        day,
                                      if (level.isNotEmpty)
                                        level,
                                    ].join(' • '),
                                    style: const TextStyle(
                                      color:
                                      AppColors.muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                if (goal.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    goal,
                                    style: const TextStyle(
                                      color:
                                      AppColors.muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize:
                              MainAxisSize.min,
                              children: [
                                Container(
                                  padding:
                                  const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (
                                        isActive
                                            ? AppColors.green
                                            : AppColors.red
                                    ).withOpacity(0.1),
                                    borderRadius:
                                    BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    isActive
                                        ? 'Active'
                                        : 'Inactive',
                                    style: TextStyle(
                                      color: isActive
                                          ? AppColors.green
                                          : AppColors.red,
                                      fontSize: 10,
                                      fontWeight:
                                      FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                IconButton(
                                  tooltip: 'Edit workout',
                                  constraints:
                                  const BoxConstraints(),
                                  padding:
                                  const EdgeInsets.all(8),
                                  onPressed: () {
                                    _save(item: item);
                                  },
                                  icon: const Icon(
                                    Icons.edit,
                                    color: AppColors.blue,
                                    size: 20,
                                  ),
                                ),
                                IconButton(
                                  tooltip:
                                  'Delete workout',
                                  constraints:
                                  const BoxConstraints(),
                                  padding:
                                  const EdgeInsets.all(8),
                                  onPressed: () {
                                    _delete(item);
                                  },
                                  icon: const Icon(
                                    Icons.delete,
                                    color: AppColors.red,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}