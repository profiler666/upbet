import 'package:cloud_firestore/cloud_firestore.dart';

class RewardContribution {
  final String id;
  final String type; // 'monetary' or 'nonMonetary'
  final dynamic value; // double for monetary, String for non-monetary
  final int quantity;
  final Timestamp timestamp;

  RewardContribution({
    required this.id,
    required this.type,
    required this.value,
    required this.quantity,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'type': type,
    'value': value,
    'quantity': quantity,
    'timestamp': timestamp,
  };

  factory RewardContribution.fromMap(Map<String, dynamic> map) => RewardContribution(
    id: map['id'] as String,
    type: map['type'] as String,
    value: map['value'],
    quantity: map['quantity'] as int,
    timestamp: map['timestamp'] as Timestamp,
  );
} 