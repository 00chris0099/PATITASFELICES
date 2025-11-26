import 'package:cloud_firestore/cloud_firestore.dart';

/// Representa el perfil de un usuario que busca adoptar, basado en el cuestionario.
class AdoptionProfile {
  // El ID del usuario que también se usa como ID del documento en Firestore.
  final String userId; 
  
  final String experience;      // Ej: "Primer dueño", "Dueño experimentado"
  final String activityLevel;   // Ej: "Medio (paseos diarios cortos)", "Alto (correr/senderismo)"
  final String housingType;     // Ej: "Apartamento pequeño sin jardín", "Casa con patio grande"
  final String familySituation; // Ej: "Vive solo, sin niños ni otras mascotas", "Familia con niños < 10 años"
  final String petPreference;   // Ej: "Prefiero perros pequeños", "Busco un perro grande y tranquilo"
  final Timestamp? timestamp;   // Marca de tiempo de creación o última actualización

  AdoptionProfile({
    required this.userId,
    required this.experience,
    required this.activityLevel,
    required this.housingType,
    required this.familySituation,
    required this.petPreference,
    this.timestamp,
  });

  /// Método para convertir el objeto a un mapa JSON/Firestore para ser guardado.
  /// Se omite 'userId' ya que se utiliza como ID del documento.
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'experience': experience,
      'activityLevel': activityLevel,
      'housingType': housingType,
      'familySituation': familySituation,
      'petPreference': petPreference,
      // Usa FieldValue.serverTimestamp() para registrar la hora exacta en el servidor.
      'timestamp': FieldValue.serverTimestamp(), 
    };
  }

  /// Factory para crear un AdoptionProfile a partir de un DocumentSnapshot de Firestore.
  /// El nombre 'fromSnapshot' se utiliza para distinguirlo de un simple Map.
  factory AdoptionProfile.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) {
      // Una excepción más específica de Dart
      throw const FormatException('El documento de perfil de adopción no contiene datos.');
    }
    
    // Extracción segura de datos con fallback a cadena vacía
    return AdoptionProfile(
      // El userId se obtiene del ID del documento (snapshot.id)
      userId: snapshot.id,
      experience: data['experience'] ?? '',
      activityLevel: data['activityLevel'] ?? '',
      housingType: data['housingType'] ?? '',
      familySituation: data['familySituation'] ?? '',
      petPreference: data['petPreference'] ?? '',
      timestamp: data['timestamp'] as Timestamp?,
    );
  }
  
  // Factory para crear un AdoptionProfile a partir de un Map<String, dynamic> (ej. para pruebas o JSON).
  factory AdoptionProfile.fromMap(Map<String, dynamic> data) {
    return AdoptionProfile(
      // Asume que el userId está incluido si se usa esta factory
      userId: data['userId'] ?? '', 
      experience: data['experience'] ?? '',
      activityLevel: data['activityLevel'] ?? '',
      housingType: data['housingType'] ?? '',
      familySituation: data['familySituation'] ?? '',
      petPreference: data['petPreference'] ?? '',
      timestamp: data['timestamp'] as Timestamp?,
    );
  }
  
  // Para compatibilidad con el código existente que usaba fromFirestore (si se usa .withConverter())
  factory AdoptionProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> snapshot, 
      [SnapshotOptions? options]) {
    return AdoptionProfile.fromSnapshot(snapshot);
  }

  // Para compatibilidad con el código existente que usaba toJson
  Map<String, dynamic> toJson() => toMap();
}