import 'package:cal_counting/provider/foodcal_provider.dart';
import 'package:cal_counting/screen/home.dart'; // นำเข้าไฟล์ที่มีหน้าจอ Home
import 'package:flutter/material.dart'; // นำเข้าแพ็คเกจ Flutter สำหรับการสร้าง UI
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp()); // ฟังก์ชัน main เป็นจุดเริ่มต้นของแอป เรียกใช้ MyApp
}

class MyApp extends StatelessWidget {
  const MyApp({super.key}); // คอนสตรัคเตอร์ที่ใช้สร้าง MyApp

  // สร้าง widget หลักของแอปพลิเคชัน
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FoodcalProvider()),
      ],
      child: MaterialApp(
        // home: HomeScreen(),   // คอมเม้นต์การเรียกหน้าจอ HomeScreen เดิม
        home:
            HomeScreen(), // กำหนดให้ HomeScreen เป็นหน้าหลักของแอปเมื่อเปิดใช้งาน
      ),
    );
  }
}
