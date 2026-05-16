import 'package:cloud_firestore/cloud_firestore.dart';

class TradeProposal {
  const TradeProposal({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.targetTeaBagId,
    required this.targetTeaBagName,
    required this.status,
    required this.createdAt,
    this.message,
  });

  final String id;
  final String fromUserId;
  final String fromUserName;
  final String targetTeaBagId;
  final String targetTeaBagName;
  final String? message;
  final String status; // "pending" only in MVP
  final DateTime createdAt;

  factory TradeProposal.fromJson(String id, Map<String, dynamic> json) =>
      TradeProposal(
        id: id,
        fromUserId: json['fromUserId'] as String,
        fromUserName: json['fromUserName'] as String,
        targetTeaBagId: json['targetTeaBagId'] as String,
        targetTeaBagName: json['targetTeaBagName'] as String,
        message: json['message'] as String?,
        status: (json['status'] as String?) ?? 'pending',
        createdAt: (json['createdAt'] as Timestamp).toDate(),
      );

  Map<String, dynamic> toJson() => {
        'fromUserId': fromUserId,
        'fromUserName': fromUserName,
        'targetTeaBagId': targetTeaBagId,
        'targetTeaBagName': targetTeaBagName,
        'message': message,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  TradeProposal copyWith({
    String? id,
    String? fromUserId,
    String? fromUserName,
    String? targetTeaBagId,
    String? targetTeaBagName,
    String? message,
    String? status,
    DateTime? createdAt,
  }) =>
      TradeProposal(
        id: id ?? this.id,
        fromUserId: fromUserId ?? this.fromUserId,
        fromUserName: fromUserName ?? this.fromUserName,
        targetTeaBagId: targetTeaBagId ?? this.targetTeaBagId,
        targetTeaBagName: targetTeaBagName ?? this.targetTeaBagName,
        message: message ?? this.message,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
      );
}
