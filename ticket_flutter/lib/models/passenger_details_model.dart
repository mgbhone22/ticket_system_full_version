// lib/models/passenger_details_model.dart

class PassengerDetails {
  final String name;
  final String phone;
  final String? email;
  final String gender;
  final String passengerType;
  final String? notes;

  PassengerDetails({
    required this.name,
    required this.phone,
    this.email,
    required this.gender,
    required this.passengerType,
    this.notes,
  });
}
