import 'package:flutter/material.dart';
import '../models/tutoring_room.dart';
import '../models/user_profile.dart';
import '../services/blockchain_mock_service.dart';

class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  final BlockchainMockService _blockchainService = BlockchainMockService();
  BlockchainMockService get blockchainService => _blockchainService;

  // Profiles State
  UserProfile _myProfile = UserProfile.currentUser;
  UserProfile get myProfile => _myProfile;

  List<UserProfile> _tutorProfiles = List.from(UserProfile.sampleTutors);
  List<UserProfile> get tutorProfiles => _tutorProfiles;

  // Rooms State
  late List<TutoringRoom> _rooms;
  List<TutoringRoom> get rooms => _rooms;

  // Dynamic Custom Category Storage
  final List<String> _customCategories = [
    'ภาษาญี่ปุ่น',
    'UX/UI Design',
    'ฟิสิกส์ประยุกต์',
    'การเงิน & การลงทุน',
  ];
  List<String> get customCategories => List.unmodifiable(_customCategories);

  // Filter & Search State
  RoomCategory _selectedCategory = RoomCategory.all;
  RoomCategory get selectedCategory => _selectedCategory;

  String? _customCategoryFilter;
  String? get customCategoryFilter => _customCategoryFilter;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  // Active Navigation Index
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  // Toast Notification State
  String? _toastMessage;
  bool _isToastError = false;
  String? get toastMessage => _toastMessage;
  bool get isToastError => _isToastError;

  void initialize() {
    _rooms = List.from(TutoringRoom.sampleRooms);
    _blockchainService.addListener(notifyListeners);
  }

  void setCategory(RoomCategory category, {String? customCategoryName}) {
    _selectedCategory = category;
    _customCategoryFilter = customCategoryName;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  void updateMyProfile(UserProfile newProfile) {
    _myProfile = newProfile;
    notifyListeners();
  }

  /// Get Tutor Profile by Tutor Name
  UserProfile getTutorByName(String tutorName) {
    return _tutorProfiles.firstWhere(
      (t) => t.name.toLowerCase().contains(tutorName.toLowerCase()) || 
             tutorName.toLowerCase().contains(t.name.toLowerCase()),
      orElse: () => UserProfile(
        id: 'tutor-generic',
        name: tutorName,
        age: 28,
        institution: 'มหาวิทยาลัยชั้นนำ',
        bio: 'ผู้สอนประจำรายวิชา มีความเชี่ยวชาญในการติวและถ่ายทอดความรู้',
        interests: ['การศึกษา', 'การสอน'],
        learningPreference: 'ทั้งออนไลน์ & ออนไซต์',
        memberSince: DateTime(2025, 6, 1),
        avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
        isTutor: true,
        rating: 4.9,
      ),
    );
  }

  /// Get Rooms opened/taught by a specific tutor
  List<TutoringRoom> getRoomsByTutor(String tutorName) {
    return _rooms.where((r) {
      return r.tutorName.toLowerCase().contains(tutorName.toLowerCase()) ||
             tutorName.toLowerCase().contains(r.tutorName.toLowerCase());
    }).toList();
  }

  /// Add custom category dynamically for reuse
  void addCustomCategory(String name) {
    final cleanName = name.trim();
    if (cleanName.isNotEmpty && !_customCategories.contains(cleanName)) {
      _customCategories.add(cleanName);
      notifyListeners();
    }
  }

  /// Filtered rooms getter with search by title, category, tutor, or topics
  List<TutoringRoom> get filteredRooms {
    final query = _searchQuery.trim().toLowerCase();

    return _rooms.where((room) {
      // Category Match
      bool matchesCategory = true;
      if (_selectedCategory == RoomCategory.other && _customCategoryFilter != null) {
        matchesCategory = room.category.toLowerCase() == _customCategoryFilter!.toLowerCase();
      } else if (_selectedCategory != RoomCategory.all) {
        matchesCategory = room.category == _selectedCategory.label;
      }

      // Search Query Match (Title, Category, Tutor, Topics)
      bool matchesQuery = true;
      if (query.isNotEmpty) {
        final titleMatch = room.title.toLowerCase().contains(query);
        final tutorMatch = room.tutorName.toLowerCase().contains(query);
        final categoryMatch = room.category.toLowerCase().contains(query);
        final topicsMatch = room.topics.any((t) => t.toLowerCase().contains(query));
        matchesQuery = titleMatch || tutorMatch || categoryMatch || topicsMatch;
      }

      return matchesCategory && matchesQuery;
    }).toList();
  }

  /// List of joined / deposited rooms for History Tab
  List<TutoringRoom> get joinedHistoryRooms {
    return _rooms.where((r) => r.isDepositPaid).toList();
  }

  // Add new created room
  void addNewRoom(TutoringRoom newRoom) {
    _rooms.insert(0, newRoom);
    showToast('สร้างห้องติว "${newRoom.title}" เรียบร้อยแล้ว!');
    notifyListeners();
  }

  // Mark room deposit paid
  void markDepositPaid(String roomId, String txHash) {
    final index = _rooms.indexWhere((r) => r.id == roomId);
    if (index != -1) {
      _rooms[index].isDepositPaid = true;
      _rooms[index].paymentTxHash = txHash;
      _rooms[index].joinedAt = DateTime.now();
      _rooms[index] = TutoringRoom(
        id: _rooms[index].id,
        title: _rooms[index].title,
        category: _rooms[index].category,
        tutorName: _rooms[index].tutorName,
        tutorAvatarUrl: _rooms[index].tutorAvatarUrl,
        tutorRating: _rooms[index].tutorRating,
        dateString: _rooms[index].dateString,
        timeString: _rooms[index].timeString,
        currentSeats: _rooms[index].currentSeats + 1,
        maxSeats: _rooms[index].maxSeats,
        depositFeeTHB: _rooms[index].depositFeeTHB,
        depositFeeETH: _rooms[index].depositFeeETH,
        description: _rooms[index].description,
        topics: _rooms[index].topics,
        smartContractAddress: _rooms[index].smartContractAddress,
        isPrivate: _rooms[index].isPrivate,
        accessCode: _rooms[index].accessCode,
        isDepositPaid: true,
        paymentTxHash: txHash,
        joinedAt: DateTime.now(),
      );
      showToast('มัดจำสำเร็จ! บันทึกลงในประวัติการเข้าร่วมแล้ว');
      notifyListeners();
    }
  }

  void showToast(String message, {bool isError = false}) {
    _toastMessage = message;
    _isToastError = isError;
    notifyListeners();

    Future.delayed(const Duration(seconds: 3), () {
      if (_toastMessage == message) {
        _toastMessage = null;
        notifyListeners();
      }
    });
  }

  void clearToast() {
    _toastMessage = null;
    notifyListeners();
  }
}
