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
  double cardScaleMale = 1.0;
  double cardScaleFemale = 1.0;
  double imageRotationMale = 0.0;
  double imageRotationFemale = 0.0;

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
            colors: [
              Color.fromARGB(255, 255, 255, 255),
              Color.fromARGB(255, 240, 240, 255),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Male Card
                MouseRegion(
                  onEnter: (_) {
                    setState(() {
                      cardScaleMale = 1.1;
                      imageRotationMale = 0.1; // Rotate slightly
                    });
                  },
                  onExit: (_) {
                    setState(() {
                      cardScaleMale = 1.0;
                      imageRotationMale = 0.0;
                    });
                  },
                  child: AnimatedScale(
                    scale: cardScaleMale,
                    duration: const Duration(milliseconds: 200),
                    child: GestureDetector(
                      onTap: () {
                        saveGender("ชาย");
                      },
                      child: SizedBox(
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
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedRotation(
                                  turns: imageRotationMale,
                                  duration: const Duration(milliseconds: 200),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: Image.network(
                                      "https://media.discordapp.net/attachments/899981572432887860/1325422583574827099/5pa2x8.png?ex=677f0739&is=677db5b9&hm=c7362a0b8a9a25801edb983345e7102bf82a9ac953ec771f59af502fd2f0d9a5&=&format=webp&quality=lossless&width=944&height=944",
                                      width: 300,
                                      height: 300,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  "ชาย",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Female Card
                MouseRegion(
                  onEnter: (_) {
                    setState(() {
                      cardScaleFemale = 1.1;
                      imageRotationFemale = -0.1; // Rotate slightly
                    });
                  },
                  onExit: (_) {
                    setState(() {
                      cardScaleFemale = 1.0;
                      imageRotationFemale = 0.0;
                    });
                  },
                  child: AnimatedScale(
                    scale: cardScaleFemale,
                    duration: const Duration(milliseconds: 200),
                    child: GestureDetector(
                      onTap: () {
                        saveGender("หญิง");
                      },
                      child: SizedBox(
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
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedRotation(
                                  turns: imageRotationFemale,
                                  duration: const Duration(milliseconds: 200),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: Image.network(
                                      "https://media.discordapp.net/attachments/899981572432887860/1325422583147003955/women.png?ex=677f0738&is=677db5b8&hm=aede49cd4d20d2ba2d30306922ff5837681a396f6d6792d8c2fa92331980dfe7&=&format=webp&quality=lossless&width=944&height=944",
                                      width: 300,
                                      height: 300,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  "หญิง",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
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
