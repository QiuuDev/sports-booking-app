import '../../../../core/services/api_service.dart';
import '../models/booking_model.dart';

class BookingRepository {
  final ApiService _apiService;

  BookingRepository(this._apiService);

  Future<BookingModel> createBooking({
    required int fieldId,
    required DateTime startTime,
    required DateTime endTime,
    required DateTime bookingDate,
  }) async {
    final response = await _apiService.post('/bookings', data: {
      'field_id': fieldId,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'booking_date': bookingDate.toIso8601String(),
    });

    return BookingModel.fromJson(response.data);
  }

  Future<List<BookingModel>> getUserBookings() async {
    final response = await _apiService.get('/users/me/bookings');
    return (response.data as List)
        .map((json) => BookingModel.fromJson(json))
        .toList();
  }
}
