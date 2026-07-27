import 'package:flutter/material.dart';

enum RoomCategory {
  all('ทั้งหมด', Icons.grid_view_rounded),
  math('คณิตศาสตร์', Icons.calculate_outlined),
  programming('โปรแกรมมิ่ง', Icons.code_rounded),
  english('ภาษาอังกฤษ', Icons.translate_rounded),
  science('วิทยาศาสตร์', Icons.science_outlined),
  music('ดนตรี & ศิลปะ', Icons.palette_outlined),
  other('อื่นๆ', Icons.more_horiz_rounded);

  final String label;
  final IconData icon;
  const RoomCategory(this.label, this.icon);
}

class TutoringRoom {
  final String id;
  final String title;
  final String category;
  final String tutorName;
  final String tutorAvatarUrl;
  final double tutorRating;
  final String dateString;
  final String timeString;
  final int currentSeats;
  final int maxSeats;
  final double depositFeeTHB;
  final double depositFeeETH; // Mock crypto value
  final String description;
  final List<String> topics;
  final String smartContractAddress;
  final bool isPrivate;
  final String? accessCode;
  bool isDepositPaid;
  String? paymentTxHash;
  DateTime? joinedAt;

  TutoringRoom({
    required this.id,
    required this.title,
    required this.category,
    required this.tutorName,
    required this.tutorAvatarUrl,
    required this.tutorRating,
    required this.dateString,
    required this.timeString,
    required this.currentSeats,
    required this.maxSeats,
    required this.depositFeeTHB,
    required this.depositFeeETH,
    required this.description,
    required this.topics,
    required this.smartContractAddress,
    this.isPrivate = false,
    this.accessCode,
    this.isDepositPaid = false,
    this.paymentTxHash,
    this.joinedAt,
  });

  static List<TutoringRoom> sampleRooms = [
    TutoringRoom(
      id: 'room-101',
      title: 'ติวเข้ม Flutter & Dart State Management (Bloc & Provider)',
      category: 'โปรแกรมมิ่ง',
      tutorName: 'พี่วิน (Senior Mobile Dev)',
      tutorAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
      tutorRating: 4.9,
      dateString: 'เสาร์ 2 สิงหาคม 2026',
      timeString: '13:00 - 16:00 น.',
      currentSeats: 4,
      maxSeats: 6,
      depositFeeTHB: 300,
      depositFeeETH: 0.005,
      description: 'เรียนรู้เทคนิคการทำ State Management ด้วย Flutter เหมาะสำหรับผู้ที่ต้องการอัพเกรดสกิลสร้างแอประดับมืออาชีพ พร้อมพาทำโครงงานจริง!',
      topics: ['Provider & Riverpod', 'Clean Architecture', 'Bloc Pattern', 'Mock API & Unit Test'],
      smartContractAddress: '0x71C7656EC7ab88b098defB751B7401B5f6d8976F',
      isPrivate: false,
    ),
    TutoringRoom(
      id: 'room-102',
      title: 'คณิตศาสตร์แคลคูลัส 2 สำหรับวิศวกรรมศาสตร์ & ไอที (กลุ่มปิด)',
      category: 'คณิตศาสตร์',
      tutorName: 'ดร.สมชาย (อาจารย์ประจำภาควิชา)',
      tutorAvatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      tutorRating: 4.8,
      dateString: 'อาทิตย์ 3 สิงหาคม 2026',
      timeString: '09:00 - 12:00 น.',
      currentSeats: 5,
      maxSeats: 8,
      depositFeeTHB: 250,
      depositFeeETH: 0.004,
      description: 'สรุปสูตรเด็ดลัด Integration, Partial Derivative และ Differential Equations พร้อมลุยโจทย์สอบกลางภาค',
      topics: ['Multiple Integrals', 'Vector Calculus', 'Differential Equations', 'ตะลุยโจทย์สอบ'],
      smartContractAddress: '0x89205A3A3b2A69De6Dbf7f01ED13B2108B2c43e7',
      isPrivate: true,
      accessCode: 'MATH99',
    ),
    TutoringRoom(
      id: 'room-103',
      title: 'IELTS Speaking & Writing Band 7.5+ Masterclass',
      category: 'ภาษาอังกฤษ',
      tutorName: 'Kru Sarah (Native Accent Expert)',
      tutorAvatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
      tutorRating: 5.0,
      dateString: 'อังคาร 5 สิงหาคม 2026',
      timeString: '18:00 - 20:00 น.',
      currentSeats: 2,
      maxSeats: 5,
      depositFeeTHB: 400,
      depositFeeETH: 0.007,
      description: 'ปรับสำเนียง เทคนิคการตอบ Part 2 & 3 และการเขียน Task 2 Essay โครงสร้างระดับสูงที่กรรมการตรวจข้อสอบชื่นชอบ',
      topics: ['Advanced Vocabulary', 'Collocations & Idioms', 'Task 2 Essay Templates', 'Mock Interview 1-on-1'],
      smartContractAddress: '0x35D2A540c4273E31fFf9F4A7eF5307b22F2624D0',
      isPrivate: false,
    ),
    TutoringRoom(
      id: 'room-104',
      title: 'Smart Contract & Solidity Development 101 (Private Workshop)',
      category: 'โปรแกรมมิ่ง',
      tutorName: 'พี่โบ้ท (Blockchain Lead)',
      tutorAvatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
      tutorRating: 4.95,
      dateString: 'พฤหัสบดี 7 สิงหาคม 2026',
      timeString: '19:00 - 21:30 น.',
      currentSeats: 3,
      maxSeats: 10,
      depositFeeTHB: 500,
      depositFeeETH: 0.008,
      description: 'ปูพื้นฐานการเขียน Smart Contract บน Ethereum, ERC-20, ERC-721 และระบบ Escrow Deposit สำหรับ Developer รุ่นใหม่',
      topics: ['Solidity Syntax', 'OpenZeppelin Contracts', 'Remix & Hardhat', 'Escrow System Implementation'],
      smartContractAddress: '0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266',
      isPrivate: true,
      accessCode: 'WEB388',
    ),
  ];
}
