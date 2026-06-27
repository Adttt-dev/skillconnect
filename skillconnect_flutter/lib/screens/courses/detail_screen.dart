import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillconnect/providers/course_provider.dart';
import 'package:skillconnect/routes/app_routes.dart';
import 'package:skillconnect/theme/app_theme.dart';
import 'package:skillconnect/widgets/cached_image.dart';
import 'package:skillconnect/widgets/common_widgets.dart';

class CourseDetailScreen extends StatefulWidget {
  final int courseId;
  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().fetchCourseDetail(widget.courseId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Consumer<CourseProvider>(
        builder: (_, provider, __) {
          if (provider.isLoadingDetail) {
            return const Scaffold(
                body: LoadingWidget(message: 'Memuat detail kursus...'));
          }
          final course = provider.selectedCourse;
          if (course == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const ErrorStateWidget(message: 'Kursus tidak ditemukan'),
            );
          }
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: AppTheme.primaryColor,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedImageWidget(
                        imagePath: course.image,
                        fit: BoxFit.cover,
                        errorWidget: () => Container(
                          color: AppTheme.primaryColor
                              .withValues(alpha: 0.5),
                          child: const Icon(Icons.school,
                              size: 80, color: Colors.white),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.7),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (course.category != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          course.category!,
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      course.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (course.rating != null) ...[
                          const Icon(Icons.star,
                              color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '${course.rating!.toStringAsFixed(1)} rating',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 16),
                        ],
                        if (course.studentsCount != null) ...[
                          const Icon(Icons.people_outline,
                              size: 18, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            '${course.studentsCount} siswa',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(width: 16),
                        ],
                        if (course.duration != null) ...[
                          const Icon(Icons.schedule,
                              size: 18, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            course.duration!,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    if (course.description != null) ...[
                      Text('Deskripsi',
                          style:
                              Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        course.description!,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(height: 1.6),
                      ),
                      const SizedBox(height: 20),
                    ],
                    Text('Materi Kursus',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.lesson,
                        arguments: {
                          'courseId': course.id,
                          'lessonId': 0,
                        },
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor
                              .withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.primaryColor
                                  .withValues(alpha: 0.2)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.play_lesson,
                                color: AppTheme.primaryColor),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Lihat Semua Materi',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios,
                                size: 14,
                                color: AppTheme.primaryColor),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<CourseProvider>(
        builder: (_, provider, __) {
          final course = provider.selectedCourse;
          if (course == null) return const SizedBox.shrink();
          return Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Harga',
                      style:
                          TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    Text(
                      course.price == 0
                          ? 'Gratis'
                          : 'Rp ${_formatPrice(course.price)}',
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'Daftar Kursus',
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.payment,
                      arguments: {
                        'courseId': course.id,
                        'courseTitle': course.title,
                        'coursePrice': course.price,
                      },
                    ),
                    icon: Icons.shopping_cart_outlined,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatPrice(double price) {
    final formatted = price.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (int i = 0; i < formatted.length; i++) {
      if (i > 0 && (formatted.length - i) % 3 == 0) buffer.write('.');
      buffer.write(formatted[i]);
    }
    return buffer.toString();
  }
}