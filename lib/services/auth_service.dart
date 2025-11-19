import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ✅ AÑADIR ESTA IMPORTACIÓN
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance; // ✅ INSTANCIA DE FIRESTORE

  Future<UserModel?> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser != null) {
        // Cargar usuario desde Firestore
        final userDoc = await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();

        if (userDoc.exists) {
          final user = UserModel.fromFirestore(userDoc);

          // Guardar en shared preferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userId', firebaseUser.uid);
          await prefs.setString('userRole', user.role);
          await prefs.setString('userEmail', user.email);
          await prefs.setString('userName', user.name);

          return user;
        }
      }
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  Future<bool> register(String name, String email, String password, String role) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser != null) {
        // Normalizar el rol
        final normalizedRole = role == 'administrador' ? 'admin' : 'client';

        // Crear usuario en Firestore
        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set({
          'name': name,
          'email': email,
          'role': normalizedRole,
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Guardar en shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', firebaseUser.uid);
        await prefs.setString('userRole', normalizedRole);
        await prefs.setString('userEmail', email);
        await prefs.setString('userName', name);

        return true;
      }
      return false;
    } catch (e) {
      print('Register error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('userRole');
    await prefs.remove('userEmail');
    await prefs.remove('userName');
    await _auth.signOut();
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userId') != null && _auth.currentUser != null;
  }

  Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userRole');
  }

  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userId');
  }

  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userEmail');
  }

  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userName');
  }

  // Metodo para obtener el usuario actual desde Firestore
  Future<UserModel?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');

      if (userId != null && _auth.currentUser != null) {
        final userDoc = await _firestore
            .collection('users')
            .doc(userId)
            .get();

        if (userDoc.exists) {
          return UserModel.fromFirestore(userDoc);
        }
      }
      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  // Metodo para verificar si el usuario es administrador
  Future<bool> isAdmin() async {
    final role = await getUserRole();
    return role == 'admin' || role == 'administrador';
  }

  // Metodo para verificar si el usuario es cliente
  Future<bool> isClient() async {
    final role = await getUserRole();
    return role == 'client' || role == 'cliente';
  }

  // Metodo para actualizar perfil
  Future<bool> updateProfile(String name, String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');

      if (userId != null) {
        await _firestore
            .collection('users')
            .doc(userId)
            .update({
          'name': name,
          'email': email,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Actualizar shared preferences
        await prefs.setString('userName', name);
        await prefs.setString('userEmail', email);

        return true;
      }
      return false;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  // Metodo para actualizar información adicional
  Future<bool> updateAdditionalInfo(String phone, String address) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');

      if (userId != null) {
        await _firestore
            .collection('users')
            .doc(userId)
            .update({
          'phone': phone,
          'address': address,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        return true;
      }
      return false;
    } catch (e) {
      print('Error updating additional info: $e');
      return false;
    }
  }

  // Método para cambiar contraseña
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user != null && user.email != null) {
        // Reautenticar al usuario
        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: currentPassword,
        );

        await user.reauthenticateWithCredential(credential);

        // Cambiar contraseña
        await user.updatePassword(newPassword);
        return true;
      }
      return false;
    } catch (e) {
      print('Error changing password: $e');
      return false;
    }
  }

  // Método para enviar reset de contraseña
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } catch (e) {
      print('Error sending password reset email: $e');
      return false;
    }
  }

  // Metodo para obtener información básica del usuario sin Firestore
  Future<Map<String, String?>> getUserBasicInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'userId': prefs.getString('userId'),
      'userRole': prefs.getString('userRole'),
      'userEmail': prefs.getString('userEmail'),
      'userName': prefs.getString('userName'),
    };
  }
}