import 'dart:io';
import 'package:flutter/material.dart';
import 'package:skillconnect/models/user_model.dart';
import 'package:skillconnect/services/profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();

  UserModel? _user;
  bool _isLoading = false;
  bool _isProcessing = false;
  String? _errorMessage;
  String? _successMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void setInitialUser(UserModel? user) {
    _user = user;
  }

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _profileService.getProfile();
    if (result['success']) {
      _user = result['data'];
    } else {
      _errorMessage = result['message'];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateProfile(String name, String email) async {
    _isProcessing = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    final result = await _profileService.updateProfile(name, email);
    _isProcessing = false;

    if (result['success']) {
      _user = result['data'];
      _successMessage = 'Profil berhasil diperbarui';
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAvatar(File imageFile) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _profileService.updateAvatar(imageFile);
    _isProcessing = false;

    if (result['success']) {
      // Refresh profile after avatar update
      await fetchProfile();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}