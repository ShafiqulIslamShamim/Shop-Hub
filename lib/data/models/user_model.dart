import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shop_hub/config/app_constants.dart';

/// The customer's default delivery location, saved from Account → My Location.
class SavedLocation {
  const SavedLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  final double latitude;
  final double longitude;
  final String address;

  factory SavedLocation.fromMap(Map<String, dynamic> data) => SavedLocation(
    latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
    longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
    address: data['address'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => <String, dynamic>{
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
  };
}

class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.createdAt,
    this.savedLocation,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role;
  final Timestamp? createdAt;
  final SavedLocation? savedLocation;

  bool get isAdmin => role == AppConstants.roleAdmin;

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawLocation = data['savedLocation'];
    return UserModel(
      uid: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      role: data['role'] as String? ?? AppConstants.roleUser,
      createdAt: data['createdAt'] as Timestamp?,
      savedLocation: rawLocation is Map
          ? SavedLocation.fromMap(Map<String, dynamic>.from(rawLocation))
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
    final location = savedLocation;
    if (location != null) map['savedLocation'] = location.toMap();
    return map;
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? role,
    Timestamp? createdAt,
    SavedLocation? savedLocation,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      savedLocation: savedLocation ?? this.savedLocation,
    );
  }
}
