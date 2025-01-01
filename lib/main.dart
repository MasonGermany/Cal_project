import 'package:cal_counting/provider/foodcal_provider.dart';
import 'package:cal_counting/screen/home.dart'; // นำเข้าไฟล์ที่มีหน้าจอ Home
import 'package:flutter/material.dart'; // นำเข้าแพ็คเกจ Flutter สำหรับการสร้าง UI
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp()); // เริ่มต้นแอปพลิเคชัน
}

class MyApp extends StatelessWidget {
  const MyApp({super.key}); // คอนสตรัคเตอร์ที่ใช้สร้าง MyApp

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // ใช้ MultiProvider สำหรับการจัดการหลายๆ Provider
      providers: [
        ChangeNotifierProvider(create: (_) => FoodcalProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false, // ปิดการแสดง debug banner
        title: 'Cal Counting App', // ตั้งชื่อแอป
        theme: ThemeData(
          primarySwatch: Colors.blue, // กำหนดสีหลักของแอป
          visualDensity: VisualDensity.adaptivePlatformDensity, // ปรับความหนาของ UI
        ),
        home: const HomeScreen(), // กำหนดหน้าหลักของแอป
      ),
    );
  }
}
