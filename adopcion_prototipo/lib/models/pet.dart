import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pet.g.dart'; 


class TimestampConverter implements JsonConverter<DateTime, Timestamp> {
  const TimestampConverter();

  @override
  DateTime fromJson(Timestamp timestamp) {
   
    return timestamp.toDate();
  }

  @override
  Timestamp toJson(DateTime date) {

    return Timestamp.fromDate(date);
  }
}

@JsonSerializable(explicitToJson: true) 
class Pet {

  @JsonKey(includeFromJson: false, includeToJson: false)
  final String id;
  
  final String name;
  final String breed;
  final String description;
  final int age;
  final String gender; 
  final String location;
  final List<String> imageUrls;
  final bool isAdopted; 
  
  final String activityLevel; 
  final String housingRequirement; 
  final String healthStatus; 
  

  @TimestampConverter()
  final DateTime postedDate;

  final String? species;


  final String ownerId;

  Pet({
 
    required this.id, 
    required this.name,
    required this.breed,
    required this.description,
    required this.age,
    required this.gender,
    required this.location,
    required this.imageUrls,
    this.isAdopted = false,
    required this.activityLevel,
    required this.housingRequirement,
    required this.healthStatus,
    required this.postedDate,
    this.species,
    this.ownerId = 'unknown_owner', 
  });


  factory Pet.fromJson(Map<String, dynamic> json) => _$PetFromJson(json);
  Map<String, dynamic> toJson() => _$PetToJson(this);

  
  factory Pet.fromFirestore(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception("Document data is null for ID: ${snapshot.id}");
    }
  
    final Pet petData = Pet.fromJson(data);
    

    return Pet(
      id: snapshot.id, 
      name: petData.name,
      breed: petData.breed,
      description: petData.description,
      age: petData.age,
      gender: petData.gender,
      location: petData.location,
      imageUrls: petData.imageUrls,
      isAdopted: petData.isAdopted,
      postedDate: petData.postedDate,
      species: petData.species,
      activityLevel: petData.activityLevel,
      housingRequirement: petData.housingRequirement,
      healthStatus: petData.healthStatus,
      ownerId: petData.ownerId,
    );
  }
  
  Pet copyWith({
    String? id,
    String? name,
    String? breed,
    String? description,
    int? age,
    String? gender,
    String? location,
    List<String>? imageUrls,
    bool? isAdopted,
    DateTime? postedDate,
    String? species,
    String? activityLevel,
    String? housingRequirement,
    String? healthStatus,
    String? ownerId, 
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      breed: breed ?? this.breed,
      description: description ?? this.description,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      location: location ?? this.location,
      imageUrls: imageUrls ?? this.imageUrls,
      isAdopted: isAdopted ?? this.isAdopted,
      postedDate: postedDate ?? this.postedDate,
      species: species ?? this.species,
      activityLevel: activityLevel ?? this.activityLevel,
      housingRequirement: housingRequirement ?? this.housingRequirement,
      healthStatus: healthStatus ?? this.healthStatus,
      ownerId: ownerId ?? this.ownerId, 
    );
  }
}