import 'package:flutter/material.dart';
import '../models/pet.dart';
import 'adoption_form_screen.dart';

class PetDetailScreen extends StatelessWidget {
  final Pet pet;
  const PetDetailScreen({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(pet.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Image.network(pet.imageUrls as String),
            const SizedBox(height: 16),
            Text("${pet.species}, ${pet.age} años",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(pet.description),
            const Spacer(),
            ElevatedButton(
              child: const Text("Solicitar adopción"),
              onPressed: () {
                Navigator.push(context,
                  MaterialPageRoute(builder: (_) => AdoptionFormScreen(pet: pet))
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
