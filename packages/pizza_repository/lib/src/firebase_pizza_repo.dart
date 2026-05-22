import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../pizza_repository.dart';

class FirebasePizzaRepo implements PizzaRepo {
  final pizzaCollection = FirebaseFirestore.instance.collection('pizzas');

  Future<List<Pizza>> getPizza() async {
    try {
      return await pizzaCollection.get().then((value) {
        return value.docs.map((e) {
          try {
            return Pizza.fromEntity(PizzaEntity.fromDocument(e.data()));
          } catch (error) {
            // In ra ID của tài liệu bị lỗi để bạn kiểm tra đúng mục đó
            log("LỖI TẠI DOCUMENT ID: ${e.id}");
            log("Dữ liệu thô: ${e.data()}");
            rethrow;
          }
        }).toList();
      });
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }
}