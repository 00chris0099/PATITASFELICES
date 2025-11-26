import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'tracking_screen.dart';
import '../models/pet.dart';
import '../services/firestore_service.dart';
import '../models/adoption_profile.dart';
import 'detail_screen.dart';
import 'adoption_form_screen.dart';
import 'profile_questionnaire_screen.dart';
import 'adopted_pets_screen.dart';

// =================================================================
// CLASE PRINCIPAL DE CONTENIDO (HomeContent) - SIN CAMBIOS
// =================================================================

class HomeContent extends StatefulWidget {
  final Function(int) onNavigateToTab;

  const HomeContent({super.key, required this.onNavigateToTab});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  String? _selectedSpecies;
  String _selectedLocation = 'Cualquier lugar';
  final TextEditingController _searchController = TextEditingController();

  final List<String> speciesOptions = ['dog', 'cat', 'other'];
  final List<String> locationOptions = [
    'Cualquier lugar',
    'Amazonas', 'Áncash', 'Apurímac', 'Arequipa', 'Ayacucho', 'Cajamarca',
    'Callao', 'Cusco', 'Huancavelica', 'Huánuco', 'Ica', 'Junín',
    'La Libertad', 'Lambayeque', 'Lima', 'Loreto', 'Madre de Dios',
    'Moquegua', 'Pasco', 'Piura', 'Puno', 'San Martín', 'Tacna', 'Tumbes'
  ];
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  // Chip decorativo (Necesita lógica de filtro real)
  Widget _buildFilterChip(String label, IconData icon, Color color) {
    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.black)),
      avatar: Icon(icon, color: Colors.black54),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
  
  Widget _buildPetCard(BuildContext context, Pet pet) {
    final bool hasImage = pet.imageUrls != null && pet.imageUrls.isNotEmpty;
    final String imageUrl = hasImage
        ? pet.imageUrls!.first
        : 'https://placehold.co/200x200/CCCCCC/000000/png?text=Pet';

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => DetailScreen(
                pet: pet,
                onNavigateToTab: widget.onNavigateToTab,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                color: Colors.grey.shade200,
                child: Center(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.pets, size: 50, color: Colors.black45),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pet.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(pet.breed, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(pet.gender == 'Macho' ? Icons.male : Icons.female, size: 14, color: Colors.black54),
                      const SizedBox(width: 4),
                      Text('${pet.age} años', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Especie'),
                  value: _selectedSpecies,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todas las especies')),
                    ...speciesOptions.map((e) => DropdownMenuItem(value: e, child: Text(e.toUpperCase()))).toList(),
                  ],
                  onChanged: (newValue) {
                    setState(() {
                      _selectedSpecies = newValue;
                    });
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Ubicación'),
                  value: _selectedLocation,
                  items: locationOptions.map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e)
                  )).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedLocation = newValue!;
                    });
                  },
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedSpecies = null;
                _selectedLocation = 'Cualquier lugar';
                _searchController.clear();
              });
            },
            child: const Text('Restablecer Filtros', style: TextStyle(color: Color(0xFF673AB7))),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sección de Búsqueda
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Buscar por Raza o Nombre',
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF673AB7)),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                            });
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),

              // Chips de Filtro Rápido
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _buildFilterChip('Favoritos', Icons.favorite_border, const Color(0xFFF0F4C3)),
                    const SizedBox(width: 8),
                    _buildFilterChip('Historial', Icons.history, const Color(0xFFE0F7FA)),
                    const SizedBox(width: 8),
                    _buildFilterChip('Solicitudes', Icons.description, const Color(0xFFF3E5F5)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              _buildFilterSection(),
              const SizedBox(height: 15),

              const Text(
                'Mascotas Encontradas',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),

              // StreamBuilder para mostrar la cuadrícula de mascotas
              Consumer<FirestoreService>(
                builder: (context, firestoreService, child) {
                  return StreamBuilder<List<Pet>>(
                    stream: firestoreService.getPets(
                      species: _selectedSpecies,
                      location: _selectedLocation == 'Cualquier lugar' ? null : _selectedLocation,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error al cargar mascotas: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
                      }
                      
                      List<Pet> pets = snapshot.data ?? [];
                      final filterText = _searchController.text.toLowerCase();
                      
                      // Filtrado adicional por texto (nombre/raza)
                      if (filterText.isNotEmpty) {
                        pets = pets.where((pet) =>
                          pet.breed.toLowerCase().contains(filterText) ||
                          pet.name.toLowerCase().contains(filterText)
                        ).toList();
                      }

                      if (pets.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(30.0),
                            child: Text(
                              'No hay mascotas que coincidan con los filtros aplicados.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          ),
                        );
                      }

                      // GridView para mostrar las tarjetas de mascotas
                      return GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.7,
                        ),
                        itemCount: pets.length,
                        itemBuilder: (context, index) {
                          return _buildPetCard(context, pets[index]);
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        );
      }
    );
  }
}

// -----------------------------------------------------------------

// =================================================================
// CLASE EXPLORE (Recomendación IA) - CÓDIGO ACTUALIZADO
// =================================================================

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  // 🔑 Reemplaza con tu clave API de Gemini si no se proporciona automáticamente por el entorno.
  final String apiKey = "AIzaSyDbyVMqocycKgR3K351UfSpRUPz3cawNzA";
  final String apiUrl = "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent";
  
  String _recommendationText = 'Cargando perfil...';
  bool _isLoading = false;
  bool _profileLoaded = false;
  
  AdoptionProfile? _userProfile;
  List<Pet> _allPets = [];

  @override
  void initState() {
    super.initState();
    // Aseguramos que la navegación solo ocurra si el widget aún está montado
    Future.microtask(() {
      _loadDataAndRecommend();
    });
  }

  // Carga los datos y lanza la recomendación automáticamente
  Future<void> _loadDataAndRecommend() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      if (mounted) setState(() { _recommendationText = 'Error: Usuario no autenticado.'; });
      return;
    }

    try {
      // 1. Cargar Perfil de Adopción
      final profileDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      if (profileDoc.exists) {
        _userProfile = AdoptionProfile.fromFirestore(profileDoc);
        debugPrint('✅ Perfil cargado: ${_userProfile?.experience}');
      } else {
        // Si el perfil no existe, redirigir al cuestionario
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const ProfileQuestionnaireScreen()),
          );
        }
        return; // Detener la ejecución aquí, la navegación toma el control
      }

      // 2. Cargar todas las Mascotas (Límite 20 para el prompt de la IA)
      final petsSnapshot = await FirebaseFirestore.instance
        .collection('artifacts')
        .doc('dogmeet-77783')  // Tu appId
        .collection('public')
        .doc('data')
        .collection('pets')
        .where('isAdopted', isEqualTo: false)
        .limit(20)
        .get();
      
      // Asegúrate de que Pet.fromFirestore esté implementado para manejar DocumentSnapshot
      _allPets = petsSnapshot.docs.map((doc) => Pet.fromFirestore(doc)).toList();
      debugPrint('✅ ${_allPets.length} mascotas cargadas');

    } catch (e) {
      debugPrint('❌ Error al cargar datos: $e');
      if (mounted) setState(() { _recommendationText = 'Error al cargar datos: $e'; });
      return;
    }
    
    // Si llegamos aquí, los datos están cargados, procedemos a la recomendación
    if (mounted) {
      setState(() {
        _profileLoaded = true;
      });
    }
    
    if (_userProfile != null && _allPets.isNotEmpty) {
      _getRecommendation();
    } else if (mounted) {
      setState(() {
        _recommendationText = 'No hay mascotas en la base de datos para recomendar.';
      });
    }
  }

  Future<void> _getRecommendation() async {
    if (!mounted || apiKey.isEmpty) {
      if (mounted) setState(() { _recommendationText = 'Error: API Key no configurada o no proporcionada por el entorno.'; });
      return;
    }
    if (_userProfile == null || _allPets.isEmpty) {
      if (mounted) setState(() { _recommendationText = 'Error: Faltan datos (perfil de usuario o mascotas).'; });
      return;
    }

    setState(() {
      _isLoading = true;
      _recommendationText = 'Evaluando ${_allPets.length} mascotas con Gemini...';
    });

    // 🧠 Prompt para la IA
    const String systemPrompt =
        "Actúa como un algoritmo de recomendación experto en adopción de mascotas. Tu tarea es analizar el perfil del adoptante y la lista de mascotas disponibles. Debes identificar la MASCOTA MÁS COMPATIBLE y generar una recomendación breve explicando por qué es la mejor opción. El texto debe ser motivacional y no exceder 120 palabras. Debes referirte a la mascota por su nombre. El output debe ser solo el texto de la recomendación.";
    
    // Formatear el perfil del usuario
    String userProfileText =
        "Mi Perfil: Experiencia: ${_userProfile!.experience}. Nivel de Actividad: ${_userProfile!.activityLevel}. Vivienda: ${_userProfile!.housingType}. Familia: ${_userProfile!.familySituation}. Preferencias: ${_userProfile!.petPreference}.";
    
    // Formatear la lista de mascotas disponibles
    String petsListText = _allPets.map((p) =>
        "ID: ${p.id}, Nombre: ${p.name}, Especie: ${p.species}, Raza: ${p.breed}, Edad: ${p.age} años, Actividad: ${p.activityLevel}, Requerimientos: ${p.housingRequirement}, Temperamento: ${p.description.substring(0, p.description.length > 50 ? 50 : p.description.length)}..."
    ).join('\n---\n');

    String fullPrompt = "$systemPrompt\n\n$userProfileText\n\nY en esta lista de mascotas (solo recomienda la MEJOR):\n\n$petsListText";

    final payload = {
      'contents': [{'parts': [{'text': fullPrompt}]}],
      'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 300, 'topP': 0.95},
    };
    debugPrint('🤖 Enviando solicitud a Gemini...');
    debugPrint('📝 Prompt length: ${fullPrompt.length} caracteres');

    // Solicitud HTTP con lógica de backoff
    int maxRetries = 3;
    int retryDelaySeconds = 1;

    for (int i = 0; i < maxRetries; i++) {
      try {
        final url = Uri.parse('$apiUrl?key=$apiKey');
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        );
        debugPrint('📡 Respuesta HTTP: ${response.statusCode}');

        if (response.statusCode == 200) {
          final result = jsonDecode(response.body);
          String text;
          if (result['candidates'] != null && result['candidates'].isNotEmpty) {
            text = result['candidates'][0]['content']?['parts']?[0]?['text'] ?? 
             'Error: El campo de texto en la IA es nulo.';
          } else if (result['promptFeedback'] != null) {
          // El contenido fue bloqueado.
           final blockReason = result['promptFeedback']['blockReason'] ?? 'Razón desconocida.';
           text = 'Error de la IA: La respuesta fue bloqueada. Razón: $blockReason';
          } else {
  // Caso de respuesta vacía o con formato inesperado.
            text = 'Error al procesar la respuesta de la IA (Respuesta nula/vacía).';
          }

           debugPrint('✅ Recomendación generada exitosamente');

          
          if (mounted) {
            setState(() {
              _recommendationText = text;
              _isLoading = false;
            });
          }
          return;
        } else if (response.statusCode == 429 && i < maxRetries - 1) {
          debugPrint('⏳ Rate limit alcanzado, reintentando en $retryDelaySeconds segundos...');
          await Future.delayed(Duration(seconds: retryDelaySeconds));
          retryDelaySeconds *= 2;
          continue;
        } else {
          debugPrint('❌ Error API: ${response.statusCode} - ${response.body}');
          if (mounted) {
            setState(() {
              _recommendationText = 'Error de API: ${response.statusCode}. Respuesta: ${response.body}';
              _isLoading = false;
            });
          }
          break;
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _recommendationText = 'Error de red: $e';
            _isLoading = false;
          });
        }
        break;
      }
    }

    
    if(mounted) {
      setState(() { _isLoading = false; });
    }
  }
  
  Widget _buildProfileInfo() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tu Perfil de Adoptante:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF673AB7))),
            const Divider(),
            if (_userProfile != null) ...[
              Text('Experiencia: ${_userProfile!.experience}'),
              Text('Actividad: ${_userProfile!.activityLevel}'),
              Text('Vivienda: ${_userProfile!.housingType}'),
              Text('Familia: ${_userProfile!.familySituation}'),
              Text('Preferencia: ${_userProfile!.petPreference}'),
            ] else if (_profileLoaded) ...[
              const Text('Perfil no encontrado. Por favor, completa el cuestionario.', style: TextStyle(color: Colors.red)),
            ] else ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              const Text('Buscando tu perfil...', style: TextStyle(fontStyle: FontStyle.italic)),
            ],
            const SizedBox(height: 20),
            const Divider(),

            Text('Mascotas Analizadas: ${_allPets.length}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF673AB7))),
            const SizedBox(height: 10),
            if (_allPets.isEmpty)
              const Text('No se encontraron mascotas disponibles para la recomendación.'),
            ..._allPets.take(3).map((pet) => Text('- ${pet.name} (${pet.breed}, ${pet.age} años)')).toList(),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recomendación Personalizada por IA 🧠',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 15),
          
          _buildProfileInfo(),
          
          const SizedBox(height: 10),
          
          // Botón para reintentar la recomendación (Útil si falla la conexión)
          ElevatedButton.icon(
            onPressed: (_isLoading || _userProfile == null || _allPets.isEmpty) ? null : _getRecommendation,
            icon: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                : const Icon(Icons.refresh, color: Colors.white),
            label: Text(_isLoading ? 'Evaluando...' : 'Reevaluar Compatibilidad', style: const TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF673AB7),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 5,
            ),
          ),
          const SizedBox(height: 30),
          
          // Resultado de la IA
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            color: Colors.grey[50],
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Resultado de la IA:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  _isLoading
                      ? const Center(child: Text('Esperando resultados...', style: TextStyle(fontStyle: FontStyle.italic)))
                      : Text(_recommendationText, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------

// =================================================================
// CLASE ADOPTION FORM WRAPPER (Adopciones) - SIN CAMBIOS
// =================================================================

class AdoptionFormWrapperScreen extends StatelessWidget {
  const AdoptionFormWrapperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    
    return const AdoptedPetsScreen();
  }
}





// =================================================================
// CLASE PROFILE (Perfil) - SIN CAMBIOS
// =================================================================

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  
  void _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      debugPrint("Error al cerrar sesión: $e");
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: CircleAvatar(
              radius: 50,
              child: Icon(Icons.person, size: 50),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              user?.email ?? 'Usuario Anónimo',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'ID de Usuario: ${user?.uid ?? 'N/A'}',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 30),
          
          ListTile(
            leading: const Icon(Icons.list, color: Color(0xFF673AB7)),
            title: const Text('Mascotas Publicadas (Mis Anuncios)'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Navegación a Mis Anuncios (Pendiente)')),
              );
            },
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            tileColor: Colors.grey[50],
          ),
          const SizedBox(height: 10),

          ListTile(
            leading: const Icon(Icons.send, color: Color(0xFF673AB7)),
            title: const Text('Mis Solicitudes de Adopción'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Navegación a Mis Solicitudes (Pendiente)')),
              );
            },
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            tileColor: Colors.grey[50],
          ),
          const SizedBox(height: 40),


          ElevatedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout, color: Colors.white),
            label: const Text('Cerrar Sesión', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}


// =================================================================
// CLASE HOME SCREEN (Contenedor de Pestañas Adaptive) - SIN CAMBIOS
// =================================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  
  late final List<Widget> _widgetOptions = <Widget>[
    HomeContent(onNavigateToTab: _onItemTapped),
    const ExploreScreen(),
    const AdoptionFormWrapperScreen(),
    
    const TrackingScreen(),
    const ProfileScreen(),
  ];
  
  final List<NavigationDestination> _destinations = const [
    NavigationDestination(icon: Icon(Icons.home), label: 'Inicio'),
    NavigationDestination(icon: Icon(Icons.psychology), label: 'Recomendación'),
    NavigationDestination(icon: Icon(Icons.pets), label: 'Adopciones'),
    NavigationDestination(icon: Icon(Icons.notifications), label: 'Seguimiento'),
    NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
  ];

  void _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      debugPrint("Error al cerrar sesión desde HomeScreen: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isLargeScreen = constraints.maxWidth > 700;
        
        if (isLargeScreen) {
          return Row(
            children: [
              NavigationRail(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _onItemTapped,
                labelType: NavigationRailLabelType.all,
                backgroundColor: Colors.white,
                selectedIconTheme: const IconThemeData(color: Color(0xFF673AB7)),
                unselectedIconTheme: const IconThemeData(color: Colors.grey),
                destinations: _destinations.map((d) =>
                    NavigationRailDestination(
                      icon: d.icon,
                      label: Text(d.label),
                    )
                ).toList(),
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [Text('PATITAS FELICES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF673AB7))),SizedBox(height: 20),],
                  ),
                ),
              ),
              const VerticalDivider(thickness: 1, width: 1),
              Expanded(
                child: Scaffold(
                  appBar: AppBar(
                    title: Text(_destinations[_selectedIndex].label),
                    backgroundColor: Colors.white,
                    elevation: 0,
                    foregroundColor: Colors.black,
              ),
              body: _widgetOptions.elementAt(_selectedIndex),
            ),
          ),
        ],
      );
    } else {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'ADOPMEDOG',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.black),
              onPressed: _logout,
            ),
          ],
        ),
        body: _widgetOptions.elementAt(_selectedIndex),
        
        bottomNavigationBar: BottomNavigationBar(
          items: _destinations.map((d) => BottomNavigationBarItem(icon: d.icon, label: d.label)).toList(),
          currentIndex: _selectedIndex,
          selectedItemColor: const Color(0xFF673AB7),
          unselectedItemColor: Colors.grey,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
        ),
      );
    }
  }
);}
}