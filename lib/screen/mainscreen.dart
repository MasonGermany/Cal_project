import 'package:cal_counting/screen/buildmenu.dart';
import 'package:cal_counting/screen/scanscreen.dart';
import 'package:cal_counting/screen/welcome.dart';
import 'package:flutter/material.dart';

class Mainscreen extends StatefulWidget {
  final String userEmail;
  const Mainscreen({super.key, required this.userEmail});

  @override
  State<Mainscreen> createState() => _MainscreenState();
}

class _MainscreenState extends State<Mainscreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFF101820), // พื้นหลังสีเข้ม
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          children: [
            WelcomeScreen(userEmail: widget.userEmail),
            Scanscreen(
              userEmail: widget.userEmail,
            ),
            Buildmenu(
              userEmail: widget.userEmail,
              Ingname: '',
              Ingcalorie: 0,
              Ingprotien: 0,
              Ingcarb: 0,
              Ingfat: 0,
            ),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.only(top: 8, bottom: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E1E1E), Color(0xFF3A3A3A)], // ไล่สีพื้นหลัง
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                spreadRadius: 1,
                blurRadius: 8,
              ),
            ],
          ),
          child: TabBar(
            indicator: BoxDecoration(
              color: const Color(0xFF0A8043), // สีพื้นหลังของ indicator
              borderRadius: BorderRadius.circular(10), // ขอบโค้งมน
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 6,
                  offset: const Offset(0, 2), // เงาเลื่อนลง
                ),
              ],
            ),
            unselectedLabelColor: Colors.grey[400],
            labelColor: Colors.white,
            labelStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            tabs: [
              SizedBox(
                width: MediaQuery.of(context).size.width / 3.5,
                child: const Tab(
                  icon: Icon(Icons.note_add, size: 26),
                  text: "บันทึกแคลอรี่",
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 3.5,
                child: const Tab(
                  icon: Icon(Icons.camera_alt, size: 26),
                  text: "สแกน",
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 3.5,
                child: const Tab(
                  icon: Icon(Icons.restaurant_menu, size: 26),
                  text: "สร้างเมนู",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
