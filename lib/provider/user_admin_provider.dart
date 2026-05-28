import 'package:flutter/material.dart';
import 'package:doan_lttdd/models/user_model.dart';
import 'package:doan_lttdd/database/database_helper.dart';
 
class UserAdminProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  
  List<User> _users = [];
  bool _isLoading = false;
  String? _errorMessage;
  User? _selectedUser;
 
  // Getters
  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get selectedUser => _selectedUser;
 
  UserAdminProvider() {
    _init();
  }
 
  Future<void> _init() async {
    await fetchUsers();
  }
 
  /// Fetch all users - từ database
  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
 
    try {
      // ✨ Lấy users từ database thực
      final userData = await _dbHelper.query('users');
      
      if (userData.isNotEmpty) {
        // Nếu database có data, dùng data đó
        _users = userData.map((data) => User.fromJson(data)).toList();
      } else {
        // Nếu database trống, dùng mock data
        _users = [
          User(
            id: 'u1',
            email: 'test@gmail.com',
            name: 'Test User',
            avatarUrl: '',
            points: 100,
            phone: '0123456789',
            address: 'Hồ Chí Minh',
            role: 'user',
            isActive: true,
            createdAt: DateTime.now().subtract(const Duration(days: 5)),
          ),
          User(
            id: 'u2',
            email: 'john@gmail.com',
            name: 'John Doe',
            avatarUrl: '',
            points: 250,
            phone: '0987654321',
            address: 'Hà Nội',
            role: 'user',
            isActive: true,
            createdAt: DateTime.now().subtract(const Duration(days: 10)),
          ),
          User(
            id: 'u3',
            email: 'jane@gmail.com',
            name: 'Jane Smith',
            avatarUrl: '',
            points: 500,
            phone: '0912345678',
            address: 'Đà Nẵng',
            role: 'user',
            isActive: false,
            createdAt: DateTime.now().subtract(const Duration(days: 20)),
          ),
        ];
      }
 
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to fetch users: $e';
      print('Fetch users error: $e');
      
      // Fallback to mock data nếu lỗi
      _users = [
        User(
          id: 'u1',
          email: 'test@gmail.com',
          name: 'Test User',
          avatarUrl: '',
          points: 100,
          phone: '0123456789',
          address: 'Hồ Chí Minh',
          role: 'user',
          isActive: true,
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
        ),
      ];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
 
  /// ✨ Refresh users từ database (gọi khi cần cập nhật)
  Future<void> refreshUsers() async {
    await fetchUsers();
  }
 
  /// Get user by id
  User? getUserById(String id) {
    try {
      return _users.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }
 
  /// Select user for detail view
  void selectUser(User user) {
    _selectedUser = user;
    notifyListeners();
  }
 
  /// Add new user
  Future<bool> addUser({
    required String email,
    required String name,
    String? password,
    String? phone,
    String? address,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
 
    try {
      if (email.isEmpty || name.isEmpty) {
        _errorMessage = 'Email and name are required';
        return false;
      }
 
      if (_users.any((user) => user.email.toLowerCase() == email.toLowerCase())) {
        _errorMessage = 'Email already exists';
        return false;
      }
 
      final newUser = User(
        id: 'u${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        name: name,
        phone: phone ?? '',
        address: address ?? '',
        role: 'user',
        isActive: true,
        createdAt: DateTime.now(),
        avatarUrl: '',
        points: 0,
      );
 
      // ✨ Lưu vào database
      try {
        await _dbHelper.insert('users', newUser.toJson());
      } catch (e) {
        print('Database insert error: $e');
      }
 
      _users.add(newUser);
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add user: $e';
      print('Add user error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
 
  /// Update user
  Future<bool> updateUser({
    required String userId,
    required String name,
    required String email,
    String? phone,
    String? address,
    bool? isActive,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
 
    try {
      if (name.isEmpty || email.isEmpty) {
        _errorMessage = 'Name and email are required';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      // Find user index
      final index = _users.indexWhere((user) => user.id == userId);
      if (index == -1) {
        _errorMessage = 'User not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      // Check email not used by other users
      if (_users.any((user) =>
          user.email == email && user.id != userId)) {
        _errorMessage = 'Email already used by another user';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      // Update user
      final user = _users[index];
      user.name = name;
      user.phone = phone;
      user.address = address;
      if (isActive != null) {
        user.isActive = isActive;
      }
 
      // ✨ Cập nhật database
      try {
        await _dbHelper.update(
          'users',
          user.toJson(),
          where: 'id = ?',
          whereArgs: [userId],
        );
      } catch (e) {
        print('Database update error: $e');
      }
 
      _users[index] = user;
      _selectedUser = user;
      _errorMessage = null;
 
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update user: $e';
      print('Update user error: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
 
  /// Delete user
  Future<bool> deleteUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
 
    try {
      final index = _users.indexWhere((user) => user.id == userId);
      if (index == -1) {
        _errorMessage = 'User not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      // ✨ Xóa từ database
      try {
        await _dbHelper.delete(
          'users',
          where: 'id = ?',
          whereArgs: [userId],
        );
      } catch (e) {
        print('Database delete error: $e');
      }
 
      _users.removeAt(index);
      _selectedUser = null;
      _errorMessage = null;
 
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete user: $e';
      print('Delete user error: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
 
  /// Toggle user active status
  Future<bool> toggleUserStatus(String userId) async {
    _isLoading = true;
    notifyListeners();
 
    try {
      final index = _users.indexWhere((user) => user.id == userId);
      if (index == -1) {
        _errorMessage = 'User not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      final user = _users[index];
      user.isActive = !user.isActive;
 
      // ✨ Cập nhật database
      try {
        await _dbHelper.update(
          'users',
          user.toJson(),
          where: 'id = ?',
          whereArgs: [userId],
        );
      } catch (e) {
        print('Database update error: $e');
      }
 
      _users[index] = user;
 
      if (_selectedUser?.id == userId) {
        _selectedUser = user;
      }
 
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to toggle user status: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
 
  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}