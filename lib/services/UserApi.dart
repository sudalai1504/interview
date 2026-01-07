import 'package:dio/dio.dart';

class ApiService {
  final Dio dio = Dio();

  Future<List<dynamic>> fetchUsers() async {
    final res =
    await dio.get("https://jsonplaceholder.typicode.com/users");
    return res.data;
  }
}
