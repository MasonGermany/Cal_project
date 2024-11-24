import 'package:cal_counting/model/foodcal.dart';
import 'package:flutter/foundation.dart';

class FoodcalProvider with ChangeNotifier {
  List<Foodcal> foodcal = [];
  List<Foodcal> getFoodcal() {
    return foodcal;
  }

  void adFoodcal(Foodcal statement) {
    foodcal.insert(0, statement);
    notifyListeners();
  }
}
