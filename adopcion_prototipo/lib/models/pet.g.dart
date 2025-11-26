part of 'pet.dart';

Pet _$PetFromJson(Map<String, dynamic> json) => Pet(
    id: json['id'] as String? ?? '',
    name: json['name'] as String,
    breed: json['breed'] as String,
    description: json['description'] as String,
    age: (json['age'] as num).toInt(),
    gender: json['gender'] as String,
    location: json['location'] as String,
    imageUrls:
        (json['imageUrls'] as List<dynamic>).map((e) => e as String).toList(),
    isAdopted: json['isAdopted'] as bool? ?? false,
    activityLevel: json['activityLevel'] as String,
    housingRequirement: json['housingRequirement'] as String,
    healthStatus: json['healthStatus'] as String,
    postedDate:
        const TimestampConverter().fromJson(json['postedDate'] as Timestamp),
    species: json['species'] as String?,
  );

Map<String, dynamic> _$PetToJson(Pet instance) => <String, dynamic>{
    'id': instance.id,
    'name': instance.name,
    'breed': instance.breed,
    'description': instance.description,
    'age': instance.age,
    'gender': instance.gender,
    'location': instance.location,
    'imageUrls': instance.imageUrls,
    'isAdopted': instance.isAdopted,
    'activityLevel': instance.activityLevel,
    'housingRequirement': instance.housingRequirement,
    'healthStatus': instance.healthStatus,
    'postedDate': const TimestampConverter().toJson(instance.postedDate),
    'species': instance.species,
  };