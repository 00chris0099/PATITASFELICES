import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pet.dart';
import '../services/firestore_service.dart';

class AdoptedPetsScreen extends StatelessWidget {
  const AdoptedPetsScreen({super.key});

  // Widget para mostrar la tarjeta de una mascota adoptada
  Widget _buildAdoptedPetCard(BuildContext context, Pet pet) {
    final bool hasImage = pet.imageUrls != null && pet.imageUrls.isNotEmpty;
    final String imageUrl = hasImage
        ? pet.imageUrls!.first
        : 'https://placehold.co/200x200/CCCCCC/000000/png?text=Adoptado';

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Imagen de la Mascota
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ColorFiltered(
                  // Aplica un filtro para oscurecer/dar un toque de nostalgia a la foto
                  colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.3),
                    BlendMode.darken,
                  ),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.pink.shade50,
                      child: const Center(child: Icon(Icons.pets, size: 50, color: Colors.black45)),
                    ),
                  ),
                ),
              ),
              // Información de la Mascota
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pet.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)),
                    Text(pet.breed, style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                    Text('Edad: ${pet.age} años', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
          
          // Etiqueta de ADOPTADO
          Positioned(
            top: 10,
            right: 10,
            child: Chip(
              label: const Text('¡ADOPTADO!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: Colors.green.shade600,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              avatar: const Icon(Icons.check_circle, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context);
    final crossAxisCount = MediaQuery.of(context).size.width > 600 ? 3 : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mascotas Adoptadas', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: !firestoreService.isInitialized
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<List<Pet>>(
              stream: firestoreService.getPetsAdoptedStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error al cargar datos: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
                  );
                }
                
                final adoptedPets = snapshot.data ?? [];
                
                if (adoptedPets.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.house_siding, size: 60, color: Colors.grey),
                          const SizedBox(height: 20),
                          Text(
                            '¡Aún no hay historias de éxito para mostrar!',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Cuando una mascota encuentre un hogar definitivo, su foto aparecerá aquí.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Cuadrícula de mascotas adoptadas
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: adoptedPets.length,
                    itemBuilder: (context, index) {
                      return _buildAdoptedPetCard(context, adoptedPets[index]);
                    },
                  ),
                );
              },
            ),
    );
  }
}