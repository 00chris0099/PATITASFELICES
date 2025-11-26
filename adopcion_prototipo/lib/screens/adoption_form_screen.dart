import 'package:flutter/material.dart';
import '../models/pet.dart';

class AdoptionFormScreen extends StatelessWidget {
  final Pet pet;
  const AdoptionFormScreen({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: Text("Formulario - ${pet.name}")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Tu nombre"),
            ),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: "Teléfono de contacto"),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("Enviar solicitud"),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Solicitud enviada para ${pet.name}"))
                );
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }
}
