import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:provider/provider.dart';

import 'screens/login_screen.dart'; 
import 'screens/home_screen.dart'; 
import 'screens/profile_questionnaire_screen.dart'; 
import 'models/adoption_profile.dart'; 
import 'firebase_options.dart'; 
import 'services/pet_service.dart'; 
import 'services/firestore_service.dart'; 
import 'screens/splash_screen.dart'; 

// --- VARIABLES GLOBALES (Acceso seguro) ---
const String injectedAppId = 
  String.fromEnvironment('__app_id', defaultValue: 'dogmeet-77783');
const String injectedAuthToken = 
  String.fromEnvironment('__initial_auth_token', defaultValue: '');

final PetService _petService = PetService();
final FirestoreService _firestoreService = FirestoreService(
  appId: injectedAppId, 
  initialAuthToken: injectedAuthToken,
);

// ----------------------------------------------------

void main() async {
  // 1. OBLIGATORIO: Asegura que los widgets de Flutter estén inicializados
  WidgetsFlutterBinding.ensureInitialized(); 

  // 2. Inicializa Firebase de forma asíncrona
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // 3. Ejecuta la app envuelta en los MultiProviders
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<FirestoreService>.value(value: _firestoreService), 
        ChangeNotifierProvider<PetService>.value(value: _petService),
      ],
      child: const RootApp(),
    ),
  );
}

// Un nuevo Widget que maneja toda la inicialización y carga de datos
class RootApp extends StatefulWidget {
  const RootApp({super.key});

  @override
  State<RootApp> createState() => _RootAppState();
}

class _RootAppState extends State<RootApp> {
  late final Future<void> _initializationFuture;

  @override
  void initState() {
    super.initState();
    // Microtask para evitar errores de context en initState
    _initializationFuture = Future.microtask(() => _initializeServices(context));
  }

  Future<void> _initializeServices(BuildContext context) async {
    final fsService = Provider.of<FirestoreService>(context, listen: false);
    
    // Espera a que el usuario se autentique (anónima o con token)
    await fsService.ensureAuthenticated(); 
    
    final petService = Provider.of<PetService>(context, listen: false);
    // Espera a que los datos iniciales sean cargados
    await petService.ensureDataLoaded(fsService); 

    debugPrint("¡Inicialización de Firebase y carga de datos completada!");
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DOGMEET',
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: FutureBuilder<void>(
        future: _initializationFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          } 
          
          if (snapshot.hasError) {
            final error = snapshot.error.toString();
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Text(
                    "Error al cargar la aplicación. Detalles: $error", 
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            );
          }
          
          // 🏆 Si la inicialización de servicios es exitosa, pasamos al manejador de autenticación.
          return const AuthWrapper();
        },
      ),
    );
  }
}

// =================================================================
// WIDGET: MANEJA EL FLUJO DE AUTENTICACIÓN Y PERFIL DE ADOPCIÓN
// =================================================================

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  // Función para verificar si el perfil existe en Firestore
  Future<bool> _checkProfileExists(String userId) async {
    // 🛑 CORRECCIÓN CLAVE: Usamos la colección 'users' para verificar el perfil.
    final docRef = FirebaseFirestore.instance.collection('users').doc(userId); 
    final docSnapshot = await docRef.get();
    return docSnapshot.exists;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen(); 
        }
        
        final user = authSnapshot.data;

        if (user != null) {
          // Usuario autenticado. Ahora verificamos su perfil.
          return FutureBuilder<bool>(
            // Usamos el servicio de Firestore para acceder al check (opcional, pero más limpio)
            future: _checkProfileExists(user.uid),
            builder: (context, profileSnapshot) {
              if (profileSnapshot.connectionState == ConnectionState.waiting) {
                // Mostrar pantalla de carga ligera mientras se verifica el perfil
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              final profileExists = profileSnapshot.data ?? false;

              if (profileExists) {
                // Perfil existe: Ir a la pantalla principal
                return const HomeScreen(); 
              } else {
                // Perfil NO existe: Obligar a completar el cuestionario
                return const ProfileQuestionnaireScreen(); 
              }
            },
          );
        }
        
        // Usuario NO autenticado: Mostrar pantalla de Login
        return const LoginScreen();
      },
    );
  }
}