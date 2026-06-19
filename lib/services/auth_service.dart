import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';
import '../utils/database_helper.dart';
import '../utils/constants.dart';

class AuthService extends ChangeNotifier {
  static final AuthService instance = AuthService._internal();

  factory AuthService() {
    return instance;
  }

  AuthService._internal();

  User? _currentUser;
  bool _isLoading = false;
  bool _rememberMe = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  bool get rememberMe => _rememberMe;

  // Hash password avec SHA-256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // ==================== REGISTER ====================
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Validation
      final emailValidation = AppValidation.validateEmail(email);
      if (emailValidation != null) {
        _isLoading = false;
        notifyListeners();
        return {'success': false, 'message': emailValidation};
      }

      final passwordValidation = AppValidation.validatePassword(password);
      if (passwordValidation != null) {
        _isLoading = false;
        notifyListeners();
        return {'success': false, 'message': passwordValidation};
      }

      final nameValidation = AppValidation.validateName(name);
      if (nameValidation != null) {
        _isLoading = false;
        notifyListeners();
        return {'success': false, 'message': nameValidation};
      }

      // Vérifier si l'utilisateur existe déjà
      final existingUser = await DatabaseHelper.instance.getUserByEmail(email);
      if (existingUser != null) {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': AppStrings.errorEmailExists,
        };
      }

      // Créer le nouvel utilisateur
      final hashedPassword = _hashPassword(password);
      final newUser = User(
        name: name,
        email: email,
        password: hashedPassword,
      );

      _currentUser = await DatabaseHelper.instance.createUser(newUser);

      // Sauvegarder la session
      await _saveSession();

      _isLoading = false;
      notifyListeners();

      return {
        'success': true,
        'message': AppStrings.successRegister,
      };
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Erreur lors de la création du compte: $e',
      };
    }
  }

  // ==================== LOGIN ====================
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Validation
      final emailValidation = AppValidation.validateEmail(email);
      if (emailValidation != null) {
        _isLoading = false;
        notifyListeners();
        return {'success': false, 'message': emailValidation};
      }

      final passwordValidation = AppValidation.validatePassword(password);
      if (passwordValidation != null) {
        _isLoading = false;
        notifyListeners();
        return {'success': false, 'message': passwordValidation};
      }

      // Récupérer l'utilisateur
      final user = await DatabaseHelper.instance.getUserByEmail(email);

      if (user == null) {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': AppStrings.errorUnregistered,
        };
      }

      // Vérifier le mot de passe
      final hashedPassword = _hashPassword(password);

      if (user.password != hashedPassword) {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': AppStrings.errorCreds,
        };
      }

      // Mettre à jour la dernière connexion
      final updatedUser = user.copyWith(
        lastLoginAt: DateTime.now(),
      );
      await DatabaseHelper.instance.updateUser(updatedUser);

      _currentUser = updatedUser;
      _rememberMe = rememberMe;

      // Sauvegarder la session
      await _saveSession();

      _isLoading = false;
      notifyListeners();

      return {
        'success': true,
        'message': AppStrings.successLogin,
      };
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Erreur lors de la connexion: $e',
      };
    }
  }

  // ==================== LOGOUT ====================
  Future<void> logout() async {
    _currentUser = null;
    _rememberMe = false;
    await _clearSession();
    notifyListeners();
  }

  // ==================== AUTO LOGIN ====================
  Future<bool> tryAutoLogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Vérifier si l'utilisateur est connecté
      final isLoggedIn = prefs.getBool(AppConstants.isLoggedInKey) ?? false;
      if (!isLoggedIn) return false;

      // Récupérer l'ID utilisateur
      final userId = prefs.getInt(AppConstants.userIdKey);
      final userEmail = prefs.getString(AppConstants.userEmailKey);

      if (userId == null || userEmail == null) return false;

      // Récupérer l'utilisateur depuis la base de données
      final user = await DatabaseHelper.instance.getUserByEmail(userEmail);

      if (user == null) {
        await _clearSession();
        return false;
      }

      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      print('Erreur auto-login: $e');
      return false;
    }
  }

  // ==================== UPDATE USER ====================
  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? avatarUrl,
  }) async {
    if (_currentUser == null) {
      return {
        'success': false,
        'message': 'Aucun utilisateur connecté',
      };
    }

    _isLoading = true;
    notifyListeners();

    try {
      final updatedUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        avatarUrl: avatarUrl ?? _currentUser!.avatarUrl,
      );

      await DatabaseHelper.instance.updateUser(updatedUser);
      _currentUser = updatedUser;

      await _saveSession();

      _isLoading = false;
      notifyListeners();

      return {
        'success': true,
        'message': 'Profil mis à jour avec succès',
      };
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Erreur lors de la mise à jour: $e',
      };
    }
  }

  // ==================== CHANGE PASSWORD ====================
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) {
      return {
        'success': false,
        'message': 'Aucun utilisateur connecté',
      };
    }

    _isLoading = true;
    notifyListeners();

    try {
      // Vérifier le mot de passe actuel
      final currentHash = _hashPassword(currentPassword);
      if (_currentUser!.password != currentHash) {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': 'Mot de passe actuel incorrect',
        };
      }

      // Valider le nouveau mot de passe
      final validation = AppValidation.validatePassword(newPassword);
      if (validation != null) {
        _isLoading = false;
        notifyListeners();
        return {'success': false, 'message': validation};
      }

      // Mettre à jour le mot de passe
      final newHash = _hashPassword(newPassword);
      final updatedUser = _currentUser!.copyWith(password: newHash);

      await DatabaseHelper.instance.updateUser(updatedUser);
      _currentUser = updatedUser;

      _isLoading = false;
      notifyListeners();

      return {
        'success': true,
        'message': 'Mot de passe modifié avec succès',
      };
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Erreur lors du changement: $e',
      };
    }
  }

  // ==================== DELETE ACCOUNT ====================
  Future<Map<String, dynamic>> deleteAccount(String password) async {
    if (_currentUser == null) {
      return {
        'success': false,
        'message': 'Aucun utilisateur connecté',
      };
    }

    _isLoading = true;
    notifyListeners();

    try {
      // Vérifier le mot de passe
      final hashedPassword = _hashPassword(password);
      if (_currentUser!.password != hashedPassword) {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': 'Mot de passe incorrect',
        };
      }

      // Supprimer l'utilisateur (CASCADE supprimera toutes ses données)
      final db = await DatabaseHelper.instance.database;
      await db.delete('users', where: 'id = ?', whereArgs: [_currentUser!.id]);

      await logout();

      _isLoading = false;
      notifyListeners();

      return {
        'success': true,
        'message': 'Compte supprimé avec succès',
      };
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Erreur lors de la suppression: $e',
      };
    }
  }

  // ==================== SESSION MANAGEMENT ====================
  Future<void> _saveSession() async {
    if (_currentUser == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.isLoggedInKey, true);
    await prefs.setInt(AppConstants.userIdKey, _currentUser!.id!);
    await prefs.setString(AppConstants.userEmailKey, _currentUser!.email);
    await prefs.setString(AppConstants.userNameKey, _currentUser!.name);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.isLoggedInKey);
    await prefs.remove(AppConstants.userIdKey);
    await prefs.remove(AppConstants.userEmailKey);
    await prefs.remove(AppConstants.userNameKey);
  }

  // ==================== GETTERS UTILES ====================
  int? get userId => _currentUser?.id;
  String? get userEmail => _currentUser?.email;
  String? get userName => _currentUser?.name;
  String get userInitials => _currentUser?.initials ?? '';
}