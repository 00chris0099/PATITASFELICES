import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Asegúrate de instalar este paquete con 'flutter pub add url_launcher'
import 'package:url_launcher/url_launcher.dart'; 

import '../models/pet.dart';
import '../models/adoption_application.dart';
import '../services/firestore_service.dart';

class AdoptionApplicationForm extends StatefulWidget {
  final Pet pet;

  const AdoptionApplicationForm({super.key, required this.pet});

  @override
  State<AdoptionApplicationForm> createState() => _AdoptionApplicationFormState();
}

class _AdoptionApplicationFormState extends State<AdoptionApplicationForm> {
  final _formKey = GlobalKey<FormState>();
  
  // Text Controllers
  final _fullNameController = TextEditingController();
  final _dniNumberController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _addressController = TextEditingController();
  final _districtController = TextEditingController();
  final _provinceController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  
  // URL Controllers (Link de ImgBB u otro hosting)
  final _dniUrlController = TextEditingController();
  final _utilityBillUrlController = TextEditingController();
  
  bool _acceptedPolicy = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _dniNumberController.dispose();
    _birthDateController.dispose();
    _addressController.dispose();
    _districtController.dispose();
    _provinceController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dniUrlController.dispose();
    _utilityBillUrlController.dispose();
    super.dispose();
  }
  
  // Función para abrir la política de privacidad (requiere url_launcher)
  void _launchPrivacyPolicy() async {
    const url = 'https://docs.google.com/document/d/1HRNmrjHG_uTSX7QLp9V8aMYdChrwWerjyolufkCkm7E/edit?usp=sharing'; // ⚠️ Reemplazar con el link real
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      // Manejar error si no se puede lanzar la URL
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el enlace de la política de privacidad.')),
      );
    }
  }

  // Función para manejar el envío del formulario
  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && _acceptedPolicy) {
      setState(() {
        _isLoading = true;
      });
      
      final firestoreService = Provider.of<FirestoreService>(context, listen: false);
      
      final application = AdoptionApplication(
        petId: widget.pet.id,
        petName: widget.pet.name,
        fullName: _fullNameController.text,
        dniNumber: _dniNumberController.text,
        birthDate: _birthDateController.text,
        address: _addressController.text,
        district: _districtController.text,
        province: _provinceController.text,
        phoneNumber: _phoneController.text,
        email: _emailController.text,
        dniCopyUrl: _dniUrlController.text,
        utilityBillUrl: _utilityBillUrlController.text,
        acceptedPolicy: _acceptedPolicy,
      );
      
      try {
        await firestoreService.submitAdoptionApplication(application);
        
        // Mostrar éxito y navegar fuera
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Solicitud para ${widget.pet.name} enviada con éxito!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(); // Vuelve a la pantalla de detalle
        
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar solicitud: ${e.toString()}')),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else if (!_acceptedPolicy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes aceptar las políticas y privacidad para continuar.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Solicitud de Adopción para ${widget.pet.name}'),
        backgroundColor: const Color(0xFF673AB7),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título
              Text(
                'Paso 1: Identificación y Contacto',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Divider(height: 30),

              // --- Identificación Personal Completa ---
              _buildSectionTitle('Identificación Personal'),
              _buildTextField(_fullNameController, 'Nombre y Apellidos Completos', Icons.person),
              _buildTextField(_dniNumberController, 'Número de DNI / CE', Icons.badge),
              _buildTextField(_birthDateController, 'Fecha de Nacimiento (DD/MM/AAAA)', Icons.calendar_today),
              
              const SizedBox(height: 30),
              
              // --- Información de Contacto y Jurisdicción ---
              _buildSectionTitle('Información de Residencia'),
              _buildTextField(_addressController, 'Dirección de Residencia (Calle y N°)', Icons.home),
              _buildTextField(_districtController, 'Distrito', Icons.location_city),
              _buildTextField(_provinceController, 'Provincia', Icons.map),
              _buildTextField(_phoneController, 'Número de Teléfono Principal', Icons.phone),
              _buildTextField(_emailController, 'Correo Electrónico', Icons.email),

              const SizedBox(height: 30),
              
              // --- Documentos de Respaldo (URLs) ---
              _buildSectionTitle('Documentos Digitales (Links de ImgBB)'),
              _buildUrlField(_dniUrlController, 'Link de Copia Digital del DNI/CE', Icons.link),
              _buildUrlField(_utilityBillUrlController, 'Link de Comprobante de Domicilio (Recibo de Luz/Agua)', Icons.receipt),

              const SizedBox(height: 30),

              // --- Políticas y Privacidad ---
              _buildSectionTitle('Términos y Condiciones'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _acceptedPolicy,
                    onChanged: (bool? newValue) {
                      setState(() {
                        _acceptedPolicy = newValue ?? false;
                      });
                    },
                    activeColor: const Color(0xFF673AB7),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: GestureDetector(
                        onTap: _launchPrivacyPolicy,
                        child: const Text.rich(
                          TextSpan(
                            text: 'He leído y acepto las ',
                            style: TextStyle(fontSize: 14),
                            children: [
                              TextSpan(
                                text: 'Políticas y Privacidad',
                                style: TextStyle(
                                  color: Color(0xFF673AB7),
                                  decoration: TextDecoration.underline,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 40),
              
              // Botón de Envío
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submitForm,
                  icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white))) : const Icon(Icons.send, color: Colors.white),
                  label: Text(
                    _isLoading ? 'Enviando Solicitud...' : 'Enviar Solicitud de Adopción',
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF673AB7),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // Helper para títulos de sección
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0, top: 15.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.black87, fontWeight: FontWeight.w600),
      ),
    );
  }

  // Helper para campos de texto requeridos
  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF673AB7)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Este campo es obligatorio.';
          }
          return null;
        },
      ),
    );
  }

  // Helper para campos de URL
  Widget _buildUrlField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: 'Ej. https://i.ibb.co/xxxxxx/documento.jpg',
          prefixIcon: Icon(icon, color: Colors.orange.shade700),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Se requiere el link del documento.';
          }
          // Validación simple de URL
          if (!value.startsWith('http')) {
            return 'Por favor, ingrese un link válido (debe empezar con http).';
          }
          return null;
        },
      ),
    );
  }
}