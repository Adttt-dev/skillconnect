import 'package:flutter/material.dart';
import 'package:skillconnect/models/note_model.dart';
import 'package:skillconnect/services/note_service.dart';

class NoteProvider extends ChangeNotifier {
  final NoteService _noteService = NoteService();

  List<NoteModel> _notes = [];
  bool _isLoading = false;
  bool _isProcessing = false;
  String? _errorMessage;

  List<NoteModel> get notes => _notes;
  bool get isLoading => _isLoading;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;

  Future<void> fetchNotes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _noteService.getNotes();
    if (result['success']) {
      _notes = result['data'];
    } else {
      _errorMessage = result['message'];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createNote(String content) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _noteService.createNote(content);
    _isProcessing = false;

    if (result['success']) {
      _notes.insert(0, result['data']);
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateNote(int id, String content) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _noteService.updateNote(id, content);
    _isProcessing = false;

    if (result['success']) {
      final idx = _notes.indexWhere((n) => n.id == id);
      if (idx != -1) {
        _notes[idx] = result['data'];
      }
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteNote(int id) async {
    _isProcessing = true;
    notifyListeners();

    final result = await _noteService.deleteNote(id);
    _isProcessing = false;

    if (result['success']) {
      _notes.removeWhere((n) => n.id == id);
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}