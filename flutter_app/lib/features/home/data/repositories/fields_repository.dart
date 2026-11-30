import '../../../../core/services/api_service.dart';
import '../models/field_model.dart';

class FieldsRepository {
  final ApiService _apiService;

  FieldsRepository(this._apiService);

  Future<List<FieldModel>> getFields({String? query}) async {
    final response = await _apiService.get(
      '/fields',
      queryParameters: query != null ? {'query': query} : null,
    );

    return (response.data as List)
        .map((json) => FieldModel.fromJson(json))
        .toList();
  }

  Future<FieldModel> getField(int id) async {
    final response = await _apiService.get('/fields/$id');
    return FieldModel.fromJson(response.data);
  }
}
