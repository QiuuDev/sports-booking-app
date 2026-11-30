import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/models/booking_model.dart';

// Events
abstract class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object> get props => [];
}

class BookingCreateRequested extends BookingEvent {
  final int fieldId;
  final DateTime startTime;
  final DateTime endTime;
  final DateTime bookingDate;

  const BookingCreateRequested({
    required this.fieldId,
    required this.startTime,
    required this.endTime,
    required this.bookingDate,
  });

  @override
  List<Object> get props => [fieldId, startTime, endTime, bookingDate];
}

class BookingHistoryLoadRequested extends BookingEvent {}

// States
abstract class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingSuccess extends BookingState {
  final BookingModel booking;

  const BookingSuccess(this.booking);

  @override
  List<Object> get props => [booking];
}

class BookingHistoryLoaded extends BookingState {
  final List<BookingModel> bookings;

  const BookingHistoryLoaded(this.bookings);

  @override
  List<Object> get props => [bookings];
}

class BookingError extends BookingState {
  final String message;

  const BookingError(this.message);

  @override
  List<Object> get props => [message];
}

// Bloc
class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final BookingRepository _bookingRepository;

  BookingBloc({required BookingRepository bookingRepository})
      : _bookingRepository = bookingRepository,
        super(BookingInitial()) {
    on<BookingCreateRequested>(_onBookingCreateRequested);
    on<BookingHistoryLoadRequested>(_onBookingHistoryLoadRequested);
  }

  Future<void> _onBookingCreateRequested(
    BookingCreateRequested event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());
    try {
      final booking = await _bookingRepository.createBooking(
        fieldId: event.fieldId,
        startTime: event.startTime,
        endTime: event.endTime,
        bookingDate: event.bookingDate,
      );
      emit(BookingSuccess(booking));
    } catch (e) {
      emit(BookingError(e.toString()));
    }
  }

  Future<void> _onBookingHistoryLoadRequested(
    BookingHistoryLoadRequested event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());
    try {
      final bookings = await _bookingRepository.getUserBookings();
      emit(BookingHistoryLoaded(bookings));
    } catch (e) {
      emit(BookingError(e.toString()));
    }
  }
}
