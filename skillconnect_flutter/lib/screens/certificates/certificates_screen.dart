import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:skillconnect/config/app_config.dart';
import 'package:skillconnect/providers/auth_provider.dart';
import 'package:skillconnect/providers/course_provider.dart';
import 'package:skillconnect/models/course_model.dart';
import 'package:skillconnect/services/api_service.dart';
import 'package:skillconnect/theme/app_theme.dart';
import 'package:skillconnect/widgets/common_widgets.dart';

class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().fetchCertificates();
    });
  }

  Future<void> _downloadCertificate(int courseId) async {
    final token = await ApiService().getToken();
    final url = Uri.parse(
        '${AppConfig.baseUrl}/download-certificate/$courseId?token=$token');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka browser'),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: const Text('Sertifikat Saya'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryColor, Color(0xFF9B91FF)],
            ),
          ),
        ),
      ),
      body: Consumer2<CourseProvider, AuthProvider>(
        builder: (_, courseProvider, authProvider, __) {
          if (courseProvider.isLoadingMyCourses) {
            return const LoadingWidget(message: 'Memuat sertifikat...');
          }
          if (courseProvider.certificates.isEmpty) {
            return const EmptyStateWidget(
              title: 'Belum Ada Sertifikat',
              subtitle: 'Selesaikan kursus 100% untuk mendapatkan sertifikat',
              icon: Icons.workspace_premium_outlined,
            );
          }
          final user = authProvider.user;
          final count = courseProvider.certificates.length;

          return RefreshIndicator(
            onRefresh: () => courseProvider.fetchCertificates(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: count + 1,
              itemBuilder: (_, i) {
                if (i == 0) {
                  return _InfoBanner(count: count);
                }
                return _CertCard(
                  course: courseProvider.certificates[i - 1],
                  user: user,
                  onDownload: () =>
                      _downloadCertificate(courseProvider.certificates[i - 1].id),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ── Info Banner ──────────────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
  final int count;
  const _InfoBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, Color(0xFF9B91FF)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.workspace_premium,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Anda memiliki $count Sertifikat',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Sertifikat Kompetensi yang diakui industri',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Certificate Card ─────────────────────────────────────────────────────────

class _CertCard extends StatelessWidget {
  final CourseModel course;
  final dynamic user;
  final VoidCallback onDownload;

  const _CertCard({
    required this.course,
    required this.user,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final userId = (user?.id as int?) ?? 0;
    final certId =
        'SC-${course.id}${userId.toString().padLeft(3, '0')}-$userId';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // ── Certificate Design ──────────────────────────────────────────
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0F0C29), Color(0xFF1A1A4E), Color(0xFF24243E)],
                ),
              ),
              child: Stack(
                children: [
                  // Gold top border
                  Positioned(
                    top: 0, left: 0, right: 0,
                    child: Container(
                      height: 4,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFFFA500), Color(0xFFFFD700)],
                        ),
                      ),
                    ),
                  ),
                  // Decorative circles
                  Positioned(
                    top: -30, right: -30,
                    child: Container(
                      width: 120, height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.03),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -20, left: -20,
                    child: Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.03),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header row
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: const Color(0xFFFFD700).withValues(alpha: 0.3)),
                              ),
                              child: const Icon(Icons.workspace_premium,
                                  color: Color(0xFFFFD700), size: 26),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'SERTIFIKAT PENYELESAIAN',
                                    style: TextStyle(
                                      color: Color(0xFFFFD700),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  Text(
                                    'SkillConnect.id',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: const Color(0xFFFFD700).withValues(alpha: 0.4)),
                              ),
                              child: const Icon(Icons.verified,
                                  color: Color(0xFFFFD700), size: 22),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text('Diberikan kepada',
                            style: TextStyle(color: Colors.white54, fontSize: 11)),
                        const SizedBox(height: 2),
                        Text(
                          (user?.name as String?) ?? 'Pengguna',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text('atas keberhasilan menyelesaikan',
                            style: TextStyle(color: Colors.white54, fontSize: 11)),
                        const SizedBox(height: 4),
                        Text(
                          course.title,
                          style: const TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 16),
                        // Divider
                        Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
                        const SizedBox(height: 14),
                        // Footer info
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('ID Sertifikat',
                                      style: TextStyle(
                                          color: Colors.white38, fontSize: 9,
                                          letterSpacing: 0.5)),
                                  const SizedBox(height: 2),
                                  Text(
                                    certId,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (course.category != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.2)),
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.white.withValues(alpha: 0.05),
                                ),
                                child: Text(
                                  course.category!,
                                  style: const TextStyle(
                                      color: Colors.white60, fontSize: 11),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Verified badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: Colors.green.withValues(alpha: 0.4)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_outlined,
                                  color: Colors.greenAccent, size: 14),
                              SizedBox(width: 6),
                              Text(
                                'Tersertifikasi — Diakui Industri',
                                style: TextStyle(
                                  color: Colors.greenAccent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // ── Download Button ─────────────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF1A1A4E),
                border: Border(
                  top: BorderSide(color: Color(0xFFFFD700), width: 1),
                ),
              ),
              child: TextButton.icon(
                onPressed: onDownload,
                icon: const Icon(Icons.download_rounded,
                    color: Color(0xFFFFD700), size: 18),
                label: const Text(
                  'Download Sertifikat PDF',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const RoundedRectangleBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
