import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/adoption_application.dart';

class TrackingDetailScreen extends StatelessWidget {
  final AdoptionApplication application;
  
  // 🛑 CORREGIDO: Convertido a un GETTER para acceder a 'application'
  String get whatsappLink {
    final petNameEncoded = Uri.encodeComponent(application.petName);
    // ⚠️ REEMPLAZAR CON TU NÚMERO REAL
    return 'https://wa.me/519XXXXXXXX?text=Hola,%20quisiera%20consultar%20sobre%20el%20estado%20de%20mi%20solicitud%20para%20$petNameEncoded'; 
  }

  const TrackingDetailScreen({super.key, required this.application});

  // Los 4 estados de seguimiento
  static const List<String> trackingSteps = [
    'En Evaluación (Vetting)',
    'Contrato Firmado / En Tránsito',
    'En Período de Adaptación y Cumplimiento',
    'Adopción Definitiva y Cerrada',
  ];

  // Determinar el índice del estado actual para la barra de progreso
  int get currentStepIndex {
    final status = application.status;
    if (status == trackingSteps[1]) return 1;
    if (status == trackingSteps[2]) return 2;
    if (status == trackingSteps[3]) return 3;
    return 0; // Por defecto: En Evaluación
  }

  // Widget para construir el ítem del seguimiento
  Widget _buildStepItem(String stepTitle, int index, int currentIndex) {
    final isCompleted = index <= currentIndex;
    final isActive = index == currentIndex;
    final color = isCompleted ? const Color(0xFF673AB7) : Colors.grey.shade400;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: color,
              child: isCompleted 
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : Text('${index + 1}', style: const TextStyle(fontSize: 12, color: Colors.white)),
            ),
            // Línea vertical para conectar los pasos, excepto el último
            if (index < trackingSteps.length - 1)
              Container(
                width: 2,
                height: 50,
                color: isCompleted && !isActive ? const Color(0xFF673AB7) : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 15),
        Padding(
          padding: EdgeInsets.only(top: index < trackingSteps.length - 1 ? 0 : 5.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stepTitle,
                style: TextStyle(
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  color: isActive ? Colors.black : Colors.grey.shade700,
                  fontSize: 16,
                ),
              ),
              if (isActive) 
                const Text(
                  'Estado Actual', 
                  style: TextStyle(fontSize: 13, color: Color(0xFF673AB7)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = currentStepIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text('Seguimiento: ${application.petName}'),
        backgroundColor: const Color(0xFF673AB7),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Resumen de la Solicitud
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Solicitud de ${application.petName}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    Text('Solicitante: ${application.fullName}', style: const TextStyle(fontSize: 15)),
                    Text('Fecha de Envío: ${application.submittedAt.day}/${application.submittedAt.month}/${application.submittedAt.year}', style: const TextStyle(fontSize: 15, color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            
            // Título del Seguimiento
            Text(
              'Fases del Proceso de Adopción',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Línea de Tiempo de Seguimiento
            Column(
              children: List.generate(trackingSteps.length, (index) {
                return _buildStepItem(trackingSteps[index], index, currentIndex);
              }),
            ),
            
            const SizedBox(height: 40),

            // Contacto de Soporte (Whatsapp)
            Center(
              child: Text(
                '¿Necesitas más información del estado del seguimiento?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: GestureDetector(
                onTap: () async {
                  final uri = Uri.parse(whatsappLink); // Accedemos al getter
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No se pudo abrir el enlace de WhatsApp.')),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: const Text(
                    'Escríbanos al WhatsApp (Aquí)',
                    style: TextStyle(
                      color: Colors.green,
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}