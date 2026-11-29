import 'package:flutter/foundation.dart';

/// Coordinates the bottom-navigation shell and cross-tab requests.
class ShellController extends ChangeNotifier {
  int _tabIndex = 0;
  int _searchTabRequestId = 0;
  int _requestedSearchTab = 1;

  int get tabIndex => _tabIndex;

  /// Increments whenever a screen asks the Search tab to open a sub-tab.
  int get searchTabRequestId => _searchTabRequestId;

  /// 0 = Map, 1 = Search.
  int get requestedSearchTab => _requestedSearchTab;

  void selectTab(int index) {
    if (index == _tabIndex) {
      return;
    }
    _tabIndex = index;
    notifyListeners();
  }

  /// Selects the Search tab and requests one of its sub-tabs.
  void openSearchTab(int subTabIndex) {
    _tabIndex = 2;
    _requestedSearchTab = subTabIndex;
    _searchTabRequestId++;
    notifyListeners();
  }
}
