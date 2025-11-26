import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/adoption_application.dart';
import '../services/firestore_service.dart';
import 'tracking_detail_screen.dart'; // Asegúrate de que este path sea correcto

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Obtener el servicio de Firestore (debe estar inicializado)
    final firestoreService = Provider.of<FirestoreService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seguimiento de Adopciones', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF673AB7),
        foregroundColor: Colors.white,
      ),
      // Muestra un indicador de carga si el servicio no está listo
      body: !firestoreService.isInitialized
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<List<AdoptionApplication>>(
              // 2. Llama al stream para obtener solo las solicitudes del usuario actual
              stream: firestoreService.getUserApplicationsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  // Muestra el error si la consulta a Firestore falla (ej. problemas de permisos)
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text('Error al cargar solicitudes: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
                    ),
                  );
                }
                
                final applications = snapshot.data ?? [];
                
                if (applications.isEmpty) {
                  // 3. Mensaje si no hay solicitudes
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.sentiment_dissatisfied, size: 60, color: Colors.grey),
                          const SizedBox(height: 20),
                          Text(
                            'No tienes solicitudes de adopción en seguimiento.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            '¡Anímate a encontrar a tu compañero ideal en la pestaña de Inicio o Recomendación!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // 4. Si hay solicitudes, mostrar la lista
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'Tienes ${applications.length} solicitud${applications.length != 1 ? 'es' : ''} de adopción en proceso.',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: applications.length,
                        itemBuilder: (context, index) {
                          final app = applications[index];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                            child: ListTile(
                              leading: const Icon(Icons.pets, color: Color(0xFF673AB7)),
                              title: Text('Adopción de ${app.petName}'),
                              subtitle: Text('Estado: ${app.status}'),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                // Navegar a la pantalla de detalle del seguimiento
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => TrackingDetailScreen(application: app),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}