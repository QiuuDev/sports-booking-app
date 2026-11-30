import 'package:equatable/equatable.dart';
import '../../../home/data/models/field_model.dart';

class BookingModel extends Equatable {
  final int id;
  final FieldModel field;
  final DateTime startTime;
  final DateTime endTime;
  final double totalPrice;
  final String status;
  final DateTime bookingDate;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.field,
    required this.startTime,
    required this.endTime,
    required this.totalPrice,
    required this.status,
    required this.bookingDate,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'],
      field: FieldModel.fromJson(json['field']),
      startTime: DateTime.parse(json['start_time']),
      endTime: DateTime.parse(json['end_time']),
      totalPrice: (json['total_price'] as num).toDouble(),
      status: json['status'],
      bookingDate: DateTime.parse(json['booking_date']),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  @override
  List<Object> get props => [
        id,
        field,
        startTime,
        endTime,
        totalPrice,
        status,
        bookingDate,
        createdAt,
      ];
}
