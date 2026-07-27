import 'package:flutter/material.dart';
import '../models/tutoring_room.dart';
import '../providers/app_state.dart';
import '../services/blockchain_mock_service.dart';
import '../theme/app_theme.dart';
import '../widgets/blockchain_badge.dart';
import '../widgets/wallet_modal.dart';
import 'profile_screen.dart';

class RoomDetailScreen extends StatefulWidget {
  final String roomId;

  const RoomDetailScreen({
    super.key,
    required this.roomId,
  });

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  final AppState _appState = AppState();
  final BlockchainMockService _blockchain = BlockchainMockService();
  final TextEditingController _passcodeController = TextEditingController();

  bool _isProcessingPayment = false;
  bool _isPasscodeVerified = false;

  @override
  void dispose() {
    _passcodeController.dispose();
    super.dispose();
  }

  /// Passcode Verification Dialog for Private Rooms
  Future<bool> _verifyPasscodeDialog(TutoringRoom room) async {
    if (!room.isPrivate || _isPasscodeVerified) return true;

    String errorMsg = '';
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.background,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: const [
                  Icon(Icons.lock_rounded, color: AppColors.accent),
                  SizedBox(width: 10),
                  Text('ห้องติวส่วนตัว (Private)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('กรุณากรอกรหัสเข้าร่วมห้องที่ได้รับจากผู้สอนเพื่อทำรายการมัดจำ'),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _passcodeController,
                    autofocus: true,
                    style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, fontFamily: 'monospace'),
                    decoration: InputDecoration(
                      hintText: 'กรอกรหัส เช่น ${room.accessCode ?? "ROOM-1234"}',
                      errorText: errorMsg.isNotEmpty ? errorMsg : null,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('ยกเลิก'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final input = _passcodeController.text.trim();
                    if (input.toUpperCase() == (room.accessCode ?? '').toUpperCase()) {
                      Navigator.pop(context, true);
                    } else {
                      setDialogState(() {
                        errorMsg = 'รหัสเข้าร่วมไม่ถูกต้อง!';
                      });
                    }
                  },
                  child: const Text('ยืนยันรหัส'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      setState(() => _isPasscodeVerified = true);
      return true;
    }
    return false;
  }

  /// Payment Action Handler
  Future<void> _handlePayDeposit(TutoringRoom room) async {
    // Step 0: Private Room Passcode Check
    if (room.isPrivate && !_isPasscodeVerified) {
      final ok = await _verifyPasscodeDialog(room);
      if (!ok) return;
    }

    // Step 1: Check Wallet Connection
    if (!_blockchain.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาเชื่อมต่อ Web3 Wallet ก่อนทำรายการชำระเงินมัดจำ'),
          backgroundColor: AppColors.accent,
        ),
      );
      WalletModal.show(context);
      return;
    }

    // Step 2: Show Confirmation Bottom Sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _DepositPaymentConfirmationSheet(
        room: room,
        blockchain: _blockchain,
        onConfirm: () async {
          Navigator.pop(ctx); // Close confirmation modal
          await _executeDepositTransaction(room);
        },
      ),
    );
  }

  /// Execute Blockchain Deposit Transaction
  Future<void> _executeDepositTransaction(TutoringRoom room) async {
    setState(() => _isProcessingPayment = true);

    try {
      // Call Mock Blockchain Hook for Developer #3
      final String txHash = await _blockchain.mockPayDeposit(
        roomId: room.id,
        roomTitle: room.title,
        depositAmountETH: room.depositFeeETH,
        smartContractAddress: room.smartContractAddress,
      );

      // Update Local Room State
      _appState.markDepositPaid(room.id, txHash);

      if (mounted) {
        setState(() => _isProcessingPayment = false);
        _showPaymentSuccessDialog(txHash, room);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessingPayment = false);
        _appState.showToast(e.toString().replaceAll('Exception: ', ''), isError: true);
      }
    }
  }

  void _showPaymentSuccessDialog(String txHash, TutoringRoom room) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.successLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.verified_rounded, color: AppColors.success, size: 50),
            ),
            const SizedBox(height: 16),
            const Text(
              'ชำระเงินมัดจำสำเร็จ!',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 6),
            const Text(
              'สิทธิ์การเข้าเรียนถูกล็อกไว้บน Smart Contract Escrow เรียบร้อยแล้ว',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceWarm,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Transaction Hash:', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  SelectableText(
                    txHash,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('รับทราบ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rooms = _appState.rooms;
    final roomIndex = rooms.indexWhere((r) => r.id == widget.roomId);

    if (roomIndex == -1) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('ไม่พบข้อมูลห้องติว')),
      );
    }

    final room = rooms[roomIndex];
    final tutorProfile = _appState.getTutorByName(room.tutorName);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App Bar Header with Image & Category
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.nudeMedium,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.nudeMedium, AppColors.nudeLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          boxShadow: const [AppColors.softShadow],
                        ),
                        child: Icon(
                          _getCategoryIcon(room.category),
                          size: 40,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          room.category,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share_rounded),
                onPressed: () {
                  _appState.showToast('คัดลอกลิงก์ห้องติวเรียบร้อยแล้ว');
                },
              ),
            ],
          ),

          // Main Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Escrow / Privacy Badges
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const BlockchainBadge(label: 'Smart Contract Escrow'),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: room.isPrivate ? AppColors.accentLight : AppColors.surfaceWarm,
                              borderRadius: BorderRadius.circular(10),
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
                          const SizedBox(width: 8),
                          if (room.isDepositPaid)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.successLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'มัดจำแล้ว',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.success),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    room.title,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 22,
                          height: 1.3,
                        ),
                  ),
                  const SizedBox(height: 20),

                  // Private Passcode Info Box (if private)
                  if (room.isPrivate) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.accentLight.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.key_rounded, color: AppColors.accent, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('ห้องติวนี้เป็นแบบส่วนตัว', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
                                Text(
                                  _isPasscodeVerified || room.isDepositPaid
                                      ? 'รหัสเข้าร่วม: ${room.accessCode}'
                                      : 'ต้องใช้รหัสเข้าร่วมเพื่อชำระเงินมัดจำ',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Tutor Profile Card (Clickable -> Opens Tutor Profile Screen)
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProfileScreen(userProfile: tutorProfile),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                        boxShadow: const [AppColors.softShadow],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundImage: NetworkImage(room.tutorAvatarUrl),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      room.tutorName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: AppColors.accent,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.open_in_new_rounded, size: 14, color: AppColors.accent),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(Icons.verified_rounded, size: 14, color: AppColors.success),
                                    const SizedBox(width: 4),
                                    const Text(
                                      'Verified Tutor',
                                      style: TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(width: 10),
                                    const Icon(Icons.star_rounded, size: 14, color: Color(0xFFE5A638)),
                                    const SizedBox(width: 2),
                                    Text(
                                      room.tutorRating.toString(),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Class Info Cards (Date, Time, Capacity)
                  Row(
                    children: [
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.calendar_today_rounded,
                          label: 'วันเรียน',
                          value: room.dateString,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.access_time_rounded,
                          label: 'เวลาเรียน',
                          value: room.timeString,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoTile(
                    icon: Icons.people_alt_rounded,
                    label: 'จำนวนที่รับสมัคร',
                    value: '${room.currentSeats} / ${room.maxSeats} คน (เหลืออีก ${room.maxSeats - room.currentSeats} ที่นั่ง)',
                    accentColor: AppColors.accent,
                  ),
                  const SizedBox(height: 24),

                  // Description
                  const Text('รายละเอียดห้องติว', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    room.description,
                    style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  // Lesson Topics
                  const Text('หัวข้อบทเรียนที่จะได้เรียนรู้', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Column(
                    children: room.topics.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: AppColors.accentLight,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${entry.key + 1}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                entry.value,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Smart Contract Escrow Box
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.blockchainLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.blockchain.withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.shield_outlined, color: AppColors.blockchain),
                            SizedBox(width: 10),
                            Text(
                              'เงื่อนไข Smart Contract Escrow',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'เงินมัดจำจะถูกล็อกไว้ในสัญญาอัจฉริยะ (Smart Contract) และจะถูกโอนให้ผู้สอนหลังจากคลาสเรียนจบลงอย่างเรียบร้อย',
                          style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Contract Address:', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            Text(
                              '${room.smartContractAddress.substring(0, 8)}...${room.smartContractAddress.substring(room.smartContractAddress.length - 6)}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      // Sticky Bottom Bar with DEPOSIT PAYMENT BUTTON
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [AppColors.cardShadow],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Price Breakdown Column
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'เงินมัดจำประกันสิทธิ์',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  Row(
                    children: [
                      Text(
                        '฿${room.depositFeeTHB.toInt()}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${room.depositFeeETH} ETH)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.blockchain,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 16),

              // Deposit Payment Button
              Expanded(
                child: room.isDepositPaid
                    ? ElevatedButton.icon(
                        onPressed: null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.successLight,
                          disabledBackgroundColor: AppColors.successLight,
                          disabledForegroundColor: AppColors.success,
                        ),
                        icon: const Icon(Icons.check_circle_rounded, color: AppColors.success),
                        label: const Text('ชำระมัดจำสำเร็จแล้ว'),
                      )
                    : ElevatedButton.icon(
                        onPressed: _isProcessingPayment ? null : () => _handlePayDeposit(room),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                        ),
                        icon: _isProcessingPayment
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textLight),
                              )
                            : const Icon(Icons.account_balance_wallet_rounded),
                        label: Text(_isProcessingPayment ? 'กำลังประมวลผล...' : 'ชำระเงินมัดจำ'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'คณิตศาสตร์':
        return Icons.calculate_outlined;
      case 'โปรแกรมมิ่ง':
        return Icons.code_rounded;
      case 'ภาษาอังกฤษ':
        return Icons.translate_rounded;
      case 'วิทยาศาสตร์':
        return Icons.science_outlined;
      default:
        return Icons.school_rounded;
    }
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? accentColor;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: accentColor ?? AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: accentColor ?? AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DepositPaymentConfirmationSheet extends StatelessWidget {
  final TutoringRoom room;
  final BlockchainMockService blockchain;
  final VoidCallback onConfirm;

  const _DepositPaymentConfirmationSheet({
    required this.room,
    required this.blockchain,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    const double estimatedGasETH = 0.0004;
    final double totalETH = room.depositFeeETH + estimatedGasETH;

    return Container(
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
              const Text('ยืนยันชำระเงินมัดจำ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Order summary box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(room.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                Text('ผู้สอน: ${room.tutorName}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const Divider(height: 20, color: AppColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('ค่ามัดจำ Escrow:', style: TextStyle(color: AppColors.textSecondary)),
                    Text('${room.depositFeeETH} ETH (฿${room.depositFeeTHB.toInt()})', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('ประมาณการ Gas Fee:', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    Text('~0.0004 ETH', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ],
                ),
                const Divider(height: 20, color: AppColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('ยอดรวมชำระ:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(
                      '${totalETH.toStringAsFixed(4)} ETH',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.accent),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Wallet Account Info
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_rounded, size: 16, color: AppColors.blockchain),
              const SizedBox(width: 8),
              Text(
                'ชำระจาก Wallet: ${blockchain.shortWalletAddress}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onConfirm,
              icon: const Icon(Icons.lock_rounded),
              label: const Text('ยืนยันทำรายการและ Sign Transaction'),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
