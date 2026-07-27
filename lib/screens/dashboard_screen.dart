import 'package:flutter/material.dart';
import '../models/tutoring_room.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/blockchain_badge.dart';
import '../widgets/wallet_modal.dart';
import 'room_detail_screen.dart';
import 'create_room_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AppState _appState = AppState();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      _appState.setSearchQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCustomCategoryFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: [AppColors.cardShadow],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('เลือกหมวดหมู่อื่นๆ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_appState.customCategories.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('ยังไม่มีหมวดหมู่อื่นๆ ที่ลงทะเบียนไว้', style: TextStyle(color: AppColors.textMuted)),
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _appState.customCategories.map((catName) {
                  final isSelected = _appState.customCategoryFilter == catName;
                  return ChoiceChip(
                    label: Text(catName),
                    selected: isSelected,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.surfaceWarm,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.textLight : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (_) {
                      _appState.setCategory(RoomCategory.other, customCategoryName: catName);
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  _appState.setCategory(RoomCategory.other, customCategoryName: null);
                  Navigator.pop(ctx);
                },
                child: const Text('แสดงหมวดหมู่อื่นๆ ทั้งหมด'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredRooms = _appState.filteredRooms;
    final wallet = _appState.blockchainService;
    final searchQuery = _appState.searchQuery.trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Top App Bar Header
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: AppColors.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Tutoring Hub',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.accent,
                                    letterSpacing: 0.5,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'หน้าหลัก (ค้นหาห้องติว)',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontSize: 24,
                              ),
                        ),
                      ],
                    ),

                    // Web3 Wallet Badge Button
                    InkWell(
                      onTap: () => WalletModal.show(context),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: wallet.isConnected 
                              ? AppColors.blockchainLight 
                              : AppColors.nudeLight,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: wallet.isConnected 
                                ? AppColors.blockchain 
                                : AppColors.nudeMedium,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet_rounded,
                              size: 18,
                              color: wallet.isConnected ? AppColors.blockchain : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              wallet.isConnected ? wallet.shortWalletAddress : 'เชื่อมต่อ Wallet',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: wallet.isConnected ? AppColors.blockchain : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Search Bar & Platform Banner
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    // Search Input (Searches title, category, tutor name, and topics)
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'ค้นหาหัวข้อ, หมวดหมู่วิชา, หรือชื่อผู้ติว...',
                        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.cancel_rounded, size: 20, color: AppColors.textMuted),
                                onPressed: () {
                                  _searchController.clear();
                                  _appState.setSearchQuery('');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Platform Trust & Banner Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF7ECE1), Color(0xFFEFE2D3)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.nudeMedium),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [AppColors.softShadow],
                            ),
                            child: const Icon(
                              Icons.security_rounded,
                              color: AppColors.accent,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'ระบบมัดจำด้วย Smart Contract Escrow',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'เงินมัดจำถูกล็อกอย่างปลอดภัย คืนเงินอัตโนมัติ 100% หากการติวถูกยกเลิก',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Horizontal Category Selector Chips
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: RoomCategory.values.length,
                  itemBuilder: (context, index) {
                    final category = RoomCategory.values[index];
                    final isSelected = _appState.selectedCategory == category;
                    final customFilter = _appState.customCategoryFilter;

                    String chipLabel = category.label;
                    if (category == RoomCategory.other && customFilter != null) {
                      chipLabel = 'อื่นๆ ($customFilter)';
                    }

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: isSelected,
                        showCheckmark: false,
                        avatar: Icon(
                          category.icon,
                          size: 16,
                          color: isSelected ? AppColors.textLight : AppColors.accent,
                        ),
                        label: Text(chipLabel),
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? AppColors.textLight : AppColors.textPrimary,
                        ),
                        backgroundColor: AppColors.surfaceWarm,
                        selectedColor: AppColors.accent,
                        side: BorderSide(
                          color: isSelected ? AppColors.accent : AppColors.border,
                        ),
                        onSelected: (_) {
                          if (category == RoomCategory.other) {
                            _appState.setCategory(RoomCategory.other);
                            _showCustomCategoryFilterSheet();
                          } else {
                            _appState.setCategory(category);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ),

            // List Title & Count
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'รายการห้องติวที่เปิดรับสมัคร',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.nudeLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${filteredRooms.length} ห้อง',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Tutoring Room List Cards or Strict Search Empty State
            if (filteredRooms.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off_rounded, size: 64, color: AppColors.textMuted),
                        const SizedBox(height: 16),
                        Text(
                          searchQuery.isNotEmpty 
                              ? 'ไม่พบคำที่ค้นหา "$searchQuery"'
                              : 'ไม่พบห้องติวตามหมวดหมู่ที่เลือก',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'โปรดตรวจสอบคำที่พิมพ์ให้ถูกต้อง หรือลองค้นหาด้วยคำอื่น',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                        ),
                        if (searchQuery.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          OutlinedButton.icon(
                            onPressed: () {
                              _searchController.clear();
                              _appState.setSearchQuery('');
                            },
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('ล้างคำค้นหา'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final room = filteredRooms[index];
                      return _RoomCardItem(
                        room: room,
                        onTap: () {
                          // Navigation to Room Detail Screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RoomDetailScreen(roomId: room.id),
                            ),
                          );
                        },
                        onTutorTap: () {
                          // Open Tutor Profile Screen
                          final tutorProfile = _appState.getTutorByName(room.tutorName);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProfileScreen(userProfile: tutorProfile),
                            ),
                          );
                        },
                      );
                    },
                    childCount: filteredRooms.length,
                  ),
                ),
              ),
          ],
        ),
      ),

      // Floating Action Button: Create New Room
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Navigation to Create Room Screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateRoomScreen(),
            ),
          );
        },
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.textLight,
        elevation: 4,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'สร้างห้องติวใหม่',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _RoomCardItem extends StatelessWidget {
  final TutoringRoom room;
  final VoidCallback onTap;
  final VoidCallback onTutorTap;

  const _RoomCardItem({
    required this.room,
    required this.onTap,
    required this.onTutorTap,
  });

  @override
  Widget build(BuildContext context) {
    final double seatPercent = room.currentSeats / room.maxSeats;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: const [AppColors.softShadow],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Category, Privacy & Status Badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.nudeLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        room.category,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Public / Private Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: room.isPrivate ? AppColors.accentLight : AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: room.isPrivate ? AppColors.accent.withValues(alpha: 0.4) : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            room.isPrivate ? Icons.lock_rounded : Icons.public_rounded,
                            size: 12,
                            color: room.isPrivate ? AppColors.accent : AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            room.isPrivate ? 'ส่วนตัว' : 'สาธารณะ',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: room.isPrivate ? AppColors.accent : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (room.isDepositPaid)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.check_circle_rounded, size: 14, color: AppColors.success),
                            SizedBox(width: 4),
                            Text(
                              'มัดจำแล้ว',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      const BlockchainBadge(label: 'Escrow Ready'),
                  ],
                ),
                const SizedBox(height: 12),

                // Title
                Text(
                  room.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 16,
                        height: 1.3,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),

                // Tutor Avatar & Rating (Interactive -> Opens Tutor Profile)
                InkWell(
                  onTap: onTutorTap,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.nudeMedium,
                          backgroundImage: NetworkImage(room.tutorAvatarUrl),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          room.tutorName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accent,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.info_outline_rounded, size: 12, color: AppColors.accent),
                        const Spacer(),
                        const Icon(Icons.star_rounded, size: 16, color: Color(0xFFE5A638)),
                        const SizedBox(width: 4),
                        Text(
                          room.tutorRating.toString(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 24, color: AppColors.border),

                // Date/Time & Seat Capacity Bar
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 6),
                    Text(
                      room.dateString,
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                    const Spacer(),
                    const Icon(Icons.people_outline_rounded, size: 16, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      '${room.currentSeats}/${room.maxSeats} คน',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Progress Bar for Seats
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: seatPercent,
                    backgroundColor: AppColors.nudeLight,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      seatPercent >= 1.0 ? Colors.redAccent : AppColors.accent,
                    ),
                    minHeight: 5,
                  ),
                ),
                const SizedBox(height: 14),

                // Bottom Row: Deposit Amount & Action Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'เงินมัดจำเข้าร่วม:',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                        Row(
                          children: [
                            Text(
                              '฿${room.depositFeeTHB.toInt()}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accent,
                              ),
                            ),
                            Text(
                              ' (${room.depositFeeETH} ETH)',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.blockchain,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.accentLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: const [
                          Text(
                            'ดูรายละเอียด',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accent,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.accent),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
