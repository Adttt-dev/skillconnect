import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillconnect/models/note_model.dart';
import 'package:skillconnect/providers/note_provider.dart';
import 'package:skillconnect/routes/app_routes.dart';
import 'package:skillconnect/theme/app_theme.dart';
import 'package:skillconnect/widgets/common_widgets.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NoteProvider>().fetchNotes();
    });
  }

  Future<void> _deleteNote(NoteModel note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Catatan'),
        content: const Text('Apakah kamu yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      final success = await context.read<NoteProvider>().deleteNote(note.id);
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Catatan berhasil dihapus'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.pushNamed(context, AppRoutes.addNote);
              if (mounted) context.read<NoteProvider>().fetchNotes();
            },
          ),
        ],
      ),
      body: Consumer<NoteProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading) {
            return const LoadingWidget(message: 'Memuat catatan...');
          }
          if (provider.errorMessage != null && provider.notes.isEmpty) {
            return ErrorStateWidget(
              message: provider.errorMessage!,
              onRetry: () => provider.fetchNotes(),
            );
          }
          if (provider.notes.isEmpty) {
            return EmptyStateWidget(
              title: 'Belum Ada Catatan',
              subtitle: 'Buat catatan baru untuk menyimpan ide belajarmu',
              icon: Icons.note_add_outlined,
              buttonText: 'Buat Catatan',
              onButtonPressed: () async {
                await Navigator.pushNamed(context, AppRoutes.addNote);
                if (mounted) provider.fetchNotes();
              },
            );
          }
          return RefreshIndicator(
            onRefresh: () => provider.fetchNotes(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
              itemCount: provider.notes.length + 1,
              itemBuilder: (_, i) {
                if (i == 0) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDE7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFCC02).withValues(alpha: 0.5)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.note_alt_outlined, color: Color(0xFFD97706), size: 22),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Notepad', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF92400E))),
                              Text('Simpan ide, tugas, dan catatan belajar Anda di sini', style: TextStyle(fontSize: 12, color: Color(0xFFD97706))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final note = provider.notes[i - 1];
                return _NoteCard(
                  note: note,
                  colorIndex: (i - 1) % _noteColors.length,
                  onEdit: () async {
                    await Navigator.pushNamed(
                      context,
                      AppRoutes.editNote,
                      arguments: note,
                    );
                    if (mounted) provider.fetchNotes();
                  },
                  onDelete: () => _deleteNote(note),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        onPressed: () async {
          await Navigator.pushNamed(context, AppRoutes.addNote);
          if (mounted) context.read<NoteProvider>().fetchNotes();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  static const _noteColors = [
    Color(0xFFFFF3E0),
    Color(0xFFE8F5E9),
    Color(0xFFE3F2FD),
    Color(0xFFFCE4EC),
    Color(0xFFF3E5F5),
    Color(0xFFE0F7FA),
  ];
}

class _NoteCard extends StatelessWidget {
  final NoteModel note;
  final int colorIndex;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static const _noteColors = [
    Color(0xFFFFF3E0),
    Color(0xFFE8F5E9),
    Color(0xFFE3F2FD),
    Color(0xFFFCE4EC),
    Color(0xFFF3E5F5),
    Color(0xFFE0F7FA),
  ];

  static const _noteBorderColors = [
    Color(0xFFFFCC02),
    Color(0xFF66BB6A),
    Color(0xFF42A5F5),
    Color(0xFFEF9A9A),
    Color(0xFFCE93D8),
    Color(0xFF4DD0E1),
  ];

  const _NoteCard({
    required this.note,
    required this.colorIndex,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _noteColors[colorIndex],
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _noteBorderColors[colorIndex].withOpacity(0.4),
        ),
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      note.content,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 18, color: AppTheme.errorColor),
                            SizedBox(width: 8),
                            Text('Hapus', style: TextStyle(color: AppTheme.errorColor)),
                          ],
                        ),
                      ),
                    ],
                    child: const Icon(Icons.more_vert, color: Colors.grey),
                  ),
                ],
              ),
              if (note.updatedAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  _formatDate(note.updatedAt!),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateStr;
    }
  }
}