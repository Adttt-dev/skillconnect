import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillconnect/models/course_model.dart';
import 'package:skillconnect/providers/course_provider.dart';
import 'package:skillconnect/routes/app_routes.dart';
import 'package:skillconnect/theme/app_theme.dart';
import 'package:skillconnect/widgets/cached_image.dart';
import 'package:skillconnect/widgets/common_widgets.dart';
import 'package:skillconnect/widgets/course_card.dart';

class RecommendationScreen extends StatefulWidget {
  const RecommendationScreen({super.key});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  String? _selectedCategory;
  int _prefPrice = 1;
  int _prefRating = 1;
  bool _hasSearched = false;

  final _priceOptions = [
    {'label': 'Biasa Saja', 'value': 1},
    {'label': 'Cukup Penting', 'value': 3},
    {'label': 'Sangat Penting', 'value': 5},
  ];

  final _ratingOptions = [
    {'label': 'Biasa Saja', 'value': 1},
    {'label': 'Cukup Penting', 'value': 3},
    {'label': 'Sangat Penting', 'value': 5},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().fetchCategories();
    });
  }

  void _search() {
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih bidang yang ingin dipelajari terlebih dahulu'),
          backgroundColor: AppTheme.warningColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _hasSearched = true);
    context.read<CourseProvider>().fetchRecommendations(
          category: _selectedCategory,
          prefPrice: _prefPrice,
          prefRating: _prefRating,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // ===== HEADER =====
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppTheme.primaryColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryColor, Color(0xFF9B91FF)],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'AI MATCHING ENGINE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Temukan Kursus\nTerbaik untuk Kamu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            title: const Text('AI Rekomendasi', style: TextStyle(color: Colors.white)),
          ),

          // ===== FORM =====
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Apa yang paling penting bagi kamu?',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Bantu AI kami memberikan rekomendasi terbaik',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 20),

                  // Kategori
                  const Text(
                    'Bidang yang ingin dipelajari',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Consumer<CourseProvider>(
                    builder: (_, provider, __) {
                      final cats = provider.categories;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.dividerColor),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCategory,
                            hint: const Text('-- Pilih Kategori --'),
                            isExpanded: true,
                            items: cats
                                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (val) => setState(() => _selectedCategory = val),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Prioritas Harga
                  const Text(
                    'Prioritas Harga Murah?',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  _OptionSelector(
                    options: _priceOptions,
                    selected: _prefPrice,
                    onChanged: (val) => setState(() => _prefPrice = val),
                  ),
                  const SizedBox(height: 16),

                  // Prioritas Rating
                  const Text(
                    'Prioritas Rating Tinggi?',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  _OptionSelector(
                    options: _ratingOptions,
                    selected: _prefRating,
                    onChanged: (val) => setState(() => _prefRating = val),
                  ),
                  const SizedBox(height: 24),

                  Consumer<CourseProvider>(
                    builder: (_, provider, __) => CustomButton(
                      text: 'Cari Kursus Cocok (AI)',
                      isLoading: provider.isLoadingRecommendations,
                      onPressed: _search,
                      icon: Icons.auto_awesome,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ===== RESULTS =====
          if (_hasSearched)
            Consumer<CourseProvider>(
              builder: (_, provider, __) {
                if (provider.isLoadingRecommendations) {
                  return const SliverFillRemaining(
                    child: LoadingWidget(message: 'AI sedang menganalisis...'),
                  );
                }

                if (provider.recommendations.isEmpty) {
                  return const SliverFillRemaining(
                    child: EmptyStateWidget(
                      title: 'Tidak Ada Kursus',
                      subtitle: 'Belum ada kursus di kategori ini',
                      icon: Icons.search_off,
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Best Match Card
                      if (provider.bestMatch != null) ...[
                        _BestMatchCard(
                          course: provider.bestMatch!,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.courseDetail,
                            arguments: provider.bestMatch!.id,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const SectionHeader(title: 'Semua Hasil (Urutan Kecocokan)'),
                        const SizedBox(height: 12),
                      ],

                      // Grid kursus
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: provider.recommendations.length,
                        itemBuilder: (_, i) => CourseCard(
                          course: provider.recommendations[i],
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.courseDetail,
                            arguments: provider.recommendations[i].id,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ]),
                  ),
                );
              },
            ),

          // Placeholder saat belum search
          if (!_hasSearched)
            SliverFillRemaining(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 64,
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Isi form di atas untuk\nmendapatkan rekomendasi AI',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ===== BEST MATCH CARD =====
class _BestMatchCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onTap;

  const _BestMatchCard({required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primaryColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryColor, Color(0xFF9B91FF)],
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'SKOR KECOCOKAN TERTINGGI',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              // Image
              if (course.image != null)
                CachedImageWidget(
                  imagePath: course.image,
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                  errorWidget: () => Container(
                    height: 160,
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    child: const Icon(Icons.school, size: 60, color: AppTheme.primaryColor),
                  ),
                ),
              // Info
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (course.category != null)
                      Text(
                        course.category!.toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      course.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (course.description != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        course.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (course.rating != null) ...[
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '${course.rating!.toStringAsFixed(1)}',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          const SizedBox(width: 12),
                        ],
                        if (course.studentsCount != null) ...[
                          const Icon(Icons.people_outline, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            '${course.studentsCount} siswa',
                            style: const TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        ],
                        const Spacer(),
                        Text(
                          course.price == 0
                              ? 'Gratis'
                              : 'Rp ${_fmt(course.price)}',
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primaryColor, Color(0xFF9B91FF)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'Lihat Detail & Daftar',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fmt(double price) {
    final s = price.toStringAsFixed(0);
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

// ===== OPTION SELECTOR =====
class _OptionSelector extends StatelessWidget {
  final List<Map<String, dynamic>> options;
  final int selected;
  final ValueChanged<int> onChanged;

  const _OptionSelector({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: options.map((opt) {
        final val = opt['value'] as int;
        final isSelected = val == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(val),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? AppTheme.primaryColor : AppTheme.dividerColor,
                ),
              ),
              child: Text(
                opt['label'] as String,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
