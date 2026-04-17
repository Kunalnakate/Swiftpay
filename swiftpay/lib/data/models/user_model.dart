class UserModel {
  final String id;
  final String name;
  final String upiId;
  final double balance;
  final String? profilePictureUrl;

  UserModel({
    required this.id,
    required this.name,
    required this.upiId,
    required this.balance,
    this.profilePictureUrl,
  });

  // A handy copyWith method is great for state management later
  UserModel copyWith({
    String? id,
    String? name,
    String? upiId,
    double? balance,
    String? profilePictureUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      upiId: upiId ?? this.upiId,
      balance: balance ?? this.balance,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
    );
  }
}