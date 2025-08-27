import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/model/notification_item.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationItem> _items = [];

  List<NotificationItem> get items => _items;

  NotificationProvider() {
    loadFromPrefs();
  }

  Future<void> loadFromPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('notifications');
    if (data != null) {
      final decoded = json.decode(data) as List;
      _items = decoded.map((e) => NotificationItem.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> saveToPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final data = json.encode(_items.map((e) => e.toJson()).toList());
    await prefs.setString('notifications', data);
  }

  void addNotification(NotificationItem item) {
    _items.insert(0, item);
    notifyListeners();
    saveToPrefs();
  }

  void markAsRead(int index) {
    _items[index].isRead = true;
    notifyListeners();
    saveToPrefs();
  }

  void togglePin(int index) {
    _items[index].isPinned = !_items[index].isPinned;
    notifyListeners();
    saveToPrefs();
  }

  void clearAll() {
    _items.clear();
    notifyListeners();
    saveToPrefs();
  }
  
  void removeNotificationById(String id) async {
  _items.removeWhere((element) => element.id == id);
  notifyListeners();
  saveToPrefs();
}

}
