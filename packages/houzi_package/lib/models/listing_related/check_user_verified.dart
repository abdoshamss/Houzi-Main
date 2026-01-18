class CheckUserVerifiedModel {
  final bool success;
  final bool isVerified;
  final bool verificationRequired;
  final String message;

  CheckUserVerifiedModel({
    required this.success,
    required this.isVerified,
    required this.verificationRequired,
    required this.message,
  });
}