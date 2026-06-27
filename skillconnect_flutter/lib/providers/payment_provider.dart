import 'dart:io';
import 'package:flutter/material.dart';
import 'package:skillconnect/models/payment_model.dart';
import 'package:skillconnect/services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentService _paymentService = PaymentService();

  List<PaymentModel> _paymentHistory = [];
  bool _isLoading = false;
  bool _isProcessing = false;
  String? _errorMessage;
  int? _lastPaymentId;
  double? _lastPaymentAmount;

  List<PaymentModel> get paymentHistory => _paymentHistory;
  bool get isLoading => _isLoading;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  int? get lastPaymentId => _lastPaymentId;
  double? get lastPaymentAmount => _lastPaymentAmount;

  Future<bool> checkout(int courseId, String paymentMethod) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _paymentService.checkout(courseId, paymentMethod);
    _isProcessing = false;

    if (result['success']) {
      final data = result['data'];
      _lastPaymentId = data['payment_id'];
      _lastPaymentAmount = (data['amount'] ?? 0).toDouble();
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> uploadProof(int paymentId, File imageFile) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _paymentService.uploadProof(paymentId, imageFile);
    _isProcessing = false;

    if (result['success']) {
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchPaymentHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _paymentService.getPaymentHistory();
    if (result['success']) {
      _paymentHistory = result['data'];
    } else {
      _errorMessage = result['message'];
    }
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}