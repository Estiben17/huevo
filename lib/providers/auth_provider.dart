import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Limpiar errores
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Verificar usuario actual
  Future<void> checkCurrentUser() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        await _loadUserData(currentUser.uid);
      }
    } catch (e) {
      _error = 'Error al verificar usuario: $e';
      print('Error checking current user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar datos del usuario desde Firestore
  Future<void> _loadUserData(String userId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (doc.exists) {
        _user = UserModel.fromFirestore(doc); // ✅ USAR EL CONSTRUCTOR CORRECTO
        notifyListeners();
      } else {
        _error = 'No se encontraron datos del usuario';
      }
    } catch (e) {
      _error = 'Error al cargar datos del usuario: $e';
      print('Error loading user data: $e');
    }
  }

  // REGISTRO
  Future<void> signUp(String name, String email, String password, String role) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. Crear usuario en Firebase Auth
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) throw Exception('No se pudo crear el usuario');

      // 2. Normalizar el rol
      final normalizedRole = role == 'administrador' ? 'admin' : 'client';

      // 3. Guardar datos en Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(firebaseUser.uid)
          .set({
        'name': name,
        'email': email,
        'role': normalizedRole,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 4. Cargar usuario en el provider ✅ USANDO EL NUEVO CONSTRUCTOR
      _user = UserModel(
        uid: firebaseUser.uid,
        name: name,
        email: email,
        role: normalizedRole,
        phone: null,
        address: null,
        createdAt: DateTime.now(),
      );

      notifyListeners();

    } on FirebaseAuthException catch (e) {
      _handleAuthError(e);
      rethrow;
    } catch (e) {
      _error = 'Error inesperado: $e';
      print('Error en signUp: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // INICIO DE SESIÓN
  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      final firebaseUser = userCredential.user;
      if (firebaseUser != null) {
        await _loadUserData(firebaseUser.uid);
      }
    } on FirebaseAuthException catch (e) {
      _handleAuthError(e);
      rethrow;
    } catch (e) {
      _error = 'Error inesperado: $e';
      print('Error en signIn: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // CERRAR SESIÓN
  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      _user = null;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cerrar sesión: $e';
      print('Error en signOut: $e');
      rethrow;
    }
  }

  // ACTUALIZAR PERFIL
  Future<void> updateProfile(String name, String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null && _user != null) {
        // Actualizar en Firestore
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .update({
          'name': name,
          'email': email,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Actualizar en el provider usando copyWith
        _user = _user!.copyWith(
          name: name,
          email: email,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = 'Error al actualizar perfil: $e';
      print('Error updating profile: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ACTUALIZAR INFORMACIÓN ADICIONAL
  Future<void> updateAdditionalInfo(String phone, String address) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null && _user != null) {
        // Actualizar en Firestore
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .update({
          'phone': phone,
          'address': address,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Actualizar en el provider
        _user = _user!.copyWith(
          phone: phone,
          address: address,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = 'Error al actualizar información: $e';
      print('Error updating additional info: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Manejar errores de Firebase Auth
  void _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        _error = 'Este email ya está registrado';
        break;
      case 'invalid-email':
        _error = 'El formato del email es inválido';
        break;
      case 'operation-not-allowed':
        _error = 'Operación no permitida';
        break;
      case 'weak-password':
        _error = 'La contraseña es demasiado débil';
        break;
      case 'user-disabled':
        _error = 'Esta cuenta ha sido deshabilitada';
        break;
      case 'user-not-found':
        _error = 'No existe una cuenta con este email';
        break;
      case 'wrong-password':
        _error = 'Contraseña incorrecta';
        break;
      case 'too-many-requests':
        _error = 'Demasiados intentos. Intenta más tarde';
        break;
      default:
        _error = 'Error de autenticación: ${e.message}';
        break;
    }
    print('Firebase Auth Error: ${e.code} - ${e.message}');
  }

  // Verificar si el usuario es administrador
  bool get isAdmin => _user?.isAdmin ?? false;

  // Verificar si el usuario es cliente
  bool get isClient => _user?.isClient ?? false;

  // Obtener nombre de usuario para mostrar
  String get displayName => _user?.name ?? 'Usuario';

  // Obtener rol para mostrar
  String get displayRole => _user?.displayRole ?? 'Usuario';

  // Verificar si hay un usuario autenticado
  bool get isAuthenticated => _user != null;

  // Obtener información del usuario para debug
  Map<String, dynamic> get userInfo {
    if (_user == null) return {};
    return {
      'uid': _user!.uid,
      'name': _user!.name,
      'email': _user!.email,
      'role': _user!.role,
      'isAdmin': _user!.isAdmin,
      'phone': _user!.phone,
      'address': _user!.address,
    };
  }
}