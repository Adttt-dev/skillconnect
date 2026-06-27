import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillconnect/models/lesson_model.dart';
import 'package:skillconnect/providers/course_provider.dart';
import 'package:skillconnect/theme/app_theme.dart';
import 'package:skillconnect/widgets/common_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class LessonScreen extends StatefulWidget {
  final int courseId;
  final int lessonId;

  const LessonScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  LessonModel? _selectedLesson;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().fetchLessons(widget.courseId);
    });
  }

  Future<void> _markComplete(LessonModel lesson) async {
    final provider = context.read<CourseProvider>();
    final result = await provider.completeLesson(widget.courseId);
    if (!mounted) return;
    if (result['success']) {
      final data = result['data'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Materi selesai! Progress: ${data['progress']}%',
          ),
          backgroundColor: AppTheme.successColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
      // Auto-advance to next lesson
      final lessons = provider.lessons;
      if (_selectedIndex < lessons.length - 1) {
        setState(() {
          _selectedIndex++;
          _selectedLesson = lessons[_selectedIndex];
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal update progress'),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _launchVideo(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Consumer<CourseProvider>(
        builder: (_, provider, __) {
          if (provider.isLoadingLessons) {
            return const Scaffold(
              body: LoadingWidget(message: 'Memuat materi...'),
            );
          }
          if (provider.errorMessage != null && provider.lessons.isEmpty) {
            return Scaffold(
              appBar: AppBar(title: const Text('Materi')),
              body: ErrorStateWidget(
                message: provider.errorMessage!,
                onRetry: () => provider.fetchLessons(widget.courseId),
              ),
            );
          }
          if (provider.lessons.isEmpty) {
            return Scaffold(
              appBar: AppBar(title: const Text('Materi')),
              body: const EmptyStateWidget(
                title: 'Belum Ada Materi',
                subtitle: 'Materi akan segera tersedia',
                icon: Icons.video_library_outlined,
              ),
            );
          }

          _selectedLesson ??= provider.lessons[0];

          return _buildLessonContent(context, provider);
        },
      ),
    );
  }

  Widget _buildLessonContent(BuildContext context, CourseProvider provider) {
    final lesson = _selectedLesson!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          lesson.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton(
            onPressed: () => _showLessonList(context, provider.lessons),
            child: const Text(
              'Daftar Materi',
              style: TextStyle(color: AppTheme.primaryColor),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress indicator
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.primaryColor,
                    radius: 18,
                    child: Text(
                      '${_selectedIndex + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Materi ${_selectedIndex + 1} dari ${provider.lessons.length}',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        LinearProgressIndicator(
                          value: ((_selectedIndex + 1) / provider.lessons.length),
                          backgroundColor: AppTheme.dividerColor,
                          valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                          minHeight: 5,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text(
              lesson.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),

            if (lesson.description != null)
              Text(
                lesson.description!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            const SizedBox(height: 20),

            // Video button
            if (lesson.videoUrl != null && lesson.videoUrl!.isNotEmpty) ...[
              GestureDetector(
                onTap: () => _launchVideo(lesson.videoUrl!),
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.primaryColor,
                        radius: 30,
                        child: Icon(Icons.play_arrow, color: Colors.white, size: 36),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Putar Video',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Content
            if (lesson.content != null && lesson.content!.isNotEmpty) ...[
              Text('Konten Materi', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.dividerColor),
                ),
                child: Text(
                  lesson.content!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.7),
                ),
              ),
            ],
            const SizedBox(height: 32),

            // Navigation buttons
            Row(
              children: [
                if (_selectedIndex > 0)
                  Expanded(
                    child: CustomButton(
                      text: 'Sebelumnya',
                      outlined: true,
                      icon: Icons.arrow_back,
                      onPressed: () {
                        setState(() {
                          _selectedIndex--;
                          _selectedLesson = provider.lessons[_selectedIndex];
                        });
                      },
                    ),
                  ),
                if (_selectedIndex > 0) const SizedBox(width: 12),
                Expanded(
                  child: Consumer<CourseProvider>(
                    builder: (_, p, __) => CustomButton(
                      text: 'Selesai & Lanjut',
                      isLoading: p.isUpdatingProgress,
                      onPressed: () => _markComplete(lesson),
                      icon: Icons.check_circle_outline,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showLessonList(BuildContext context, List<LessonModel> lessons) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Daftar Materi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: lessons.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final l = lessons[i];
                    final isSelected = i == _selectedIndex;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isSelected
                            ? AppTheme.primaryColor
                            : AppTheme.primaryColor.withValues(alpha: 0.1),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        l.title,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
                        ),
                      ),
                      subtitle: l.description != null
                          ? Text(
                              l.description!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          : null,
                      trailing: l.videoUrl != null
                          ? const Icon(Icons.play_circle_outline, color: Colors.grey)
                          : const Icon(Icons.article_outlined, color: Colors.grey),
                      onTap: () {
                        setState(() {
                          _selectedIndex = i;
                          _selectedLesson = l;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}