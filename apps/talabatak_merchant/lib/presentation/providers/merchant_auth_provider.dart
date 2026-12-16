import 'package:flutter/material.dart';
import '../../data/repositories/merchant_auth_repository.dart';
import '../../data/models/merchant_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MerchantAuthProvider extends ChangeNotifier {
  final MerchantAuthRepository _repository = MerchantAuthRepository();

  User? _user;
  User? get user => _user;

  MerchantModel? _merchantProfile;
  MerchantModel? get merchantProfile => _merchantProfile;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  MerchantAuthProvider() {
    _repository.authStateChanges.listen((user) {
      _user = user;
      if (user != null) {
        _loadMerchantProfile();
      } else {
        _merchantProfile = null;
        notifyListeners();
      }
    });
  }

  Future<void> _loadMerchantProfile() async {
    _setLoading(true);
    try {
      _merchantProfile = await _repository.getMerchantProfile();
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      await _repository.login(email, password);
      await _loadMerchantProfile();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(String email, String password) async {
    _setLoading(true);
    try {
      await _repository.register(email, password);
      _merchantProfile = null; // Needs onboarding
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> completeOnboarding(MerchantModel merchant) async {
    _setLoading(true);
    try {
      await _repository.completeOnboarding(merchant);
      await _loadMerchantProfile();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<void> toggleOpenStatus(bool isOpen) async {
    if (_merchantProfile == null) return;
    await _repository.updateMerchantStatus(_merchantProfile!.id, isOpen);
    await _loadMerchantProfile();
  }

  Future<void> logout() async {
    await _repository.logout();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
