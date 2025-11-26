import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'home_screen.dart'; 
import 'login_screen.dart'; 

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Flag para asegurar que la navegación solo ocurre una vez
  bool _isNavigating = false; 

  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }
  
  // Aseguramos que si el widget se destruye antes de navegar, 
  // se cancelen las operaciones pendientes.
  @override
  void dispose() {
    // Si tienes algún Timer o listener que no sea el Stream, deséchalo aquí
    super.dispose();
  }

  Future<void> _navigateToNextScreen() async {
    // Evita doble navegación si el método es llamado accidentalmente varias veces
    if (_isNavigating) return;
    _isNavigating = true;

    // 1. Espera el tiempo de visualización de la Splash Screen
    // (Este Future.delayed ya no debería ser el único control de la inicialización, 
    // ya que la lógica principal está en RootApp, pero lo mantenemos para UX).
    await Future.delayed(const Duration(seconds: 3));

    // 2. Obtiene el estado de autenticación (solo se ejecuta una vez).
    // Nota: El estado ya debe estar listo gracias al FutureBuilder en main.dart.
    final User? user = await FirebaseAuth.instance.authStateChanges().first;

    final Widget nextScreen = user == null ? const LoginScreen() : const HomeScreen();

    // 3. [CORRECCIÓN CRÍTICA] Solo navegamos si el widget sigue montado (para evitar el crash)
    if (mounted) { 
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => nextScreen),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, 
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // [CORRECCIÓN] Usamos errorBuilder para manejar la excepción 
            // de la imagen faltante ("Unable to load asset...").
            Image.asset(
              'assets/images/Gemini_Generated_Image_cdm6tbcdm6tbcdm6.png',
              width: 250, 
              height: 250,
              errorBuilder: (context, error, stackTrace) {
                // Si la imagen falla (porque no existe o está mal nombrada), 
                // se muestra un ícono de reemplazo.
                return const Icon(Icons.pets, size: 100, color: Colors.deepPurple);
              },
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.orangeAccent),
            ),
          ],
        ),
      ),
    );
  }
}