import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/adoption_profile.dart';
import 'home_screen.dart';

class ProfileQuestionnaireScreen extends StatefulWidget {
  const ProfileQuestionnaireScreen({super.key});

  @override
  State<ProfileQuestionnaireScreen> createState() => _ProfileQuestionnaireScreenState();
}

class _ProfileQuestionnaireScreenState extends State<ProfileQuestionnaireScreen> {
  final _formKey = GlobalKey<FormState>();
  final _experienceController = TextEditingController();
  final _activityController = TextEditingController();
  final _housingController = TextEditingController();
  final _familyController = TextEditingController();
  final _preferenceController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _experienceController.dispose();
    _activityController.dispose();
    _housingController.dispose();
    _familyController.dispose();
    _preferenceController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Ensure the user is logged in
    final user = FirebaseAuth.instance.currentUser;
    
    // Debug: Verificar autenticación
    debugPrint('🔍 Usuario actual: ${user?.uid}');
    debugPrint('🔍 Email: ${user?.email}');
    
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Usuario no autenticado.')),
        );
      }
      return;
    }
    
    final userId = user.uid;
    final profile = AdoptionProfile(
      userId: userId,
      experience: _experienceController.text.trim(),
      activityLevel: _activityController.text.trim(),
      housingType: _housingController.text.trim(),
      familySituation: _familyController.text.trim(),
      petPreference: _preferenceController.text.trim(),
    );

    setState(() { _isLoading = true; });

    try {
      // Debug: Verificar datos antes de guardar
      debugPrint('📝 Guardando perfil para userId: $userId');
      debugPrint('📝 Datos del perfil: ${profile.toMap()}');
      
      // Save the profile to Firestore using the UID as the document ID
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .set(profile.toMap(), SetOptions(merge: true));

      debugPrint('✅ Perfil guardado exitosamente');

      // Navigate to the main screen
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Perfil guardado exitosamente!'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      // Debug: Mostrar error completo
      debugPrint('❌ Error al guardar perfil: $e');
      debugPrint('❌ Tipo de error: ${e.runtimeType}');
      
      if (mounted) {
        // Show user-friendly error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar perfil: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
        setState(() { _isLoading = false; });
      }
    }
  }

  Widget _buildQuestionField(TextEditingController controller, String label, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12.0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: const BorderRadius.all(Radius.circular(12.0)),
            borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
          ),
        ),
        maxLines: 2,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Por favor, responde esta pregunta.';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine the primary color dynamically
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuestionario de Adopción'),
        automaticallyImplyLeading: false, // Block back navigation until profile is saved
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Cuéntanos sobre ti para encontrar tu pareja ideal.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              
              _buildQuestionField(
                _experienceController,
                '1. ¿Cuál es tu experiencia previa con mascotas?',
                'Ej: "He tenido perros toda mi vida" o "Soy dueño primerizo de gatos".'
              ),
              
              _buildQuestionField(
                _activityController,
                '2. ¿Qué tan activo eres?',
                'Ej: "Corro 5km diarios" o "Prefiero quedarme en casa y ver películas".'
              ),
              
              _buildQuestionField(
                _housingController,
                '3. Describe tu vivienda y jardín.',
                'Ej: "Apartamento pequeño sin balcón" o "Casa con patio grande cercado".'
              ),
              
              _buildQuestionField(
                _familyController,
                '4. ¿Con quién vives?',
                'Ej: "Solo, sin otras mascotas" o "Esposa, 3 niños y un perro anciano".'
              ),
              
              _buildQuestionField(
                _preferenceController,
                '5. ¿Tienes alguna preferencia específica sobre el tipo de mascota (tamaño, edad, etc.)?',
                'Ej: "Prefiero cachorros o perros medianos de baja energía".'
              ),

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Guardar Perfil y Continuar',
                        style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}