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
        body: TabBarView(physics: NeverScrollableScrollPhysics(), children: [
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
          )
        ]),
        backgroundColor: const Color.fromARGB(255, 255, 136, 0),
        bottomNavigationBar: TabBar(
          tabs: [
            Tab(
              text: "บันทึกแคลอรี่",
            ),
            Tab(
              icon: Icon(Icons.camera),
            ),
            Tab(text: "สร้างเมนูอาหาร"),
          ],
          labelStyle: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
    );
  }
}
