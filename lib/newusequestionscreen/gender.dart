import 'package:cal_counting/newusequestionscreen/bodywh.dart';
import 'package:flutter/material.dart';

class Gender extends StatefulWidget {
  final String email;
  const Gender({super.key, required this.email});

  @override
  State<Gender> createState() => _GenderState();
}

class _GenderState extends State<Gender> {
  final formkey = GlobalKey<FormState>();
  String selectGender = '';

  void saveGender(String gender) {
    setState(() {
      selectGender = gender;
    });
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => Bodyuser(
          email: widget.email,
          gender: selectGender,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 255, 255, 255), Color.fromARGB(255, 255, 255, 255)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 360,
                  height: 400,
                  child: Card(
                    color: const Color(0xFF004aad),
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center, // จัดให้อยู่กลางการ์ดแนวตั้ง
                        children: [
                          InkWell(
                            onTap: () {
                              saveGender("ชาย");
                            },
                            child: Center(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.asset(
                                  "assets/images/5pa2x8.png",
                                  width: 300,
                                  height: 300,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 360,
                  height: 400,
                  child: Card(
                    color: const Color(0xFFcb6ce6),
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center, // จัดให้อยู่กลางการ์ดแนวตั้ง
                        children: [
                          InkWell(
                            onTap: () {
                              saveGender("หญิง");
                            },
                            child: Center(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.asset(
                                  "assets/images/6eac770ac21fa45809ec8a7f19982a1e.jpg",
                                  width: 300,
                                  height: 300,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
