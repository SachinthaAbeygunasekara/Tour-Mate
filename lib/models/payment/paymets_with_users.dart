class PaymentsWithUsers {
  final String paymentId;
  final String studentId;
  final String amount;
  final String date;
  final String? userName;
  final String? userImageUrl;
  final String? tripTitle;

  PaymentsWithUsers({
    required this.paymentId,
    required this.studentId,
    required this.amount,
    required this.date,
    this.userName,
    this.userImageUrl,
    this.tripTitle,
  });
}
