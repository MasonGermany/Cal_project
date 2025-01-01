import 'package:cal_counting/screen/login.dart'; // นำเข้า LoginScreen เพื่อใช้ในการนำผู้ใช้ไปที่หน้าเข้าสู่ระบบ
import 'package:flutter/material.dart'; // นำเข้า Flutter UI framework
import 'package:cal_counting/screen/register.dart'; // นำเข้า RegisterScreen เพื่อใช้ในการนำผู้ใช้ไปที่หน้าสมัครสมาชิก

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // กดเกดเกดเกดนเกดเกด
          Image.network(
            "https://img.freepik.com/free-vector/neon-purple-curve-frame-template-vector_53876-165866.jpg",
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          // กลุ่มโลโก้และข้อความ
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 300), // ปรับระยะห่างด้านบน
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // โลโก้
                  Image.network(
                    'https://www.popticles.com/wp-content/uploads/2023/12/Starbucks_Corporation_Logo_2011-1011x1024.png', // เปลี่ยนเป็น URL โลโก้ของคุณ
                    height: 100, // ปรับขนาดโลโก้
                  ),
                  const SizedBox(height: 5), // ระยะห่างระหว่างโลโก้และข้อความ
                  // ข้อความกลางหน้าจอ
                  const Text(
                    "Be good to yourself", // ข้อความกลางหน้าจอ
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          blurRadius: 10.0,
                          color: Colors.black45,
                          offset: Offset(3, 3),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          // ปุ่มด้านล่าง
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 0, 30, 50), // ระยะขอบด้านล่าง
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // ปุ่ม Sign Up
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.7), // ทำให้ปุ่มโปร่งใส 20%
                      foregroundColor: const Color.fromARGB(255, 0, 0, 0), // สีตัวอักษร
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15), // เพิ่มระยะห่างในปุ่ม
                    ),
                    child: const Text(
                      "สร้างบัญชี",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 10), // ระยะห่างระหว่างปุ่ม
                // ปุ่ม Sign In
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()), // เปลี่ยนเป็น LoginScreen
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.7), // ทำให้ปุ่มโปร่งใส 20%
                      foregroundColor: const Color.fromARGB(255, 0, 0, 0), // สีตัวอักษร
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15), // เพิ่มระยะห่างในปุ่ม
                    ),
                    child: const Text(
                      "เข้าสู่ระบบ",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
