import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

/// ============================================================================
/// BLOCKCHAIN SERVICE (MOCK LAYER)
/// ============================================================================
/// หมายเหตุสำหรับ Developer คนที่ 3 (Blockchain / Web3 Engineer):
/// Class นี้จัดทำไว้เป็น Hook และ Interface สำหรับเชื่อมต่อ Web3 / Smart Contract
/// ท่านสามารถนำแพ็กเกจเช่น `web3dart`, `walletconnect_flutter_v2` หรือ ethers.js
/// มาเสียบเข้าแทนที่การทำงานของ Mock Future ภายในฟังก์ชันต่างๆ ดังต่อไปนี้ได้เลย
/// ============================================================================

class BlockchainMockService extends ChangeNotifier {
  static final BlockchainMockService _instance = BlockchainMockService._internal();
  factory BlockchainMockService() => _instance;
  BlockchainMockService._internal();

  // State Variables
  bool _isConnected = false;
  String? _walletAddress;
  double _balanceETH = 1.45;
  String _networkName = 'Sepolia Testnet (Ethereum)';
  
  // Getters
  bool get isConnected => _isConnected;
  String? get walletAddress => _walletAddress;
  String get shortWalletAddress {
    if (_walletAddress == null || _walletAddress!.length < 10) return 'Not Connected';
    return '${_walletAddress!.substring(0, 6)}...${_walletAddress!.substring(_walletAddress!.length - 4)}';
  }
  double get balanceETH => _balanceETH;
  String get networkName => _networkName;

  // List of mock transaction records
  final List<Map<String, dynamic>> _transactionHistory = [];
  List<Map<String, dynamic>> get transactionHistory => List.unmodifiable(_transactionHistory);

  /// --------------------------------------------------------------------------
  /// HOOK 1: Connect Web3 Wallet (MetaMask / Phantom / WalletConnect)
  /// --------------------------------------------------------------------------
  /// [DEV #3 HOOK]: แทนที่โค้ดในฟังก์ชันนี้ด้วยการเรียก WalletConnect / Web3Modal SDK
  Future<bool> mockConnectWallet() async {
    debugPrint('[BlockchainMockService] Connecting Wallet...');
    
    // จำลอง Delay การเชื่อมต่อ 1.2 วินาที
    await Future.delayed(const Duration(milliseconds: 1200));

    _isConnected = true;
    _walletAddress = '0x71C7656EC7ab88b098defB751B7401B5f6d8976F';
    _balanceETH = 1.45;
    
    notifyListeners();
    debugPrint('[BlockchainMockService] Connected to $_walletAddress');
    return true;
  }

  /// --------------------------------------------------------------------------
  /// HOOK 2: Disconnect Web3 Wallet
  /// --------------------------------------------------------------------------
  Future<void> mockDisconnectWallet() async {
    await Future.delayed(const Duration(milliseconds: 400));
    _isConnected = false;
    _walletAddress = null;
    notifyListeners();
  }

  /// --------------------------------------------------------------------------
  /// HOOK 3: Pay Deposit via Smart Contract Escrow (จ่ายเงินมัดจำ)
  /// --------------------------------------------------------------------------
  /// [DEV #3 HOOK]: แทนที่โค้ดส่วนนี้ด้วยการเรียก Smart Contract Method:
  /// e.g. `ethClient.sendTransaction(credentials, Transaction.callContract(...))`
  Future<String> mockPayDeposit({
    required String roomId,
    required String roomTitle,
    required double depositAmountETH,
    required String smartContractAddress,
  }) async {
    debugPrint('[BlockchainMockService] Executing Deposit Escrow for Room: $roomId');
    
    if (!_isConnected) {
      throw Exception('กรุณาเชื่อมต่อ Web3 Wallet ก่อนทำรายการชำระเงินมัดจำ');
    }

    if (_balanceETH < depositAmountETH) {
      throw Exception('ยอดเงินใน Wallet ไม่เพียงพอ (ต้องการ $depositAmountETH ETH)');
    }

    // จำลองกระบวนการ Sign Transaction & Mining Block (2.0 วินาที)
    await Future.delayed(const Duration(milliseconds: 2000));

    // หักยอดเงินในกระเป๋าจำลอง
    _balanceETH -= depositAmountETH;

    // สุ่ม Transaction Hash (0x...)
    final String txHash = _generateMockTxHash();

    // บันทึกประวัติ Transaction
    _transactionHistory.insert(0, {
      'txHash': txHash,
      'type': 'DEPOSIT_ESCROW',
      'roomId': roomId,
      'roomTitle': roomTitle,
      'amountETH': depositAmountETH,
      'contractAddress': smartContractAddress,
      'timestamp': DateTime.now().toIso8601String(),
      'status': 'CONFIRMED',
    });

    notifyListeners();
    debugPrint('[BlockchainMockService] Tx Confirmed: $txHash');
    return txHash;
  }

  /// --------------------------------------------------------------------------
  /// HOOK 4: Create Tutoring Room on Blockchain Smart Contract
  /// --------------------------------------------------------------------------
  /// [DEV #3 HOOK]: แทนที่ด้วยการส่ง Transaction ไปยัง Factory Contract เพื่อ Deploy Room Escrow
  Future<Map<String, String>> mockCreateRoomOnChain({
    required String title,
    required String category,
    required double depositFeeETH,
    required int maxSeats,
  }) async {
    debugPrint('[BlockchainMockService] Creating Tutoring Room on Chain...');

    if (!_isConnected) {
      throw Exception('กรุณาเชื่อมต่อ Wallet ก่อนสร้างห้องติวบน Blockchain');
    }

    // จำลอง Delay ในการ Broadcast Transaction 1.8 วินาที
    await Future.delayed(const Duration(milliseconds: 1800));

    final String mockContractAddress = _generateMockAddress();
    final String txHash = _generateMockTxHash();

    notifyListeners();
    return {
      'contractAddress': mockContractAddress,
      'txHash': txHash,
    };
  }

  /// --------------------------------------------------------------------------
  /// HOOK 5: Verify On-Chain Smart Contract Status
  /// --------------------------------------------------------------------------
  /// [DEV #3 HOOK]: แทนที่ด้วยการทำ read-only eth_call ตรวจสอบยอด Escrow คงเหลือใน Contract
  Future<bool> mockVerifySmartContract(String contractAddress) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return true; // Return valid escrow state
  }

  // Helper Methods
  String _generateMockTxHash() {
    final rand = Random();
    final chars = '0123456789abcdef';
    final buf = StringBuffer('0x');
    for (int i = 0; i < 64; i++) {
      buf.write(chars[rand.nextInt(chars.length)]);
    }
    return buf.toString();
  }

  String _generateMockAddress() {
    final rand = Random();
    final chars = '0123456789abcdefABCDEF';
    final buf = StringBuffer('0x');
    for (int i = 0; i < 40; i++) {
      buf.write(chars[rand.nextInt(chars.length)]);
    }
    return buf.toString();
  }
}
