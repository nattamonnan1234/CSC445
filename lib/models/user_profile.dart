class UserProfile {
  final String id;
  final String name;
  final int age;
  final String institution; // มหาวิทยาลัย หรือ โรงเรียน
  final String bio;
  final List<String> interests; // ความสนใจ
  final String learningPreference; // 'ออนไลน์', 'ออนไซต์', 'ทั้งออนไลน์ & ออนไซต์'
  final DateTime memberSince; // วันที่เปิดใช้แอปครั้งแรก
  final String avatarUrl;
  final bool isTutor;
  final double? rating;

  UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.institution,
    required this.bio,
    required this.interests,
    required this.learningPreference,
    required this.memberSince,
    required this.avatarUrl,
    this.isTutor = false,
    this.rating,
  });

  // Current Logged-in User Profile
  static UserProfile currentUser = UserProfile(
    id: 'user-001',
    name: 'ณัฐนันท์ พัฒนาเดช (คุณผู้ใช้)',
    age: 21,
    institution: 'จุฬาลงกรณ์มหาวิทยาลัย (คณะวิศวกรรมศาสตร์)',
    bio: 'ชื่นชอบการพัฒนา Mobile App ด้วย Flutter และต้องการศึกษาต่อด้าน Web3 Smart Contract Escrow',
    interests: ['โปรแกรมมิ่ง', 'Flutter & Dart', 'Web3 & Solidity', 'ภาษาอังกฤษ'],
    learningPreference: 'ทั้งออนไลน์ & ออนไซต์',
    memberSince: DateTime(2026, 7, 28), // 28 กรกฎาคม 2026
    avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
    isTutor: false,
  );

  // Sample Tutor Profiles
  static List<UserProfile> sampleTutors = [
    UserProfile(
      id: 'tutor-win',
      name: 'พี่วิน (Senior Mobile Dev)',
      age: 27,
      institution: 'มหาวิทยาลัยเทคโนโลยีพระจอมเกล้าธนบุรี',
      bio: 'ประสบการณ์พัฒนาแอป Flutter กว่า 5 ปี อดีต Lead Developer บริษัท Tech Startup สเปคงานระดับ Enterprise',
      interests: ['Flutter', 'Clean Architecture', 'Bloc', 'State Management'],
      learningPreference: 'ทั้งออนไลน์ & ออนไซต์',
      memberSince: DateTime(2025, 1, 15),
      avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
      isTutor: true,
      rating: 4.9,
    ),
    UserProfile(
      id: 'tutor-somchai',
      name: 'ดร.สมชาย (อาจารย์ประจำภาควิชา)',
      age: 42,
      institution: 'มหาวิทยาลัยธรรมศาสตร์',
      bio: 'อาจารย์ประจำภาควิชาวิศวกรรมศาสตร์ เชี่ยวชาญการสอนคณิตศาสตร์ประยุกต์และแคลคูลัสสำหรับนักศึกษาไอที',
      interests: ['คณิตศาสตร์', 'Calculus', 'Differential Equations'],
      learningPreference: 'ออนไซต์เป็นหลัก',
      memberSince: DateTime(2024, 8, 10),
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      isTutor: true,
      rating: 4.8,
    ),
    UserProfile(
      id: 'tutor-sarah',
      name: 'Kru Sarah (Native Accent Expert)',
      age: 30,
      institution: 'Chulalongkorn University Alumna',
      bio: 'อดีตผู้คุมสอบและติวเตอร์ IELTS Band 8.5+ ประสบการณ์สอนภาษาอังกฤษเพื่อการสื่อสารและวิชาการกว่า 7 ปี',
      interests: ['ภาษาอังกฤษ', 'IELTS Speaking', 'Writing Task 2'],
      learningPreference: 'ออนไลน์',
      memberSince: DateTime(2025, 3, 1),
      avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
      isTutor: true,
      rating: 5.0,
    ),
    UserProfile(
      id: 'tutor-boat',
      name: 'พี่โบ้ท (Blockchain Lead)',
      age: 29,
      institution: 'มหาวิทยาลัยเกษตรศาสตร์',
      bio: 'Blockchain Architect ผู้ออกแบบระบบ Smart Contract และ Decentralized Application บน Ethereum',
      interests: ['Solidity', 'Ethereum', 'Smart Contract Escrow'],
      learningPreference: 'ทั้งออนไลน์ & ออนไซต์',
      memberSince: DateTime(2025, 5, 20),
      avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
      isTutor: true,
      rating: 4.95,
    ),
  ];
}
