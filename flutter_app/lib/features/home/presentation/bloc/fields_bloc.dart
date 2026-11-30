import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/fields_repository.dart';
import '../../data/models/field_model.dart';

// Events
abstract class FieldsEvent extends Equatable {
  const FieldsEvent();

  @override
  List<Object?> get props => [];
}

class FieldsLoadRequested extends FieldsEvent {
  final String? query;

  const FieldsLoadRequested({this.query});

  @override
  List<Object?> get props => [query];
}

class FieldDetailLoadRequested extends FieldsEvent {
  final int fieldId;

  const FieldDetailLoadRequested(this.fieldId);

  @override
  List<Object> get props => [fieldId];
}

// States
abstract class FieldsState extends Equatable {
  const FieldsState();

  @override
  List<Object?> get props => [];
}

class FieldsInitial extends FieldsState {}

class FieldsLoading extends FieldsState {}

class FieldsLoaded extends FieldsState {
  final List<FieldModel> fields;

  const FieldsLoaded(this.fields);

  @override
  List<Object> get props => [fields];
}

class FieldDetailLoading extends FieldsState {}

class FieldDetailLoaded extends FieldsState {
  final FieldModel field;

  const FieldDetailLoaded(this.field);

  @override
  List<Object> get props => [field];
}

class FieldsError extends FieldsState {
  final String message;

  const FieldsError(this.message);

  @override
  List<Object> get props => [message];
}

// Bloc
class FieldsBloc extends Bloc<FieldsEvent, FieldsState> {
  final FieldsRepository _fieldsRepository;

  FieldsBloc({required FieldsRepository fieldsRepository})
      : _fieldsRepository = fieldsRepository,
        super(FieldsInitial()) {
    on<FieldsLoadRequested>(_onFieldsLoadRequested);
    on<FieldDetailLoadRequested>(_onFieldDetailLoadRequested);
  }

  Future<void> _onFieldsLoadRequested(
    FieldsLoadRequested event,
    Emitter<FieldsState> emit,
  ) async {
    emit(FieldsLoading());
    try {
      final fields = await _fieldsRepository.getFields(query: event.query);
      emit(FieldsLoaded(fields));
    } catch (e) {
      emit(FieldsError(e.toString()));
    }
  }

  Future<void> _onFieldDetailLoadRequested(
    FieldDetailLoadRequested event,
    Emitter<FieldsState> emit,
  ) async {
    emit(FieldDetailLoading());
    try {
      final field = await _fieldsRepository.getField(event.fieldId);
      emit(FieldDetailLoaded(field));
    } catch (e) {
      emit(FieldsError(e.toString()));
    }
  }
}
