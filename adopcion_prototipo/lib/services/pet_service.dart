import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_service.dart'; // Importamos el servicio de base de datos
import '../models/pet.dart'; 

class PetService extends ChangeNotifier {
  
  // Mantenemos estas instancias SOLO para la lógica interna de _insertInitialData
  late final FirebaseAuth _auth;
  late final FirebaseFirestore _db;
  
  String? _currentAppId; // Usado para construir la ruta de la colección para la inserción
  bool _isDataLoaded = false; 

  PetService();

  // 🛠️ MÉTODO DE CARGA DE DATOS CORREGIDO: Acepta la instancia de FS como dependencia.
  /// Llama a esta función en main.dart para asegurar la existencia de datos iniciales.
  Future<void> ensureDataLoaded(FirestoreService fsService) async {
    if (_isDataLoaded) return;
    
    // 1. Asignar dependencias internas necesarias para la inserción
    _auth = FirebaseAuth.instance;
    _db = FirebaseFirestore.instance;
    _currentAppId = fsService.appId; // Lee el App ID del servicio de Firestore

    // 2. Lógica de verificación e inserción
    debugPrint("Comprobando si se necesitan datos iniciales en Firestore...");
    try {
      final snapshot = await _petsCollectionForInsertion.limit(1).get();

      if (snapshot.docs.isEmpty) {
        debugPrint("¡La colección está vacía! Insertando los 5 datos de Perú en español...");
        await _insertInitialData();
      } else {
        debugPrint("Datos iniciales ya existen. No se requiere inserción.");
      }
      _isDataLoaded = true;
      notifyListeners(); 
    } catch (e) {
        debugPrint("Error al verificar/insertar datos iniciales: $e");
    }
  }

  // Colección para datos públicos compartidos (usada SÓLO para la inserción inicial)
  CollectionReference<Map<String, dynamic>> get _petsCollectionForInsertion {
    if (_currentAppId == null) {
      throw Exception("PetService no ha sido inicializado. Llama a ensureDataLoaded primero.");
    }
    // NOTA: Esta ruta DEBE ser idéntica a la usada en FirestoreService
    final path = 'artifacts/$_currentAppId/public/data/pets';
    return _db.collection(path);
  }

  // Lógica para insertar datos ficticios
  Future<void> _insertInitialData() async {
    final currentUserId = _auth.currentUser?.uid ?? 'anonymous_owner';

    // 🛑 CORRECCIÓN CLAVE: Pasamos un ID vacío ('') al constructor Pet.
    final List<Pet> initialPets = [
        Pet(
          id: '', // ✅ CORRECCIÓN: ID temporal para satisfacer el constructor
          name: 'Max', breed: 'Labrador Retriever', age: 3, gender: 'Macho', 
          description: 'Amigable y enérgico, perfecto para una familia activa.',
          location: 'Lima', imageUrls: ['https://placehold.co/400x300/F4D35E/000?text=Max'], 
          activityLevel: 'Alto', housingRequirement: 'Casa grande con patio o jardín', 
          healthStatus: 'Saludable, con vacunas al día', postedDate: DateTime.now().subtract(const Duration(days: 5)), 
          species: 'Perro', ownerId: currentUserId,
        ),
        Pet(
          id: '', // ✅ CORRECCIÓN
          name: 'Luna', breed: 'Siamese', age: 1, gender: 'Hembra', 
          description: 'Curiosa y juguetona, ama las siestas al sol y es muy cariñosa.',
          location: 'Arequipa', imageUrls: ['https://placehold.co/400x300/E84855/000?text=Luna'],
          activityLevel: 'Medio', housingRequirement: 'Apartamento o casa pequeña', 
          healthStatus: 'Desparasitada y esterilizada', postedDate: DateTime.now().subtract(const Duration(days: 2)), 
          species: 'Gato', ownerId: currentUserId,
        ),
        Pet(
          id: '', // ✅ CORRECCIÓN
          name: 'Coco', breed: 'Poodle Miniatura', age: 5, gender: 'Hembra', 
          description: 'Tranquila y leal, ideal para personas mayores o un hogar con niños calmados.',
          location: 'Cusco', imageUrls: ['https://placehold.co/400x300/4056A1/000?text=Coco'],
          activityLevel: 'Bajo', housingRequirement: 'Casa pequeña o apartamento tranquilo', 
          healthStatus: 'Necesita seguimiento dental', postedDate: DateTime.now().subtract(const Duration(days: 10)), 
          species: 'Perro', ownerId: currentUserId,
        ),
        Pet(
          id: '', // ✅ CORRECCIÓN
          name: 'Rayo', breed: 'Pastor Alemán', age: 2, gender: 'Macho', 
          description: 'Inteligente y protector, busca un hogar con experiencia en la raza y espacio para correr.',
          location: 'Piura', imageUrls: ['https://placehold.co/400x300/4F7CAC/000?text=Rayo'],
          activityLevel: 'Alto', housingRequirement: 'Casa Grande con Patio/Jardín', 
          healthStatus: 'En excelente estado físico', postedDate: DateTime.now().subtract(const Duration(days: 1)), 
          species: 'Perro', ownerId: currentUserId,
        ),
        Pet(
          id: '', // ✅ CORRECCIÓN
          name: 'Milo', breed: 'Maine Coon', age: 4, gender: 'Macho', 
          description: 'Gato grande y peludo, muy sociable. Es tranquilo y se lleva bien con otros animales.',
          location: 'Trujillo', imageUrls: ['https://placehold.co/400x300/6A8EAE/000?text=Milo'],
          activityLevel: 'Medio', housingRequirement: 'Apartamento o Casa (necesita rascador grande)', 
          healthStatus: 'Necesita cepillado diario', postedDate: DateTime.now().subtract(const Duration(days: 7)), 
          species: 'Gato', ownerId: currentUserId,
        ),
    ];

    final batch = _db.batch();
    for (var pet in initialPets) {
      // Usamos la colección local para la inserción
      final docRef = _petsCollectionForInsertion.doc(); 
      final data = pet.toJson();
      // Aseguramos el timestamp para el ordenamiento
      data['timestamp'] = FieldValue.serverTimestamp(); 
      batch.set(docRef, data); 
    }
    await batch.commit();
    debugPrint("Datos iniciales de mascotas insertados exitosamente (5 documentos).");
  }

  // ------------------------------------------------------------------------
  // Método para obtener el stream de todas las mascotas (DELEGACIÓN)
  // ------------------------------------------------------------------------

  /// Obtiene un Stream de mascotas desde FirestoreService, aplicando filtros.
  Stream<List<Pet>> getPetsStream(BuildContext context, {String? species, String? location}) {
    final fsService = Provider.of<FirestoreService>(context, listen: false);
    return fsService.getPets(
      species: species, 
      location: location,
    );
  }
}