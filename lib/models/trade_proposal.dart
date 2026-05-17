import 'package:cloud_firestore/cloud_firestore.dart';

enum TradeProposalStatus { pending, accepted, declined, counterOffered }

TradeProposalStatus _statusFromString(String? s) {
  switch (s) {
    case 'accepted':
      return TradeProposalStatus.accepted;
    case 'declined':
      return TradeProposalStatus.declined;
    case 'counterOffered':
      return TradeProposalStatus.counterOffered;
    default:
      return TradeProposalStatus.pending;
  }
}

class TradeProposal {
  const TradeProposal({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.targetTeaBagId,
    required this.targetTeaBagName,
    required this.status,
    required this.createdAt,
    required this.readByAdmin,
    this.message,
    this.adminReply,
    this.updatedAt,
  });

  final String id;
  final String fromUserId;
  final String fromUserName;
  final String targetTeaBagId;
  final String targetTeaBagName;
  final String? message;
  final TradeProposalStatus status;
  final bool readByAdmin;
  final String? adminReply;
  final DateTime? updatedAt;
  final DateTime createdAt;

  factory TradeProposal.fromJson(String id, Map<String, dynamic> json) =>
      TradeProposal(
        id: id,
        fromUserId: json['fromUserId'] as String,
        fromUserName: json['fromUserName'] as String,
        targetTeaBagId: json['targetTeaBagId'] as String,
        targetTeaBagName: json['targetTeaBagName'] as String,
        message: json['message'] as String?,
        status: _statusFromString(json['status'] as String?),
        readByAdmin: (json['readByAdmin'] as bool?) ?? false,
        adminReply: json['adminReply'] as String?,
        createdAt: (json['createdAt'] as Timestamp).toDate(),
        updatedAt: json['updatedAt'] != null
            ? (json['updatedAt'] as Timestamp).toDate()
            : null,
      );

  Map<String, dynamic> toJson() => {
        'fromUserId': fromUserId,
        'fromUserName': fromUserName,
        'targetTeaBagId': targetTeaBagId,
        'targetTeaBagName': targetTeaBagName,
        'message': message,
        'status': status.name,
        'readByAdmin': readByAdmin,
        'adminReply': adminReply,
        'createdAt': Timestamp.fromDate(createdAt),
        if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      };

  TradeProposal copyWith({
    String? id,
    String? fromUserId,
    String? fromUserName,
    String? targetTeaBagId,
    String? targetTeaBagName,
    String? message,
    TradeProposalStatus? status,
    bool? readByAdmin,
    String? adminReply,
    DateTime? updatedAt,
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
        readByAdmin: readByAdmin ?? this.readByAdmin,
        adminReply: adminReply ?? this.adminReply,
        updatedAt: updatedAt ?? this.updatedAt,
        createdAt: createdAt ?? this.createdAt,
      );
}
