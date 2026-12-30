import 'package:flutter/foundation.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Tahap 5   : ChangeNotifier dan notifyListeners()

class CourseProvider extends ChangeNotifier {
  final Set<String> favorites = {'MOB01', 'MOB03'};

  bool isFavorite(String id) => favorites.contains(id);

  int get favoriteCount => favorites.length;

  void toggleFavorite(String id) {
    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    notifyListeners();
  }

  void clearFavorites() {
    favorites.clear();
    notifyListeners();
  }
}
