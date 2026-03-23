import 'package:cloud_firestore/cloud_firestore.dart';

class ProposalService {
  static Future<void> sendProposal({
    required String jobId,
    required String clientId,
    required String freelancerId,
    required String freelancerName,
    required int bidAmount,
    required String message,
    int matchScore = 0,
  }) async {
    await FirebaseFirestore.instance.collection("proposals").add({
      "jobId": jobId,
      "clientId": clientId,
      "freelancerId": freelancerId,
      "freelancerName": freelancerName,
      "bidAmount": bidAmount,
      "message": message,
      "status": "pending",
      "matchScore": matchScore,
      "submittedAt": FieldValue.serverTimestamp(),
    });
  }
}
