import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream del usuario actual
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Usuario actual
  User? get currentUser => _auth.currentUser;

  // Iniciar sesión
  Future<UserCredential?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Actualizar última conexión
      if (result.user != null) {
        await _updateLastLogin(result.user!.uid);
      }
      
      return result;
    } on FirebaseAuthException catch (e) {
      debugPrint('Error de autenticación: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error al iniciar sesión: $e');
      rethrow;
    }
  }

  // Registrar usuario
  Future<UserCredential?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String nombre,
    required String apellido,
    RolUsuario rol = RolUsuario.conductor,
  }) async {
    try {
      debugPrint('🔧 AuthService: Iniciando registro para $email');
      
      // Verificar que Firebase esté inicializado
      if (_auth.app == null) {
        debugPrint('❌ Error: Firebase Auth no está inicializado');
        throw FirebaseAuthException(
          code: 'app-not-initialized',
          message: 'Firebase no está configurado correctamente',
        );
      }

      debugPrint('🔧 AuthService: Creando usuario en Firebase Auth...');
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (result.user != null) {
        debugPrint('✅ AuthService: Usuario creado exitosamente - UID: ${result.user!.uid}');
        
        // Actualizar display name
        await result.user!.updateDisplayName('$nombre $apellido');
        debugPrint('✅ AuthService: Display name actualizado');

        // Crear documento del usuario en Firestore
        debugPrint('🔧 AuthService: Creando documento en Firestore...');
        Usuario nuevoUsuario = Usuario(
          id: result.user!.uid,
          nombre: nombre,
          apellido: apellido,
          email: email.trim(),
          rol: rol,
          activo: true,
          fechaCreacion: DateTime.now(),
        );

        try {
          await _firestore
              .collection('usuarios')
              .doc(result.user!.uid)
              .set(nuevoUsuario.toMap());
          debugPrint('✅ AuthService: Documento creado en Firestore exitosamente');
        } catch (firestoreError) {
          debugPrint('⚠️ AuthService: Error al crear documento en Firestore: $firestoreError');
          // No rethrow aquí, el usuario ya está creado en Auth
        }
      } else {
        debugPrint('❌ AuthService: Error - UserCredential no tiene usuario');
      }

      return result;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ AuthService FirebaseAuthException: ${e.code} - ${e.message}');
      
      // Mensajes más específicos para debugging
      switch (e.code) {
        case 'operation-not-allowed':
          debugPrint('❌ El método de registro email/password no está habilitado en Firebase Console');
          break;
        case 'weak-password':
          debugPrint('❌ La contraseña debe tener al menos 6 caracteres');
          break;
        case 'email-already-in-use':
          debugPrint('❌ Ya existe una cuenta con este email');
          break;
        case 'invalid-email':
          debugPrint('❌ Formato de email inválido');
          break;
        case 'network-request-failed':
          debugPrint('❌ Error de red - verificar conexión a internet');
          break;
        default:
          debugPrint('❌ Error no manejado: ${e.code}');
      }
      
      rethrow;
    } catch (e) {
      debugPrint('❌ AuthService Error general: $e');
      rethrow;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Error al cerrar sesión: $e');
      rethrow;
    }
  }

  // Obtener datos del usuario actual
  Future<Usuario?> getCurrentUserData() async {
    try {
      if (currentUser != null) {
        DocumentSnapshot doc = await _firestore
            .collection('usuarios')
            .doc(currentUser!.uid)
            .get();

        if (doc.exists) {
          return Usuario.fromMap(
            doc.data() as Map<String, dynamic>,
            doc.id,
          );
        }
      }
      return null;
    } catch (e) {
      print('Error al obtener datos del usuario: $e');
      return null;
    }
  }

  // Actualizar última conexión
  Future<void> _updateLastLogin(String userId) async {
    try {
      await _firestore.collection('usuarios').doc(userId).update({
        'ultimaConexion': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      print('Error al actualizar última conexión: $e');
    }
  }

  // Resetear contraseña
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print('Error al enviar email de reset: $e');
      rethrow;
    }
  }

  // Actualizar perfil de usuario
  Future<void> updateUserProfile(Usuario usuarioActualizado) async {
    try {
      await _firestore
          .collection('usuarios')
          .doc(usuarioActualizado.id)
          .update(usuarioActualizado.toMap());
    } catch (e) {
      print('Error al actualizar perfil: $e');
      rethrow;
    }
  }
}