import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/app_theme.dart';

class DiagnosticScreen extends StatefulWidget {
  const DiagnosticScreen({super.key});

  @override
  State<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends State<DiagnosticScreen> {
  List<String> _diagnosticResults = [];
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _runDiagnostic();
  }

  Future<void> _runDiagnostic() async {
    setState(() {
      _isRunning = true;
      _diagnosticResults.clear();
    });

    await Future.delayed(const Duration(milliseconds: 500));
    _addResult('🔧 Iniciando diagnóstico de Firebase...');

    // Test 1: Firebase Auth
    try {
      final auth = FirebaseAuth.instance;
      _addResult('✅ Firebase Auth inicializado');
      _addResult('📍 App: ${auth.app.name}');
      _addResult('📍 Usuario actual: ${auth.currentUser?.email ?? "No autenticado"}');
    } catch (e) {
      _addResult('❌ Error con Firebase Auth: $e');
    }

    // Test 2: Firestore
    try {
      final firestore = FirebaseFirestore.instance;
      _addResult('✅ Firestore inicializado');
      _addResult('📍 App: ${firestore.app.name}');
    } catch (e) {
      _addResult('❌ Error con Firestore: $e');
    }

    // Test 3: Conectividad
    try {
      _addResult('🔧 Probando conectividad con Firebase...');
      await FirebaseAuth.instance.fetchSignInMethodsForEmail('test@test.com');
      _addResult('✅ Conectividad con Firebase Auth OK');
    } catch (e) {
      if (e is FirebaseAuthException) {
        if (e.code == 'operation-not-allowed') {
          _addResult('❌ PROBLEMA: Email/Password no habilitado en Firebase Console');
          _addResult('🔧 Solución: Ve a Firebase Console > Authentication > Sign-in method > Habilita Email/Password');
        } else {
          _addResult('✅ Firebase Auth responde (código: ${e.code})');
        }
      } else {
        _addResult('❌ Error de conectividad: $e');
      }
    }

    // Test 4: Firestore Write Test
    try {
      _addResult('🔧 Probando escritura en Firestore...');
      await FirebaseFirestore.instance
          .collection('test')
          .doc('diagnostic')
          .set({'timestamp': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      _addResult('✅ Escritura en Firestore OK');
    } catch (e) {
      _addResult('❌ Error escribiendo en Firestore: $e');
      _addResult('🔧 Posible problema con reglas de seguridad');
    }

    // Test 5: Configuración
    _addResult('🔧 Configuración actual:');
    _addResult('📍 Project ID: zenith-transporte-dev-238d1');
    _addResult('📍 Auth Domain: zenith-transporte-dev-238d1.firebaseapp.com');

    setState(() {
      _isRunning = false;
    });
  }

  void _addResult(String result) {
    setState(() {
      _diagnosticResults.add(result);
    });
  }

  Future<void> _testRegistration() async {
    setState(() {
      _isRunning = true;
      _diagnosticResults.add('🔧 Probando registro de usuario de prueba...');
    });

    try {
      final email = 'test-${DateTime.now().millisecondsSinceEpoch}@diagnostic.com';
      final password = '123456789';
      
      _addResult('🔧 Intentando crear usuario: $email');
      
      UserCredential result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result.user != null) {
        _addResult('✅ Usuario de prueba creado exitosamente!');
        _addResult('📍 UID: ${result.user!.uid}');
        
        // Eliminar usuario de prueba
        await result.user!.delete();
        _addResult('🗑️ Usuario de prueba eliminado');
        _addResult('');
        _addResult('🎉 EL REGISTRO FUNCIONA CORRECTAMENTE');
        _addResult('🔧 Si tu registro no funciona, verifica:');
        _addResult('   - Contraseña mínimo 6 caracteres');
        _addResult('   - Email con formato válido');
        _addResult('   - No usar email ya registrado');
      }
    } on FirebaseAuthException catch (e) {
      _addResult('❌ Error en registro de prueba: ${e.code}');
      _addResult('📝 Mensaje: ${e.message}');
      
      if (e.code == 'operation-not-allowed') {
        _addResult('');
        _addResult('🚨 PROBLEMA ENCONTRADO:');
        _addResult('Authentication Email/Password NO está habilitado');
        _addResult('');
        _addResult('🔧 SOLUCIÓN:');
        _addResult('1. Ve a Firebase Console');
        _addResult('2. Authentication > Sign-in method');
        _addResult('3. Habilita Email/Password');
      }
    } catch (e) {
      _addResult('❌ Error general: $e');
    }

    setState(() {
      _isRunning = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnóstico Firebase'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isRunning ? null : _runDiagnostic,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRunning ? null : _testRegistration,
                    icon: const Icon(Icons.science),
                    label: const Text('Probar Registro'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.primaryColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.terminal, color: AppTheme.secondaryColor),
                      const SizedBox(width: 8),
                      const Text(
                        'Resultados del Diagnóstico',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (_isRunning) ...[
                        const SizedBox(width: 16),
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentColor),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _diagnosticResults.length,
                      itemBuilder: (context, index) {
                        final result = _diagnosticResults[index];
                        Color textColor = Colors.white70;
                        
                        if (result.startsWith('✅')) textColor = Colors.green;
                        if (result.startsWith('❌')) textColor = Colors.red;
                        if (result.startsWith('🔧')) textColor = Colors.blue;
                        if (result.startsWith('📍')) textColor = Colors.amber;
                        if (result.startsWith('🎉')) textColor = Colors.greenAccent;
                        if (result.startsWith('🚨')) textColor = Colors.redAccent;
                        
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            result,
                            style: TextStyle(
                              color: textColor,
                              fontFamily: 'monospace',
                              fontSize: 13,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}