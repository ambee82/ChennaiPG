class ProfileModel {
  final String doorNo;
  final String street;
  final String city;
  final String state;
  final String country;
  final String pincode;
  final String firstName;
  final String lastName;
  final String email;

  ProfileModel({
    required this.doorNo,
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  ProfileModel copyWith({
    String? doorNo,
    String? street,
    String? city,
    String? state,
    String? country,
    String? pincode,
    String? firstName,
    String? lastName,
    String? email,
  }) {
    return ProfileModel(
      doorNo: doorNo ?? this.doorNo,
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      pincode: pincode ?? this.pincode,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
    );
  }

  @override
  String toString() {
    return '$doorNo, $street, $city, $state, $country - $pincode';
  }
}
