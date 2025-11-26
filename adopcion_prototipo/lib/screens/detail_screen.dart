import 'package:flutter/material.dart';
import '../models/pet.dart';
// 🛑 IMPORTACIÓN CORREGIDA: Apuntamos al nuevo formulario complejo
import 'adoption_application_form.dart'; 
import 'package:flutter/foundation.dart';

class DetailScreen extends StatelessWidget {
  final Pet pet;
  final Function(int) onNavigateToTab;

  const DetailScreen({super.key, required this.pet, required this.onNavigateToTab});

  // Función de traducción para campos que podrían venir en inglés (legacy data)
  String _translateValue(String value) {
    switch (value.toLowerCase()) {
      case 'macho':
      case 'male':
        return 'Macho';
      case 'hembra':
      case 'female':
        return 'Hembra';
      case 'high':
        return 'Alto';
      case 'medium':
        return 'Medio';
      case 'low':
        return 'Bajo';
      default:
        // Si el valor ya está en español o es una descripción, se devuelve directamente.
        return value;
    }
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: const Color(0xFF673AB7)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 15, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Aseguramos la traducción del género para la visualización del icono
    final translatedGender = _translateValue(pet.gender);
    
    // Traducimos el nivel de actividad
    final translatedActivityLevel = _translateValue(pet.activityLevel);
    // Traducimos el requerimiento de vivienda
    final translatedHousingRequirement = _translateValue(pet.housingRequirement);
    // Traducimos el estado de salud
    final translatedHealthStatus = _translateValue(pet.healthStatus);


    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(pet.name,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección de Imagen (sin Sliver, para tener control total)
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                image: pet.imageUrls != null && pet.imageUrls!.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(pet.imageUrls!.first),
                        fit: BoxFit.cover,
                        onError: (exception, stackTrace) {
                          debugPrint('Error al cargar imagen para ${pet.name}: $exception');
                        },
                      )
                    : null,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: pet.imageUrls == null || pet.imageUrls!.isEmpty
                  ? const Center(child: Icon(Icons.pets, size: 100, color: Colors.black45))
                  : null,
            ),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Adopta a ${pet.name}!',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF673AB7)),
                  ),
                  Text(
                    // Mostramos la ubicación del departamento de Perú
                    '${pet.breed} - ${pet.location}',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade700, fontStyle: FontStyle.italic),
                  ),
                  const Divider(height: 30, thickness: 1.5),

                  // Fila de Género y Edad
                  _buildDetailRow(
                      translatedGender == 'Macho' ? Icons.male : Icons.female,
                      'Género y Edad',
                      '$translatedGender (${pet.age} años)'), 
                  
                  // Fila de Descripción
                  _buildDetailRow(Icons.description, 'Acerca de ${pet.name}', pet.description),
                  
                  // Fila de Nivel de Actividad
                  _buildDetailRow(
                    Icons.run_circle_outlined, 
                    'Nivel de Actividad', 
                    translatedActivityLevel),
                  
                  // Fila de Requerimiento de Vivienda
                  _buildDetailRow(Icons.home, 'Requerimiento de Vivienda', translatedHousingRequirement),
                  
                  // Fila de Salud
                  _buildDetailRow(Icons.medical_services_outlined, 'Estado de Salud', translatedHealthStatus),
                  
                  const SizedBox(height: 30),

                  // Botón de Adopción (en el cuerpo, para que se desplace)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // 🛑 NAVEGACIÓN CORREGIDA AL NUEVO FORMULARIO COMPLEJO
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => AdoptionApplicationForm(pet: pet),
                          ),
                        );
                      },
                      icon: const Icon(Icons.favorite_border, color: Colors.white),
                      label: const Text('Comenzar Proceso de Adopción', style: TextStyle(color: Colors.white, fontSize: 18)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF673AB7), // Usamos el color principal
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30), // Espacio al final del scroll
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}