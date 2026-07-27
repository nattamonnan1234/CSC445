import 'dart:math';
import 'package:flutter/material.dart';
import '../models/tutoring_room.dart';
import '../providers/app_state.dart';
import '../services/blockchain_mock_service.dart';
import '../theme/app_theme.dart';
import '../widgets/wallet_modal.dart';

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final AppState _appState = AppState();
  final BlockchainMockService _blockchain = BlockchainMockService();

  // Form Controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _tutorNameController = TextEditingController(text: 'พี่โปรมิว (Dev Expert)');
  final TextEditingController _customCategoryController = TextEditingController();
  final TextEditingController _accessCodeController = TextEditingController();
  final TextEditingController _depositTHBController = TextEditingController(text: '300');
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _topicInputController = TextEditingController();

  // Selected Date & Time State
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 5));
  TimeOfDay _selectedStartTime = const TimeOfDay(hour: 13, minute: 0);
  TimeOfDay _selectedEndTime = const TimeOfDay(hour: 16, minute: 0);

  // Privacy State
  bool _isPrivateRoom = false;

  // Category State
  RoomCategory _selectedCategory = RoomCategory.programming;

  int _maxSeats = 6;
  bool _enableSmartContractEscrow = true;
  bool _enableAutoRefund = true;
  bool _isSubmitting = false;

  final List<String> _topics = ['พื้นฐาน Dart', 'Flutter Widget', 'Web3 Integration'];

  @override
  void initState() {
    super.initState();
    _generateAccessCode();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tutorNameController.dispose();
    _customCategoryController.dispose();
    _accessCodeController.dispose();
    _depositTHBController.dispose();
    _descriptionController.dispose();
    _topicInputController.dispose();
    super.dispose();
  }

  void _generateAccessCode() {
    final rand = Random();
    final code = 'ROOM-${rand.nextInt(9000) + 1000}';
    _accessCodeController.text = code;
  }

  // Interactive Date Picker
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.accent,
              onPrimary: AppColors.textLight,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // Interactive Time Picker
  Future<void> _pickTimeRange() async {
    final start = await showTimePicker(
      context: context,
      initialTime: _selectedStartTime,
      helpText: 'เลือกเวลาเริ่มเรียน',
    );
    if (start != null && mounted) {
      final end = await showTimePicker(
        context: context,
        initialTime: _selectedEndTime,
        helpText: 'เลือกเวลาสิ้นสุดเรียน',
      );
      if (end != null) {
        setState(() {
          _selectedStartTime = start;
          _selectedEndTime = end;
        });
      }
    }
  }

  String _formatDateString(DateTime dt) {
    final days = ['อาทิตย์', 'จันทร์', 'อังคาร', 'พุธ', 'พฤหัสบดี', 'ศุกร์', 'เสาร์'];
    final months = ['ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.', 'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.'];
    return '${days[dt.weekday % 7]} ${dt.day} ${months[dt.month - 1]} ${dt.year + 543}';
  }

  String _formatTimeString(TimeOfDay start, TimeOfDay end) {
    final sH = start.hour.toString().padLeft(2, '0');
    final sM = start.minute.toString().padLeft(2, '0');
    final eH = end.hour.toString().padLeft(2, '0');
    final eM = end.minute.toString().padLeft(2, '0');
    return '$sH:$sM - $eH:$eM น.';
  }

  void _addTopic() {
    if (_topicInputController.text.trim().isNotEmpty) {
      setState(() {
        _topics.add(_topicInputController.text.trim());
        _topicInputController.clear();
      });
    }
  }

  void _removeTopic(int index) {
    setState(() {
      _topics.removeAt(index);
    });
  }

  /// Submit Form & Deploy Mock Smart Contract On-Chain
  Future<void> _handleCreateRoom() async {
    if (!_formKey.currentState!.validate()) return;

    // Check custom category input if "อื่นๆ" selected
    String finalCategoryName = _selectedCategory.label;
    if (_selectedCategory == RoomCategory.other) {
      if (_customCategoryController.text.trim().isEmpty) {
        _appState.showToast('กรุณาระบุชื่อหมวดหมู่อื่นๆ', isError: true);
        return;
      }
      finalCategoryName = _customCategoryController.text.trim();
      // Memory store custom category
      _appState.addCustomCategory(finalCategoryName);
    }

    if (!_blockchain.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาเชื่อมต่อ Web3 Wallet ก่อนสร้างห้องติว'),
          backgroundColor: AppColors.accent,
        ),
      );
      WalletModal.show(context);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final double depositTHB = double.tryParse(_depositTHBController.text) ?? 300;
      final double depositETH = double.parse((depositTHB / 60000).toStringAsFixed(4));

      // Call Mock Blockchain Hook for Developer #3
      final result = await _blockchain.mockCreateRoomOnChain(
        title: _titleController.text.trim(),
        category: finalCategoryName,
        depositFeeETH: depositETH,
        maxSeats: _maxSeats,
      );

      final String contractAddress = result['contractAddress'] ?? '0x71C7...976F';

      // Create new Room instance
      final newRoom = TutoringRoom(
        id: 'room-${DateTime.now().millisecondsSinceEpoch}',
        title: _titleController.text.trim(),
        category: finalCategoryName,
        tutorName: _tutorNameController.text.trim(),
        tutorAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
        tutorRating: 5.0,
        dateString: _formatDateString(_selectedDate),
        timeString: _formatTimeString(_selectedStartTime, _selectedEndTime),
        currentSeats: 1,
        maxSeats: _maxSeats,
        depositFeeTHB: depositTHB,
        depositFeeETH: depositETH,
        description: _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : 'ห้องติวคุณภาพ เน้นลงมือทำจริง พร้อมโค้ดตัวอย่างและการดูแลอย่างเป็นกันเอง',
        topics: _topics.isNotEmpty ? List.from(_topics) : ['เนื้อหาบทเรียนหลัก'],
        smartContractAddress: contractAddress,
        isPrivate: _isPrivateRoom,
        accessCode: _isPrivateRoom ? _accessCodeController.text.trim() : null,
      );

      // Add to global state
      _appState.addNewRoom(newRoom);

      if (mounted) {
        setState(() => _isSubmitting = false);
        _showSuccessDialog(newRoom, contractAddress, result['txHash'] ?? '');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        _appState.showToast('เกิดข้อผิดพลาด: ${e.toString()}', isError: true);
      }
    }
  }

  void _showSuccessDialog(TutoringRoom room, String contractAddress, String txHash) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Column(
          children: const [
            Icon(Icons.check_circle_rounded, color: AppColors.success, size: 54),
            SizedBox(height: 12),
            Text(
              'สร้างห้องติวสำเร็จ!',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ห้องติว "${room.title}" ถูกบันทึกลงระบบเรียบร้อยแล้ว'),
            if (room.isPrivate) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_rounded, color: AppColors.accent, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'รหัสเข้าร่วมห้อง: ${room.accessCode}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceWarm,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Smart Contract Escrow:', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  Text(contractAddress, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Back to dashboard
            },
            child: const Text('กลับสู่หน้าหลัก'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customCategoryHistory = _appState.customCategories;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('สร้างห้องติวใหม่'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Public / Private Room Switch Segment
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _isPrivateRoom = false),
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !_isPrivateRoom ? AppColors.accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.public_rounded,
                                size: 18,
                                color: !_isPrivateRoom ? AppColors.textLight : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'ห้องสาธารณะ',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: !_isPrivateRoom ? AppColors.textLight : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _isPrivateRoom = true),
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _isPrivateRoom ? AppColors.accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.lock_rounded,
                                size: 18,
                                color: _isPrivateRoom ? AppColors.textLight : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'ห้องส่วนตัว',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _isPrivateRoom ? AppColors.textLight : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // If Private Room: Passcode Field
              if (_isPrivateRoom) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.key_rounded, color: AppColors.accent, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'รหัสเข้าร่วมห้องส่วนตัว (Passcode)',
                            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _accessCodeController,
                              style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, fontFamily: 'monospace'),
                              decoration: const InputDecoration(
                                hintText: 'เช่น ROOM-8921',
                              ),
                              validator: (val) {
                                if (_isPrivateRoom && (val == null || val.trim().isEmpty)) {
                                  return 'กรุณาระบุรหัสเข้าร่วม';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: _generateAccessCode,
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: const Text('สุ่มรหัส'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Title Field
              const Text('หัวข้อห้องติว *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'เช่น ติวเข้ม Flutter & Dart Web3 Integration',
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'กรุณากรอกหัวข้อห้องติว' : null,
              ),
              const SizedBox(height: 20),

              // Category Selector (Including "อื่นๆ")
              const Text('หมวดหมู่วิชา *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              DropdownButtonFormField<RoomCategory>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                items: RoomCategory.values
                    .where((c) => c != RoomCategory.all)
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Row(
                            children: [
                              Icon(cat.icon, size: 18, color: AppColors.accent),
                              const SizedBox(width: 10),
                              Text(cat.label),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 12),

              // If "อื่นๆ" is selected: Custom Category Text Field & Memory Suggestions
              if (_selectedCategory == RoomCategory.other) ...[
                TextFormField(
                  controller: _customCategoryController,
                  decoration: const InputDecoration(
                    hintText: 'ระบุหมวดหมู่วิชาอื่นๆ เช่น ภาษาญี่ปุ่น, UX/UI...',
                    prefixIcon: Icon(Icons.edit_note_rounded, color: AppColors.accent),
                  ),
                ),
                const SizedBox(height: 10),
                if (customCategoryHistory.isNotEmpty) ...[
                  const Text(
                    'หมวดหมู่อื่นๆ ที่เคยมีบันทึกในระบบ (กดเพื่อเลือก):',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: customCategoryHistory.map((catName) {
                      return ChoiceChip(
                        label: Text(catName),
                        selected: _customCategoryController.text == catName,
                        onSelected: (_) {
                          setState(() {
                            _customCategoryController.text = catName;
                          });
                        },
                        selectedColor: AppColors.accentLight,
                        backgroundColor: AppColors.surfaceWarm,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: _customCategoryController.text == catName ? AppColors.accent : AppColors.textPrimary,
                          fontWeight: _customCategoryController.text == catName ? FontWeight.bold : FontWeight.normal,
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 20),
              ],

              // Tutor Name Field
              const Text('ชื่อผู้ติว / ผู้สอน *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _tutorNameController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person_outline_rounded, color: AppColors.textMuted),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'กรุณากรอกชื่อผู้ติว' : null,
              ),
              const SizedBox(height: 20),

              // Interactive Date & Time Picker Buttons
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('วันที่สอน (กดเลือก) *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWarm,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_month_rounded, size: 18, color: AppColors.accent),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _formatDateString(_selectedDate),
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('เวลาสอน (กดเลือก) *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _pickTimeRange,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWarm,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time_filled_rounded, size: 18, color: AppColors.accent),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _formatTimeString(_selectedStartTime, _selectedEndTime),
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Seats Capacity Slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('จำนวนรับผู้เรียนสูงสุด', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(
                    '$_maxSeats คน',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
                  ),
                ],
              ),
              Slider(
                value: _maxSeats.toDouble(),
                min: 2,
                max: 30,
                divisions: 28,
                activeColor: AppColors.accent,
                inactiveColor: AppColors.nudeMedium,
                onChanged: (val) => setState(() => _maxSeats = val.toInt()),
              ),
              const SizedBox(height: 16),

              // Deposit Fee Input (THB & ETH equivalent)
              const Text('ค่ามัดจำประกันสิทธิ์ (บาท) *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _depositTHBController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.payments_outlined, color: AppColors.textMuted),
                  suffixText: 'บาท',
                ),
                validator: (val) => val == null || double.tryParse(val) == null ? 'กรุณากรอกจำนวนเงินมัดจำ' : null,
              ),
              const SizedBox(height: 20),

              // Topic Tags Section
              const Text('หัวข้อบทเรียนย่อย (Topics)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _topicInputController,
                      decoration: const InputDecoration(
                        hintText: 'พิมพ์หัวข้อแล้วกดเพิ่ม',
                      ),
                      onSubmitted: (_) => _addTopic(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _addTopic,
                    style: IconButton.styleFrom(backgroundColor: AppColors.accent),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: _topics.asMap().entries.map((entry) {
                  return Chip(
                    label: Text(entry.value),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => _removeTopic(entry.key),
                    backgroundColor: AppColors.nudeLight,
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Description
              const Text('รายละเอียดเพิ่มเติม', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'อธิบายสิ่งที่ผู้เรียนจะได้รับ สิ่งที่ต้องเตรียมมา...',
                ),
              ),
              const SizedBox(height: 24),

              // Blockchain Options Card
              Container(
                padding: const EdgeInsets.all(16),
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
                        Icon(Icons.token_rounded, color: AppColors.blockchain),
                        SizedBox(width: 8),
                        Text(
                          'การตั้งค่า Smart Contract Escrow',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      value: _enableSmartContractEscrow,
                      activeThumbColor: AppColors.blockchain,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('เปิดใช้งาน Smart Contract Escrow', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('ผู้เรียนต้องชำระมัดจำผ่าน Web3 Wallet เพื่อถือครองสิทธิ์', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      onChanged: (val) => setState(() => _enableSmartContractEscrow = val),
                    ),
                    SwitchListTile(
                      value: _enableAutoRefund,
                      activeThumbColor: AppColors.blockchain,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('คืนเงินมัดจำอัตโนมัติ (Auto-Refund)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('หากผู้สอนยกเลิกคลาส Smart Contract จะคืนเงินทันที 100%', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      onChanged: (val) => setState(() => _enableAutoRefund = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _handleCreateRoom,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textLight),
                        )
                      : const Icon(Icons.cloud_upload_rounded),
                  label: Text(_isSubmitting ? 'กำลังสร้างห้องบน Blockchain...' : 'ยืนยันสร้างห้องติว'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
