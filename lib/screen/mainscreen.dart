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
              colors: [Color.fromARGB(255, 255, 255, 255), Color.fromARGB(255, 255, 255, 255)], // ไล่สีเข้มขึ้น
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                spreadRadius: 1,
                blurRadius: 10,
              ),
            ],
          ),
          child: TabBar(
            indicator: BoxDecoration(
              color: const Color.fromARGB(255, 124, 255, 121), // สีที่สว่างขึ้น
              borderRadius: BorderRadius.circular(20), // ขอบโค้งมน
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 6,
                  offset: const Offset(0, 3), // เงาเลื่อนลง
                ),
              ],
            ),
            unselectedLabelColor: Colors.grey[500],
            labelColor: Colors.white,
            labelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold, // ตัวหนามากขึ้น
            ),
            tabs: [
              SizedBox(
                width: MediaQuery.of(context).size.width / 3.2,
                child: const Tab(
                  icon: Icon(Icons.note_add, size: 30),
                  text: "บันทึกแคลอรี่",
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 3.2,
                child: const Tab(
                  icon: Icon(Icons.camera_alt, size: 30),
                  text: "สแกน",
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 3.2,
                child: const Tab(
                  icon: Icon(Icons.restaurant_menu, size: 30),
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
