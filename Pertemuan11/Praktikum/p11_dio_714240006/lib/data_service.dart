import 'user.dart';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

final Dio dio = Dio(
  BaseOptions(
    baseUrl: 'https://reqres.in/api',
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'x-api-key': 'free_user_3MsJnYmDfVKLnSbOXsigOSOORUq', // API Key
    },
  ),
);

class DataService {
  Future<dynamic> getUsers() async {
    try {
      final res = await dio.get('/users');

      debugPrint('STATUS: ${res.statusCode}');
      debugPrint('DATA  : ${res.data}');

      return res.data;
    } catch (e) {
      debugPrint('ERROR: $e');
      return null;
    }
  }

  Future<UserCreate?> postUser(UserCreate user) async {
    try {
      final response = await dio.post('/users', data: user.toMap());

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('DATA  : ${response.data}');

      if (response.statusCode == 201) {
        return UserCreate.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      debugPrint('DIO ERROR: ${e.response?.statusCode} - ${e.response?.data}');
      return null;
    } catch (e) {
      debugPrint('ERROR: $e');
      return null;
    }
  }

  Future<dynamic> putUser(String idUser, String name, String job) async {
    try {
      final response = await dio.put(
        '/users/$idUser',
        data: {'name': name, 'job': job},
      );

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('DATA  : ${response.data}');

      // ReqRes biasanya mengembalikan 200 (OK) untuk PUT update user
      if (response.statusCode == 200) {
        return {
          'name': response.data['name'],
          'job': response.data['job'],
          'updatedAt': response.data['updatedAt'],
        };
      }
      return null;
    } on DioException catch (e) {
      debugPrint('DIO ERROR: ${e.response?.statusCode} - ${e.response?.data}');
      return null;
    } catch (e) {
      debugPrint('ERROR: $e');
      return null;
    }
  }

  Future<dynamic> deleteUser(String idUser) async {
    try {
      final response = await dio.delete('/users/$idUser');

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('DATA  : ${response.data}');

      // ReqRes mengembalikan 204 (No Content) untuk DELETE yang berhasil
      if (response.statusCode == 204) {
        return 'Delete user success';
      }
      return null;
    } on DioException catch (e) {
      debugPrint('DIO ERROR: ${e.response?.statusCode} - ${e.response?.data}');
      return null;
    } catch (e) {
      debugPrint('ERROR: $e');
      return null;
    }
  }

  Future<Iterable<User>?> getUserModel() async {
    try {
      final response = await dio.get('/users');

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('DATA  : ${response.data}');

      if (response.statusCode == 200) {
        final List data = response.data['data'];
        return data.map((e) => User.fromJson(e)).toList();
      }
      return null;
    } on DioException catch (e) {
      debugPrint('DIO ERROR: ${e.response?.statusCode} - ${e.response?.data}');
      return null;
    } catch (e) {
      debugPrint('ERROR: $e');
      return null;
    }
  }
}
