import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:skillconnect/models/course_model.dart';
import 'package:skillconnect/providers/course_provider.dart';
import 'package:skillconnect/routes/app_routes.dart';
import 'package:skillconnect/theme/app_theme.dart';
import 'package:skillconnect/widgets/cached_image.dart';
import 'package:skillconnect/widgets/common_widgets.dart';

class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key});

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().fetchMyCourses();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Kursus Saya'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(text: 'Sedang Belajar'),
            Tab(text: 'Selesai'),
          ],
        ),
      ),
      body: Consumer<CourseProvider>(
        builder: (_, provider, __) {
          if (provider.isLoadingMyCourses) {
            return const LoadingWidget(message: 'Memuat kursus...');
          }
          if (provider.errorMessage != null && provider.myCourses.isEmpty) {
            return ErrorStateWidget(
              message: provider.errorMessage!,
              onRetry: () => provider.fetchMyCourses(),
            );
          }
          final active = provider.myCourses
              .where((c) => c.status != 'finished')
              .toList();
          final finished = provider.myCourses
              .where((c) => c.status == 'finished')
              .toList();

          return Column(
            children: [
              _buildStatsBar(provider.myCourses.length, active.length, finished.length),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _CourseTabList(
                      courses: active,
                      emptyTitle: 'Belum Ada Kursus Aktif',
                      emptySubtitle: 'Mulai belajar dengan mendaftar kursus baru',
                      onRefresh: () => provider.fetchMyCourses(),
                    ),
                    _CourseTabList(
                      courses: finished,
                      emptyTitle: 'Belum Ada Kursus Selesai',
                      emptySubtitle: 'Terus semangat belajar!',
                      onRefresh: () => provider.fetchMyCourses(),
                      isFinishedTab: true,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsBar(int total, int active, int finished) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          _StatItem(label: 'Total Kursus', value: '$total', color: AppTheme.primaryColor),
          Container(width: 1, height: 36, color: const Color(0xFFE5E7EB)),
          _StatItem(label: 'Sedang Dipelajari', value: '$active', color: const Color(0xFF3B82F6)),
          Container(width: 1, height: 36, color: const Color(0xFFE5E7EB)),
          _StatItem(label: 'Selesai', value: '$finished', color: AppTheme.successColor),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _CourseTabList extends StatelessWidget {
  final List<CourseModel> courses;
  final String emptyTitle;
  final String emptySubtitle;
  final Future<void> Function() onRefresh;
  final bool isFinishedTab;

  const _CourseTabList({
    required this.courses,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onRefresh,
    this.isFinishedTab = false,
  });

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return EmptyStateWidget(
        title: emptyTitle,
        subtitle: emptySubtitle,
        icon: Icons.school_outlined,
        buttonText: 'Jelajahi Kursus',
        onButtonPressed: () => Navigator.pushNamed(context, AppRoutes.courseList),
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: courses.length,
        itemBuilder: (_, i) => _CourseListItem(
          course: courses[i],
          isFinished: isFinishedTab,
        ),
      ),
    );
  }
}

class _CourseListItem extends StatelessWidget {
  final CourseModel course;
  final bool isFinished;

  const _CourseListItem({required this.course, required this.isFinished});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.courseDetail,
              arguments: course.id,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                  child: Stack(
                    children: [
                      CachedImageWidget(
                        imagePath: course.image,
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover,
                        placeholder: () => Container(
                          width: 110, height: 110,
                          color: const Color(0xFFEEF0FF),
                          child: const Center(child: SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )),
                        ),
                        errorWidget: () => Container(
                          width: 110,
                          height: 110,
                          color: const Color(0xFFEEF0FF),
                          child: const Icon(Icons.school,
                              color: AppTheme.primaryColor, size: 36),
                        ),
                      ),
                      if (isFinished)
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.successColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Selesai',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (course.category != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              course.category!,
                              style: const TextStyle(
                                color: AppTheme.primaryColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        const SizedBox(height: 6),
                        Text(
                          course.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: (course.progress ?? 0) / 100,
                          backgroundColor: const Color(0xFFE5E7EB),
                          valueColor: AlwaysStoppedAnimation(
                            isFinished
                                ? AppTheme.successColor
                                : AppTheme.primaryColor,
                          ),
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${course.progress ?? 0}% selesai',
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Row(
              children: isFinished
                  ? [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            AppRoutes.courseDetail,
                            arguments: course.id,
                          ),
                          icon: const Icon(Icons.rate_review_outlined, size: 16),
                          label: const Text('Review'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryColor,
                            side: const BorderSide(color: AppTheme.primaryColor),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            textStyle: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                              context, AppRoutes.certificates),
                          icon: const Icon(Icons.workspace_premium, size: 16),
                          label: const Text('Sertifikat'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.successColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            textStyle: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ]
                  : [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            AppRoutes.courseDetail,
                            arguments: course.id,
                          ),
                          icon: const Icon(Icons.play_arrow, size: 16),
                          label: const Text('Lanjutkan Belajar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            textStyle: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
            ),
          ),
        ],
      ),
    );
  }
}
