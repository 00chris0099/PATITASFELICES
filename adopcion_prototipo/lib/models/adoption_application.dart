import 'package:cloud_firestore/cloud_firestore.dart';

class AdoptionApplication {
  final String id; // ID del documento de Firestore
  final String petId;
  final String petName;
  final String status; // ✅ CAMPO AÑADIDO: Estado de seguimiento
  final String applicantId; // ID del usuario que aplica
  
  // Identificación Personal
  final String fullName;
  final String dniNumber; // DNI o CE
  final String birthDate; 
  
  // Información de Contacto y Jurisdicción
  final String address;
  final String district;
  final String province;
  final String phoneNumber;
  final String email;

  // Documentos de Respaldo (Guardamos URLs)
  final String dniCopyUrl;
  final String utilityBillUrl; 

  // Aceptación legal
  final bool acceptedPolicy;
  final DateTime submittedAt;

  AdoptionApplication({
    this.id = '',
    required this.petId,
    required this.petName,
    this.status = 'En Evaluación (Vetting)', // Valor por defecto
    this.applicantId = '',
    required this.fullName,
    required this.dniNumber,
    required this.birthDate,
    required this.address,
    required this.district,
    required this.province,
    required this.phoneNumber,
    required this.email,
    required this.dniCopyUrl,
    required this.utilityBillUrl,
    this.acceptedPolicy = false,
    // 🛑 CORRECCIÓN: Hacemos submittedAt opcional en la creación del objeto
    DateTime? submittedAt, 
  }) : submittedAt = submittedAt ?? DateTime.now(); // Asigna valor por defecto si es nulo

  Map<String, dynamic> toJson() {
    // Nota: submittedAt (fecha) se añade como FieldValue.serverTimestamp() en FirestoreService
    return {
      'petId': petId,
      'petName': petName,
      'fullName': fullName,
      'dniNumber': dniNumber,
      'birthDate': birthDate,
      'address': address,
      'district': district,
      'province': province,
      'phoneNumber': phoneNumber,
      'email': email,
      'dniCopyUrl': dniCopyUrl,
      'utilityBillUrl': utilityBillUrl,
      'acceptedPolicy': acceptedPolicy,
    };
  }
  
  // ✅ ACTUALIZACIÓN: Constructor para leer desde Firestore (incluye status)
  AdoptionApplication.fromFirestore(DocumentSnapshot doc)
      : id = doc.id,
        petId = doc.get('petId') as String? ?? 'N/A',
        petName = doc.get('petName') as String? ?? 'N/A',
        // 🛑 Mapeo del campo 'status'
        status = doc.get('status') as String? ?? 'Desconocido', 
        applicantId = doc.get('applicantId') as String? ?? 'N/A',
        fullName = doc.get('fullName') as String? ?? 'N/A',
        dniNumber = doc.get('dniNumber') as String? ?? 'N/A',
        birthDate = doc.get('birthDate') as String? ?? 'N/A',
        address = doc.get('address') as String? ?? 'N/A',
        district = doc.get('district') as String? ?? 'N/A',
        province = doc.get('province') as String? ?? 'N/A',
        phoneNumber = doc.get('phoneNumber') as String? ?? 'N/A',
        email = doc.get('email') as String? ?? 'N/A',
        dniCopyUrl = doc.get('dniCopyUrl') as String? ?? 'N/A',
        utilityBillUrl = doc.get('utilityBillUrl') as String? ?? 'N/A',
        acceptedPolicy = doc.get('acceptedPolicy') as bool? ?? false,
        submittedAt = (doc.get('submittedAt') as Timestamp?)?.toDate() ?? DateTime.now();
}