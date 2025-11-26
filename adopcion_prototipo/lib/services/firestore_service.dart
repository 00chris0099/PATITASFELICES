import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/pet.dart'; 
import '../models/adoption_profile.dart'; 
import '../models/adoption_application.dart'; 

class FirestoreService extends ChangeNotifier {
  
  // Las instancias de Firebase serán inicializadas en ensureAuthenticated()
  late final FirebaseFirestore _db;
  late final FirebaseAuth _auth;
  
  final String _appId; 
  final String _initialAuthToken; 
  
  bool _isInitialized = false;

  FirestoreService({required String appId, required String initialAuthToken}) 
    : _appId = appId,
      _initialAuthToken = initialAuthToken;

  String get appId => _appId; 
  bool get isInitialized => _isInitialized;
  String? get currentUserId => _auth.currentUser?.uid;

  
  Future<void> ensureAuthenticated() async {
    if (_isInitialized) return;

    try {
      _db = FirebaseFirestore.instance;
      _auth = FirebaseAuth.instance;

      if (_initialAuthToken.isNotEmpty) {
        await _auth.signInWithCustomToken(_initialAuthToken);
        debugPrint("Firebase: Sesión iniciada con token personalizado.");
      } else {
        await _auth.signInAnonymously();
        debugPrint("Firebase: Sesión iniciada anónimamente.");
      }
      
      _isInitialized = true;
      notifyListeners(); 
      
    } catch (e) {
      debugPrint('Error al iniciar sesión/inicializar: $e');
      rethrow; 
    }
  }
  
  void _checkInitialization() {
    if (!_isInitialized) {
      throw Exception("FirestoreService no ha sido inicializado. Llama a ensureAuthenticated() primero.");
    }
  }

  // -----------------------------------------------------------------
  // RUTAS DE COLECCIÓN
  // -----------------------------------------------------------------
  
  CollectionReference<Map<String, dynamic>> get _petsCollection {
    _checkInitialization();
    return _db.collection('artifacts')
        .doc(_appId) 
        .collection('public')
        .doc('data')
        .collection('pets');
  }

  CollectionReference<Map<String, dynamic>> get _applicationsCollection {
    _checkInitialization();
    return _db.collection('artifacts')
        .doc(_appId) 
        .collection('public')
        .doc('data')
        .collection('applications'); 
  }

  CollectionReference<Map<String, dynamic>> get _usersCollection {
    _checkInitialization();
    return _db.collection('users');
  }

  // -------------------------------------------------------------------------
  // --- PETS COLLECTION OPERATIONS ---
  // -------------------------------------------------------------------------

  /// Obtiene un Stream de todas las mascotas (no adoptadas) con filtros.
  Stream<List<Pet>> getPets({String? species, String? location}) {
    _checkInitialization();
    Query<Map<String, dynamic>> query = _petsCollection;

    // Filtra las que NO han sido adoptadas
    query = query.where('isAdopted', isEqualTo: false); 

    if (species != null && species.isNotEmpty && species != 'Todas las especies') {
        query = query.where('species', isEqualTo: species);
    }
    if (location != null && location.isNotEmpty && location != 'Cualquier lugar') {
        query = query.where('location', isEqualTo: location);
    }

    return query.snapshots().map((snapshot) {
      // Nota: Aquí asumimos que Pet.fromFirestore maneja DocumentSnapshot correctamente.
      return snapshot.docs.map((doc) => Pet.fromFirestore(doc)).toList();
    });
  }
  
  /// NUEVO: Obtiene un Stream de mascotas que SÍ están adoptadas.
  Stream<List<Pet>> getPetsAdoptedStream() {
    _checkInitialization();
    Query<Map<String, dynamic>> query = _petsCollection
        .where('isAdopted', isEqualTo: true)
        .orderBy('postedDate', descending: true); 

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Pet.fromFirestore(doc)).toList();
    });
  }

  Future<void> addPet(Pet pet) async {
    _checkInitialization();
    if (currentUserId == null) {
      throw Exception("No se puede agregar mascota: el usuario no está autenticado.");
    }
    final petData = pet.toJson();
    petData['ownerId'] = currentUserId; 
    
    try {
      await _petsCollection.add(petData); 
      debugPrint('Mascota agregada: ${pet.name}');
    } catch (e) {
      debugPrint('Error al agregar mascota: $e');
      rethrow;
    }
  }

  Future<void> updatePet(Pet pet) async {
    _checkInitialization();
    if (pet.id.isEmpty) {
      throw Exception("El ID de la Mascota no puede estar vacío para la actualización.");
    }
    try {
      await _petsCollection.doc(pet.id).update(pet.toJson());
      debugPrint('Mascota actualizada: ${pet.name}');
    } catch (e) {
      debugPrint('Error al actualizar mascota ${pet.id}: $e');
      rethrow;
    }
  }
  
  Future<void> deletePet(String petId) async {
    _checkInitialization();
    try {
      await _petsCollection.doc(petId).delete();
      debugPrint('Mascota eliminada: $petId');
    } catch (e) {
      debugPrint('Error al eliminar mascota $petId: $e');
      rethrow;
    }
  }
  
  // -------------------------------------------------------------------------
  // --- ADOPTION APPLICATION OPERATIONS (Seguimiento y Cierre) ---
  // -------------------------------------------------------------------------

  /// Obtiene un Stream de todas las solicitudes enviadas por el usuario actual.
  Stream<List<AdoptionApplication>> getUserApplicationsStream() {
    _checkInitialization();
    final userId = currentUserId;
    if (userId == null) {
      return Stream.value([]);
    }

    final query = _applicationsCollection
        .where('applicantId', isEqualTo: userId)
        .orderBy('submittedAt', descending: true); 

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => AdoptionApplication.fromFirestore(doc)).toList();
    });
  }

  /// Envía la solicitud de adopción completa.
  Future<void> submitAdoptionApplication(AdoptionApplication application) async {
    _checkInitialization();
    if (currentUserId == null) {
      // 🛑 Error: No se puede proceder sin un usuario autenticado.
      throw Exception("No se puede enviar la solicitud: el usuario no está autenticado.");
    }
    
    // 1. Convertir el modelo a JSON (esto no incluye submittedAt/applicantId)
    final data = application.toJson();
    
    // 2. Añadir campos críticos para la base de datos y la seguridad
    data['applicantId'] = currentUserId;
    data['status'] = 'En Evaluación (Vetting)'; 
    data['submittedAt'] = FieldValue.serverTimestamp();

    try {
      // 🛑 Intentar la inserción
      await _applicationsCollection.add(data);
      debugPrint('Solicitud de adopción enviada para ${application.petName} por $currentUserId');
    } on FirebaseException catch (e) {
       // Si falla, imprime el error de Firebase detallado (ej. Permiso denegado)
       debugPrint('Error de Firebase al enviar solicitud: ${e.code} - ${e.message}');
       rethrow;
    } catch (e) {
      debugPrint('Error desconocido al enviar solicitud de adopción: $e');
      rethrow;
    }
  }
  
  /// Marca una solicitud y la mascota como adoptadas en un Batch.
  Future<void> markPetAsAdopted(String applicationId, String petId) async {
    _checkInitialization();
    
    final batch = _db.batch();

    // 1. Actualizar el estado de la Solicitud
    final applicationRef = _applicationsCollection.doc(applicationId);
    batch.update(applicationRef, {
      'status': 'Adopción Definitiva y Cerrada',
      'closedAt': FieldValue.serverTimestamp(),
    });

    // 2. Actualizar el estado de la Mascota
    final petRef = _petsCollection.doc(petId);
    batch.update(petRef, {
      'isAdopted': true,
      'adoptedAt': FieldValue.serverTimestamp(),
    });

    try {
      await batch.commit();
      debugPrint('✅ Adopción finalizada: Mascota $petId marcada como adoptada.');
    } catch (e) {
      debugPrint('❌ Error en el batch de adopción definitiva: $e');
      rethrow;
    }
  }

  // -------------------------------------------------------------------------
  // --- USER PROFILE OPERATIONS ---
  // -------------------------------------------------------------------------

  Future<void> saveAdoptionProfile(AdoptionProfile profile) async {
    _checkInitialization();
    final userId = currentUserId;
    if (userId == null) {
      throw Exception("No se puede guardar el perfil: el usuario no está autenticado.");
    }

    try {
      await _usersCollection.doc(userId).set(
        profile.toJson(),
        SetOptions(merge: true),
      );
      debugPrint('Perfil de adopción guardado para el usuario: $userId');
    } on FirebaseException catch (e) {
      debugPrint('Error al guardar el perfil: $e');
      rethrow; 
    } catch (e) {
      debugPrint('Error desconocido al guardar el perfil: $e');
      rethrow;
    }
  }

  Future<bool> checkIfAdoptionProfileExists(String userId) async {
    _checkInitialization();
    try {
      final docSnapshot = await _usersCollection.doc(userId).get();
      return docSnapshot.exists;
    } catch (e) {
      debugPrint('Error al verificar el perfil: $e');
      return false; 
    }
  }

  Future<AdoptionProfile?> getAdoptionProfile(String userId) async {
    _checkInitialization();
    try {
      final docSnapshot = await _usersCollection.doc(userId).get();
      if (docSnapshot.exists && docSnapshot.data() != null) {
        return AdoptionProfile.fromFirestore(docSnapshot);
      }
      return null;
    } catch (e) {
      debugPrint('Error al obtener el perfil: $e');
      return null;
    }
  }
}