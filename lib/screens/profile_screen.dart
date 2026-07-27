import 'package:flutter/material.dart';
import '../models/tutoring_room.dart';
import '../models/user_profile.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wallet_modal.dart';
import 'room_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  final UserProfile? userProfile;
  final bool isSelf;

  const ProfileScreen({
    super.key,
    this.userProfile,
    this.isSelf = false,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AppState _appState = AppState();

  String _formatDateString(DateTime dt) {
    final months = ['ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.', 'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year + 543}';
  }

  @override
  Widget build(BuildContext context) {
    // Determine profile to display
    final profile = widget.isSelf
        ? _appState.myProfile
        : (widget.userProfile ?? _appState.myProfile);

    final bool isMyOwnProfile = widget.isSelf || profile.id == _appState.myProfile.id;
    final wallet = _appState.blockchainService;

    // Get rooms opened by this tutor if it's a public/tutor profile
    final List<TutoringRoom> tutorRooms = _appState.getRoomsByTutor(profile.name);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isMyOwnProfile ? 'โปรไฟล์ของฉัน' : 'โปรไฟล์ผู้สอน'),
        actions: [
          if (isMyOwnProfile)
            IconButton(
              icon: const Icon(Icons.edit_note_rounded),
              onPressed: () {
                _appState.showToast('เปิดโหมดแก้ไขข้อมูลโปรไฟล์');
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Header Profile Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              decoration: const BoxDecoration(
                color: AppColors.surfaceWarm,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 46,
                        backgroundColor: AppColors.nudeMedium,
                        backgroundImage: NetworkImage(profile.avatarUrl),
                      ),
                      if (profile.isTutor)
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.verified_rounded, size: 16, color: Colors.white),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    profile.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.school_rounded, size: 16, color: AppColors.accent),
                      const SizedBox(width: 6),
                      Text(
                        profile.institution,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${profile.age} ปี)',
                        style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Member Since Tag (วันที่เปิดใช้แอปครั้งแรก)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.nudeLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          'สมัครใช้งานครั้งแรกเมื่อ: ${_formatDateString(profile.memberSince)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Profile Body Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section 1: Who I Am (แนะนำตัว / Bio)
                  const Text('เกี่ยวกับเรา / แนะนำตัว', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: const [AppColors.softShadow],
                    ),
                    child: Text(
                      profile.bio,
                      style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section 2: Preferred Learning Mode (อยากเรียนแบบไหน ออนไลน์/ออนไซต์)
                  const Text('รูปแบบการเรียนที่ต้องการ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.laptop_chromebook_rounded, color: AppColors.accent, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('โหมดการติวที่ชอบ:', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                              Text(
                                profile.learningPreference,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accent),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section 3: Interests & Preferred Topics (สิ่งที่ชอบหรือสนใจ)
                  const Text('สิ่งที่ชอบ & สนใจติว', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: profile.interests.map((interest) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWarm,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_border_rounded, size: 14, color: AppColors.accent),
                            const SizedBox(width: 6),
                            Text(
                              interest,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Section 4: If viewing Tutor profile -> List of Rooms Opened by Tutor (ห้องที่เปิดติว)
                  if (!isMyOwnProfile || profile.isTutor) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'ห้องที่กำลังเปิดติวอยู่',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.nudeLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${tutorRooms.length} ห้อง',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (tutorRooms.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Center(
                          child: Text('ผู้สอนท่านนี้ยังไม่มีห้องติวที่กำลังเปิดรับสมัคร', style: TextStyle(color: AppColors.textMuted)),
                        ),
                      )
                    else
                      Column(
                        children: tutorRooms.map((room) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                              boxShadow: const [AppColors.softShadow],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              title: Text(
                                room.title,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    Text(room.dateString, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                                    const Spacer(),
                                    Text(
                                      '฿${room.depositFeeTHB.toInt()}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMuted),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => RoomDetailScreen(roomId: room.id),
                                  ),
                                );
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 24),
                  ],

                  // Section 5: Web3 Wallet Integration Card (If self profile)
                  if (isMyOwnProfile) ...[
                    const Text('กระเป๋าเงิน & Web3 Wallet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.blockchainLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.blockchain.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.blockchain, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  wallet.isConnected ? wallet.shortWalletAddress : 'ยังไม่ได้เชื่อมต่อ Wallet',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                Text(
                                  wallet.isConnected ? 'ยอดเงิน: ${wallet.balanceETH} ETH' : 'เชื่อมต่อกระเป๋าเพื่อมัดจำด้วย Smart Contract',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => WalletModal.show(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            child: Text(wallet.isConnected ? 'จัดการ' : 'เชื่อมต่อ', style: const TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
