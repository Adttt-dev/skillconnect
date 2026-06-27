import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillconnect/models/course_model.dart';
import 'package:skillconnect/providers/auth_provider.dart';
import 'package:skillconnect/providers/course_provider.dart';
import 'package:skillconnect/providers/dashboard_provider.dart';
import 'package:skillconnect/providers/note_provider.dart';
import 'package:skillconnect/routes/app_routes.dart';
import 'package:skillconnect/theme/app_theme.dart';
import 'package:skillconnect/widgets/cached_image.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _noteCtrl = TextEditingController();
  bool _savingNote = false;
  String? _aiCategory;
  int _prefPrice = 1;
  int _prefRating = 1;
  bool _aiSearched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchStats();
      context.read<CourseProvider>().fetchRecommendations();
      context.read<NoteProvider>().fetchNotes();
    });
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Selamat Pagi';
    if (h < 17) return 'Selamat Siang';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final firstName = (user?.name)?.split(' ').first ?? 'Pengguna';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      // ── AppBar ─────────────────────────────────────────────────────────────
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppTheme.primaryColor, Color(0xFF9B91FF)],
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_greeting,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 12, fontWeight: FontWeight.normal)),
            Text(firstName,
                style: const TextStyle(
                    color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                child: user?.avatar != null
                    ? ClipOval(
                        child: CachedImageWidget(
                          imagePath: user?.avatar,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorWidget: () =>
                              const Icon(Icons.person, color: Colors.white, size: 20),
                        ),
                      )
                    : Text(
                        firstName.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ),
        ],
      ),
      // ── Body ───────────────────────────────────────────────────────────────
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            context.read<DashboardProvider>().fetchStats(),
            context.read<CourseProvider>().fetchRecommendations(
                  category: _aiSearched ? _aiCategory : null,
                  prefPrice: _prefPrice,
                  prefRating: _prefRating,
                ),
            context.read<NoteProvider>().fetchNotes(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            _heroCard(context),
            const SizedBox(height: 14),
            _welcomeStats(context, firstName),
            const SizedBox(height: 14),
            _lastCourse(context),
            _quickNotes(context),
            const SizedBox(height: 14),
            _features(),
            const SizedBox(height: 14),
            _aiSection(context),
            const SizedBox(height: 14),
            _courseList(context),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SECTIONS
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _heroCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryColor, Color(0xFF9B91FF)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Belajar, Tumbuh, dan\nTersertifikasi untuk Masa Depan',
            style: TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, height: 1.3),
          ),
          const SizedBox(height: 8),
          const Text(
            'Platform pelatihan kerja online dengan sertifikasi resmi yang diakui industri. Fleksibel, terjangkau, dan praktis.',
            style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _PillButton(
                  label: 'Cari Kursus Cocok (AI)',
                  icon: Icons.auto_awesome,
                  white: true,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.recommendation),
                ),
              ),
              const SizedBox(width: 10),
              _PillButton(
                label: 'Lihat Semua',
                onTap: () => Navigator.pushNamed(context, AppRoutes.courseList),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              _HStat(v: '10.000+', l: 'Peserta\nAktif'),
              _VLine(),
              _HStat(v: '1+', l: 'Kursus\nTersedia'),
              _VLine(),
              _HStat(v: '95%', l: 'Tingkat\nKepuasan'),
              _VLine(),
              _HStat(v: '100%', l: 'Sertifikat\nResmi'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _welcomeStats(BuildContext context, String firstName) {
    return Consumer<DashboardProvider>(
      builder: (_, prov, __) {
        final stats = prov.dashboardData?.stats;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: _cardDeco(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Selamat datang kembali, $firstName!',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                        const Text('Lanjutkan perjalanan belajar Anda hari ini.',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.myCourses),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('Kursus Saya →',
                          style: TextStyle(
                              color: AppTheme.primaryColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
              if (prov.isLoading && stats == null)
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                )
              else ...[
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatCol(
                        icon: Icons.play_circle_outline,
                        label: 'Kursus Aktif',
                        value: '${stats?.activeCourses ?? 0}',
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    Container(width: 1, height: 40, color: const Color(0xFFE5E7EB)),
                    Expanded(
                      child: _StatCol(
                        icon: Icons.workspace_premium_outlined,
                        label: 'Sertifikat\nSelesai',
                        value: '${stats?.finishedCourses ?? 0}',
                        color: AppTheme.successColor,
                      ),
                    ),
                    Container(width: 1, height: 40, color: const Color(0xFFE5E7EB)),
                    Expanded(
                      child: _StatCol(
                        icon: Icons.savings_outlined,
                        label: 'Total\nInvestasi',
                        value: _rupiah(stats?.totalInvestment ?? 0),
                        color: AppTheme.accentColor,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _lastCourse(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (_, prov, __) {
        final last = prov.dashboardData?.lastCourse;
        if (last == null) return const SizedBox.shrink();
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Lanjutkan Belajar',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.myCourses),
                  child: const Text('Lihat Semua',
                      style: TextStyle(color: AppTheme.primaryColor, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, AppRoutes.courseDetail,
                  arguments: last.id),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppTheme.primaryColor, Color(0xFF9B91FF)]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedImageWidget(
                        imagePath: last.image,
                        width: 60, height: 60, fit: BoxFit.cover,
                        errorWidget: () => Container(
                            width: 60, height: 60, color: Colors.white24,
                            child: const Icon(Icons.school, color: Colors.white, size: 24)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (last.category != null)
                            Text(last.category!,
                                style: const TextStyle(color: Colors.white70, fontSize: 11)),
                          Text(last.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 6),
                          const Text('Progress Belajar',
                              style: TextStyle(color: Colors.white70, fontSize: 10)),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: (last.progress ?? 0) / 100,
                            backgroundColor: Colors.white.withValues(alpha: 0.3),
                            valueColor: const AlwaysStoppedAnimation(Colors.white),
                            minHeight: 5,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          const SizedBox(height: 2),
                          Text('${last.progress ?? 0}%',
                              style: const TextStyle(color: Colors.white70, fontSize: 11)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                          color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: const Text('Lanjutkan',
                          style: TextStyle(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
        );
      },
    );
  }

  Widget _quickNotes(BuildContext context) {
    return Consumer<NoteProvider>(
      builder: (_, prov, __) {
        return Container(
          decoration: _cardDeco(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                child: Row(
                  children: [
                    const Icon(Icons.note_alt_outlined, color: Color(0xFFD97706), size: 18),
                    const SizedBox(width: 8),
                    const Text('Catatan Pribadi',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppRoutes.notes),
                      child: const Text('Lihat Semua →',
                          style: TextStyle(color: AppTheme.primaryColor, fontSize: 11)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _noteCtrl,
                        decoration: InputDecoration(
                          hintText: 'Tulis ide atau tugas...',
                          hintStyle: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 13),
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                  color: AppTheme.primaryColor, width: 1.5)),
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                          isDense: true,
                        ),
                        style: const TextStyle(fontSize: 13),
                        onSubmitted: (_) => _doSaveNote(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _savingNote ? null : _doSaveNote,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(70, 42),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        elevation: 0,
                      ),
                      child: _savingNote
                          ? const SizedBox(
                              width: 14, height: 14,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text('Simpan',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              if (prov.notes.isNotEmpty) ...[
                const Divider(height: 1),
                ...prov.notes.take(3).map(
                  (note) => InkWell(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.notes),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 5),
                                child: Icon(Icons.circle,
                                    color: Color(0xFFD97706), size: 6),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(note.content,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                          if (note.updatedAt != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 14, top: 2),
                              child: Text(_timeAgo(note.updatedAt!),
                                  style: const TextStyle(
                                      color: AppTheme.textSecondary, fontSize: 10)),
                            ),
                          const SizedBox(height: 8),
                          const Divider(height: 1),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _features() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Fitur Unggulan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const Text('Mengapa Memilih SkillConnect.id?',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 12),
        Row(
          children: const [
            Expanded(
              child: _FTile(
                icon: Icons.schedule_outlined,
                ic: Color(0xFF10B981),
                bg: Color(0xFFECFDF5),
                title: 'Belajar Fleksibel',
                desc: 'Akses kursus 24/7 kapan saja, di mana saja.',
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _FTile(
                icon: Icons.workspace_premium_outlined,
                ic: Color(0xFFD97706),
                bg: Color(0xFFFFFBEB),
                title: 'Sertifikat Resmi',
                desc: 'Diakui industri dan dapat diverifikasi.',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const _FTile(
          icon: Icons.auto_awesome,
          ic: AppTheme.primaryColor,
          bg: Color(0xFFEFF6FF),
          title: 'Rekomendasi AI',
          desc: 'Temukan kursus terbaik berdasarkan budget dan minat Anda dengan metode AHP.',
        ),
      ],
    );
  }

  Widget _aiSection(BuildContext context) {
    return Consumer<CourseProvider>(
      builder: (_, prov, __) {
        final cats = [
          ...prov.categories.where((c) => c.isNotEmpty),
          ...prov.recommendations.map((c) => c.category ?? '').where((c) => c.isNotEmpty),
        ].toSet().toList();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: _cardDeco(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.auto_awesome,
                        color: AppTheme.primaryColor, size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI Matching Engine',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('Apa yang Paling Penting Bagi Anda?',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Bantu AI kami memberikan rekomendasi yang paling "Dekat" dengan keinginan Anda.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 14),
              const Text('Bidang apa yang ingin dipelajari?',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              const SizedBox(height: 6),
              _StyledDropdown<String>(
                value: _aiCategory,
                hint: '-- Pilih Kategori --',
                items: cats.isEmpty
                    ? []
                    : cats
                        .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c, style: const TextStyle(fontSize: 13))))
                        .toList(),
                onChanged: (v) => setState(() => _aiCategory = v),
              ),
              const SizedBox(height: 12),
              const Text('Prioritas Harga Murah?',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              const SizedBox(height: 6),
              _StyledDropdown<int>(
                value: _prefPrice,
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Biasa Saja', style: TextStyle(fontSize: 13))),
                  DropdownMenuItem(value: 3, child: Text('Cukup Penting', style: TextStyle(fontSize: 13))),
                  DropdownMenuItem(value: 5, child: Text('Sangat Penting', style: TextStyle(fontSize: 13))),
                ],
                onChanged: (v) => setState(() => _prefPrice = v ?? 1),
              ),
              const SizedBox(height: 12),
              const Text('Prioritas Rating Tinggi?',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              const SizedBox(height: 6),
              _StyledDropdown<int>(
                value: _prefRating,
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Biasa Saja', style: TextStyle(fontSize: 13))),
                  DropdownMenuItem(value: 3, child: Text('Cukup Penting', style: TextStyle(fontSize: 13))),
                  DropdownMenuItem(value: 5, child: Text('Sangat Penting', style: TextStyle(fontSize: 13))),
                ],
                onChanged: (v) => setState(() => _prefRating = v ?? 1),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: prov.isLoadingRecommendations
                      ? null
                      : () {
                          if (_aiCategory == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Pilih kategori terlebih dahulu'),
                                backgroundColor: AppTheme.warningColor,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          setState(() => _aiSearched = true);
                          prov.fetchRecommendations(
                            category: _aiCategory,
                            prefPrice: _prefPrice,
                            prefRating: _prefRating,
                          );
                        },
                  icon: prov.isLoadingRecommendations
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.search, size: 18),
                  label: const Text('Cari di Kategori Ini →'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                    textStyle: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _courseList(BuildContext context) {
    return Consumer<CourseProvider>(
      builder: (_, prov, __) {
        if (prov.isLoadingRecommendations) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        if (prov.recommendations.isEmpty) return const SizedBox.shrink();

        final best = prov.bestMatch;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Daftar Kursus',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const Text('Urutan berdasarkan kecocokan AI',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
            const SizedBox(height: 12),
            if (best != null && _aiSearched) ...[
              _BestCard(
                course: best,
                onTap: () => Navigator.pushNamed(context, AppRoutes.courseDetail,
                    arguments: best.id),
              ),
              const SizedBox(height: 10),
            ],
            ...prov.recommendations.map(
              (c) => _CRow(
                course: c,
                onTap: () => Navigator.pushNamed(context, AppRoutes.courseDetail,
                    arguments: c.id),
              ),
            ),
          ],
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _doSaveNote() async {
    final t = _noteCtrl.text.trim();
    if (t.isEmpty) return;
    setState(() => _savingNote = true);
    final ok = await context.read<NoteProvider>().createNote(t);
    if (mounted) {
      setState(() => _savingNote = false);
      if (ok) {
        _noteCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Catatan berhasil disimpan'),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  static BoxDecoration _cardDeco() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      );


  static String _rupiah(double v) {
    if (v >= 1000000) return 'Rp${(v / 1000000).toStringAsFixed(1)}Jt';
    if (v >= 1000) return 'Rp${(v / 1000).toStringAsFixed(0)}Rb';
    return 'Rp${v.toStringAsFixed(0)}';
  }

  static String _timeAgo(String s) {
    try {
      final d = DateTime.parse(s).toLocal();
      final diff = DateTime.now().difference(d);
      if (diff.inMinutes < 1) return 'Baru saja';
      if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
      if (diff.inHours < 24) return '${diff.inHours} jam lalu';
      return '${diff.inDays} hari lalu';
    } catch (_) {
      return '';
    }
  }
}

// ════════════════════════════════════════════════════════════════════════════
// PURE const WIDGETS (no mutable state, no context deps at definition time)
// ════════════════════════════════════════════════════════════════════════════

class _PillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool white;
  final VoidCallback onTap;
  const _PillButton(
      {required this.label, this.icon, this.white = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: white ? Colors.white : Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
          border: white ? null : Border.all(color: Colors.white.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: white ? AppTheme.primaryColor : Colors.white, size: 14),
              const SizedBox(width: 5),
            ],
            Text(label,
                style: TextStyle(
                    color: white ? AppTheme.primaryColor : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _HStat extends StatelessWidget {
  final String v;
  final String l;
  const _HStat({required this.v, required this.l});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(v,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          Text(l,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 9, height: 1.3)),
        ],
      );
}

class _VLine extends StatelessWidget {
  const _VLine();
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 28, color: Colors.white24);
}

class _StatCol extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCol(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 15, fontWeight: FontWeight.bold)),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 10, color: AppTheme.textSecondary, height: 1.3)),
        ],
      );
}

class _FTile extends StatelessWidget {
  final IconData icon;
  final Color ic;
  final Color bg;
  final String title;
  final String desc;
  const _FTile(
      {required this.icon,
      required this.ic,
      required this.bg,
      required this.title,
      required this.desc});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration:
                  BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: ic, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(desc,
                      style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                          height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      );
}

// Ganti DropdownButtonFormField (menyebabkan assertion di Flutter 3.35+)
// dengan DropdownButton biasa yang dibungkus container styled
class _StyledDropdown<T> extends StatelessWidget {
  final T? value;
  final String? hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _StyledDropdown({
    super.key,
    this.value,
    this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        hint: hint != null
            ? Text(hint!, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13))
            : null,
        items: items,
        onChanged: items.isEmpty ? null : onChanged,
        style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.textSecondary),
        isDense: true,
      ),
    );
  }
}

class _BestCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onTap;
  const _BestCard({required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pct = course.userMatchScore != null
        ? '${(course.userMatchScore! * 100).toStringAsFixed(0)}%'
        : '99%';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF059669), Color(0xFF10B981)]),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedImageWidget(
                imagePath: course.image,
                width: 70, height: 70, fit: BoxFit.cover,
                errorWidget: () => Container(
                    width: 70, height: 70, color: Colors.white24,
                    child: const Icon(Icons.school, color: Colors.white, size: 28)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20)),
                    child: Text('$pct MATCH',
                        style: const TextStyle(
                            color: Color(0xFF059669),
                            fontWeight: FontWeight.bold,
                            fontSize: 10)),
                  ),
                  const SizedBox(height: 4),
                  Text(course.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  Text(course.category ?? '',
                      style: const TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CRow extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onTap;
  const _CRow({required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pct = course.userMatchScore != null
        ? '${(course.userMatchScore! * 100).toStringAsFixed(0)}%'
        : null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedImageWidget(
                imagePath: course.image,
                width: 60, height: 60, fit: BoxFit.cover,
                errorWidget: () => Container(
                    width: 60, height: 60,
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    child: const Icon(Icons.school,
                        color: AppTheme.primaryColor, size: 24)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (pct != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4)),
                          child: Text('$pct MATCH',
                              style: const TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (course.category != null)
                        Flexible(
                          child: Text(course.category!,
                              style: const TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 11),
                              overflow: TextOverflow.ellipsis),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(course.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (course.rating != null) ...[
                        const Icon(Icons.star, color: Colors.amber, size: 13),
                        const SizedBox(width: 2),
                        Text(course.rating!.toStringAsFixed(1),
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                      ],
                      if (course.studentsCount != null)
                        Text('${course.studentsCount} Siswa',
                            style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              course.price == 0 ? 'Gratis' : 'Rp ${_fmt(course.price)}',
              style: TextStyle(
                  color: course.price == 0
                      ? AppTheme.successColor
                      : AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  static String _fmt(double p) {
    final s = p.toStringAsFixed(0);
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }
}
