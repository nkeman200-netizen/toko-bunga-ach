import 'package:material_ui/material_ui.dart';

/// State navigasi 4 tab utama Etalase Pembeli (`Beranda | Favorit | Pesanan | Akun`).
class NavigationProvider extends ChangeNotifier {
  static const int tabCount = 4;

  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void setIndex(int index) {
    if (index < 0 || index >= tabCount || index == _currentIndex) {
      return;
    }

    _currentIndex = index;
    notifyListeners();
  }
}
