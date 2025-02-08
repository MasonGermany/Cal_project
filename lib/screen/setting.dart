import 'package:cal_counting/newusequestionscreen/gender.dart';
import 'package:cal_counting/screen/changedata.dart';
import 'package:cal_counting/screen/home.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingScreen extends StatefulWidget {
  final String userEmail;
  const SettingScreen({super.key, required this.userEmail});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "ตั้งค่าแอป",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 184, 245, 225),
        elevation: 4,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 255, 255, 255),
              Color.fromARGB(255, 184, 245, 225)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSettingButton(
                  icon: Icons.edit,
                  text: "แก้ไขข้อมูล",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            Changedata(userEmail: widget.userEmail),
                      ),
                    );
                  },
                ),
                _buildSettingButton(
                  icon: Icons.calculate,
                  text: "คำนวนอีกครั้ง",
                  onTap: () async {
                    final collection = FirebaseFirestore.instance.collection(
                        "Userdata"); // แทนที่ด้วยชื่อ collection จริงของคุณ

                    // ค้นหาเอกสารที่มี email ตรงกัน
                    var querySnapshot = await collection
                        .where("email", isEqualTo: widget.userEmail)
                        .get();

                    // ใช้ batch เพื่อลบเอกสารทั้งหมดในครั้งเดียว
                    WriteBatch batch = FirebaseFirestore.instance.batch();
                    for (var doc in querySnapshot.docs) {
                      batch.delete(doc.reference);
                    }
                    await batch.commit(); // ทำการลบเอกสารทั้งหมด

                    // // เพิ่มข้อมูลใหม่เข้าไป
                    // var newDoc = await collection.add({
                    //   "email": widget.userEmail,
                    //   "newData":
                    //       "your value here", // ใส่ข้อมูลใหม่ที่ต้องการบันทึก
                    // });

                    // print("เพิ่มข้อมูลใหม่สำเร็จ: ${newDoc.id}");

                    // นำทางไปยังหน้าถัดไป
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Gender(email: widget.userEmail),
                      ),
                    );
                  },
                ),
                _buildSettingButton(
                  icon: Icons.logout,
                  text: "ออกจากระบบ",
                  onTap: () {
                    auth.signOut().then((value) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const HomeScreen()),
                      );
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingButton({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 13, 104, 61),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: Icon(icon, size: 36, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
