import 'package:flutter/material.dart';
import '../models/pet.dart';

class PetCard extends StatelessWidget {
  final Pet pet;
  final VoidCallback onTap;

  const PetCard({
    super.key,
    required this.pet,
    required this.onTap,
  });

  // [ELIMINADO]: Eliminamos el getter petImagePath porque ya no construimos 
  // una ruta de asset local, sino que usamos la URL de red directamente.

  @override
  Widget build(BuildContext context) {
    // Obtenemos la primera URL, o una cadena vacía si no hay imágenes.
    final String imageUrl = pet.imageUrls.isNotEmpty ? pet.imageUrls.first : '';

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3), 
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. SECCIÓN DE IMAGEN ---
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16.0)),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                // [CORRECCIÓN CRÍTICA] Usamos un Ternary Operator para decidir si cargar de la red o usar un placeholder.
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl, // <-- Cargamos la URL de Internet (ej. ImgBB)
                        fit: BoxFit.cover,
                        // Añadimos errorBuilder para manejar fallos de red o datos inválidos.
                        errorBuilder: (context, error, stackTrace) {
                          // Esto mostrará el ícono de error si la URL de red falla o es inválida.
                          return const Center(
                            child: Icon(
                              Icons.broken_image, 
                              size: 60, 
                              color: Colors.red,
                            ),
                          );
                        },
                        // Se puede añadir un placeholder si la imagen tarda en cargar:
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                      )
                    // Fallback si no hay ninguna URL en la lista (Muestra el icono local)
                    : const Center(
                        child: Icon(
                          Icons.pets,
                          size: 60,
                          color: Colors.grey,
                        ),
                      ),
              ),
            ),

            // --- 2. SECCIÓN DE INFORMACIÓN ---
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF673AB7), // Color primario
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.pin_drop, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      // pet.location viene de Firestore. Asegúrate de que no dice "New York"
                      Text('${pet.breed} - ${pet.location}', style: const TextStyle(color: Colors.grey)), 
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Edad: ${pet.age} años | Género: ${pet.gender}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}