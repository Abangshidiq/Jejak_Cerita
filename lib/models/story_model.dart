import 'package:firebase_database/firebase_database.dart';

class StoryModel {
  final String id;                 
  final String userId;             
  final String title;              
  final String storyText;          
  final List<String> photoUrls;    
  final double? latitude;          
  final double? longitude;
  final String? placeName;         
  final bool isFavorite;           
  final int createdAt;             
  final int updatedAt;             

  StoryModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.storyText,
    required this.photoUrls,
    this.latitude,
    this.longitude,
    this.placeName,
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StoryModel.fromMap(String id, Map<dynamic, dynamic> data) {
    return StoryModel(
      id: id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      storyText: data['storyText'] ?? '',
      photoUrls: data['photoUrls'] != null
          ? List<String>.from((data['photoUrls'] as Map).values)
          : [],
      latitude: data['latitude'] != null
          ? (data['latitude'] as num).toDouble()
          : null,
      longitude: data['longitude'] != null
          ? (data['longitude'] as num).toDouble()
          : null,
      placeName: data['placeName'],
      isFavorite: data['isFavorite'] ?? false,
      createdAt: data['createdAt'] ?? 0,
      updatedAt: data['updatedAt'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "userId": userId,
      "title": title,
      "storyText": storyText,
      "photoUrls": photoUrls.asMap(), 
      "latitude": latitude,
      "longitude": longitude,
      "placeName": placeName,
      "isFavorite": isFavorite,
      "createdAt": createdAt,
      "updatedAt": updatedAt,
    };
  }
}