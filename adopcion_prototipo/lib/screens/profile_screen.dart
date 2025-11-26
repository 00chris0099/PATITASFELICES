import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async'; // Para StreamSubscription y Timer

// Constantes de diseño
const Color primaryColor = Color(0xFF673AB7); // Púrpura/Índigo

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Estado del Perfil
  String _name = 'Cargando...';
  String _bio = 'Cargando...';
  
  // Controladores de edición
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  
  // Estado de la UI
  bool _isEditing = false;
  bool _isLoading = true;
  String? _message;
  Timer? _messageTimer;

  // Firebase
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<DocumentSnapshot>? _profileSubscription;
  User? _currentUser;
  
  // Usamos el nombre del proyecto como ID de aplicación para la ruta de Firestore
  final String _appId = 'adopcion_prototipo'; 

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _bioController = TextEditingController();
    _initializeUserAndData();
  }

  @override
  void dispose() {
    _profileSubscription?.cancel();
    _nameController.dispose();
    _bioController.dispose();
    _messageTimer?.cancel();
    super.dispose();
  }

  // Inicializa el usuario y los datos del perfil
  Future<void> _initializeUserAndData() async {
    _currentUser = _auth.currentUser;
    if (_currentUser == null) {
      // Intenta obtener el usuario actual si no está en cache
      await _auth.authStateChanges().first;
      _currentUser = _auth.currentUser;
    }

    // Comprobación de autenticación
    if (_currentUser != null) {
      _listenToProfileData(_currentUser!.uid);
    } else {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _name = 'Usuario Invitado';
          _bio = 'Por favor, inicia sesión para editar tu perfil.';
        });
      }
    }
  }

  // Escuchar datos del perfil en tiempo real (equivalente a onSnapshot)
  void _listenToProfileData(String userId) {
    // Ruta de Firestore: /artifacts/{appId}/users/{userId}/profile/data
    final profileDocRef = _firestore.doc(
      'artifacts/$_appId/users/$userId/profile/data',
    );

    _profileSubscription = profileDocRef.snapshots().listen((docSnap) {
      if (docSnap.exists) {
        final data = docSnap.data()!;
        if (mounted) {
          setState(() {
            _name = data['name'] ?? 'Nombre no definido';
            _bio = data['bio'] ?? 'Biografía vacía.';
            _nameController.text = _name;
            _bioController.text = _bio;
            _isLoading = false;
          });
        }
      } else {
        // Inicializar con datos predeterminados si no existe
        if (mounted) {
          setState(() {
            _name = 'Nuevo Usuario';
            _bio = 'Edita tu perfil para añadir una biografía.';
            _nameController.text = _name;
            _bioController.text = _bio;
            _isLoading = false;
          });
        }
      }
    }, onError: (error) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _message = 'Error al cargar el perfil: $error';
        });
      }
    });
  }

  // Guardar Cambios en Firestore
  Future<void> _saveProfile() async {
    if (_currentUser == null || _isLoading) return;

    // Validación básica
    if (_nameController.text.trim().isEmpty) {
      setState(() {
        _message = 'El nombre no puede estar vacío.';
      });
      _startMessageTimer();
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
    });

    final profileDocRef = _firestore.doc(
      'artifacts/$_appId/users/${_currentUser!.uid}/profile/data',
    );

    final newProfileData = {
      'name': _nameController.text.trim(),
      'bio': _bioController.text.trim(),
    };

    try {
      // Usa set con merge para actualizar o crear el documento si no existe
      await profileDocRef.set(newProfileData, SetOptions(merge: true));
      if (mounted) {
        setState(() {
          _isEditing = false;
          _isLoading = false;
          _message = '¡Perfil actualizado con éxito!';
          // El listener (_listenToProfileData) actualizará _name y _bio automáticamente.
        });
        _startMessageTimer();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _message = 'Error al guardar: ${e.toString()}';
        });
        _startMessageTimer();
      }
    }
  }

  // Cierra la sesión
  void _logout() async {
    await _auth.signOut();
    // Después del logout, Firebase Auth automáticamente notificará al widget 
    // padre (ej. RootApp) para navegar al LoginScreen. 
    // Forzamos un pop si estamos en una ruta separada.
    if (mounted) {
       Navigator.of(context).pop(); 
    }
  }

  void _startMessageTimer() {
    _messageTimer?.cancel();
    _messageTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _message = null;
        });
      }
    });
  }
  
  // --- Widgets Auxiliares ---

  Widget _buildProfileField(IconData icon, String label, String value, {bool isEditable = true, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                if (_isEditing && isEditable)
                  TextFormField(
                    controller: label == 'Nombre Completo' ? _nameController : _bioController,
                    maxLines: maxLines,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                    ),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  )
                else
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isEditable ? FontWeight.bold : FontWeight.normal,
                      fontFamily: isEditable ? null : 'monospace', // Para el ID
                    ),
                    softWrap: true,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- UI Principal ---

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primaryColor),
            SizedBox(height: 16),
            Text('Cargando perfil...', style: TextStyle(color: primaryColor)),
          ],
        ),
      );
    }
    
    // Si la pantalla se usa como una pestaña (ej. en HomeScreen), no debe tener su propio Scaffold.
    // Si se usa como una ruta, es correcto que lo tenga. Asumo que se usa como parte del HomeScreen.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- Header/Banner del Perfil ---
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.85),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Center(
                    child: Text(
                      _name.isNotEmpty ? _name[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                // Info Principal
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ID: ${_currentUser?.uid.substring(0, 8) ?? 'N/A'}...', 
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),

          // --- Mensaje de Estado ---
          if (_message != null)
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _message!.startsWith('Error') ? Colors.red[100] : Colors.green[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    _message!.startsWith('Error') ? Icons.cancel : Icons.check_circle, 
                    color: _message!.startsWith('Error') ? Colors.red[700] : Colors.green[700],
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _message!,
                      style: TextStyle(
                        color: _message!.startsWith('Error') ? Colors.red[900] : Colors.green[900],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // --- Campos del Perfil ---
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Información Personal',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const Divider(height: 20, thickness: 1),
                  _buildProfileField(Icons.person, 'Nombre Completo', _name),
                  _buildProfileField(Icons.info_outline, 'Biografía', _bio, maxLines: 3),
                  _buildProfileField(
                    Icons.email, 
                    'Correo Electrónico', 
                    _currentUser?.email ?? 'N/A', 
                    isEditable: false
                  ),
                  _buildProfileField(
                    Icons.vpn_key, 
                    'ID de Usuario Completo', 
                    _currentUser?.uid ?? 'N/A', 
                    isEditable: false
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          // --- Botones de Acción ---
          if (_isEditing)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isEditing = false;
                      // Descartar cambios: restablecer controladores a los valores de estado
                      _nameController.text = _name;
                      _bioController.text = _bio;
                      _message = null; // Limpiar mensaje
                      _messageTimer?.cancel();
                    });
                  },
                  child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveProfile,
                  icon: const Icon(Icons.save, size: 20, color: Colors.white),
                  label: Text(_isLoading ? 'Guardando...' : 'Guardar Cambios', style: const TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isEditing = true;
                    });
                  },
                  icon: const Icon(Icons.edit, size: 20, color: Colors.white),
                  label: const Text('Editar Perfil', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),
                // Botón de Cerrar Sesión (Mejorado para estar en la parte inferior también)
                OutlinedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}