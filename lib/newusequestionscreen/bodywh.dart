import 'package:flutter/material.dart';
// เพิ่มส่วนนี้
import 'package:cal_counting/newusequestionscreen/day.dart';

class Bodyuser extends StatefulWidget {
  final String email;
  final String gender;
  const Bodyuser({super.key, required this.email, required this.gender});

  @override
  State<Bodyuser> createState() => _BodyuserState();
}

class _BodyuserState extends State<Bodyuser> {
  double weight = 50; // ค่าเริ่มต้นของน้ำหนัก
  double height = 160; // ค่าเริ่มต้นของส่วนสูง

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 255, 255, 255), Color.fromARGB(255, 205, 255, 200)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    constraints: const BoxConstraints(
                      maxWidth: 400,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "กรุณากรอกข้อมูลของท่าน",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 30),
                        buildHorizontalPicker(
                          title: "น้ำหนัก (กิโลกรัม)",
                          minValue: 30,
                          maxValue: 150,
                          currentValue: weight,
                          onChanged: (value) {
                            setState(() {
                              weight = value;
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        buildHorizontalPicker(
                          title: "ส่วนสูง (เซนติเมตร)",
                          minValue: 100,
                          maxValue: 250,
                          currentValue: height,
                          onChanged: (value) {
                            setState(() {
                              height = value;
                            });
                          },
                        ),
                        const SizedBox(height: 30),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ExerciseDay(
                                  email: widget.email,
                                  gender: widget.gender,
                                  weight: weight,
                                  height: height,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 49, 49, 49),
                            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 5,
                          ),
                          child: const Text(
                            "ไปยังหน้าถัดไป",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildHorizontalPicker({
    required String title,
    required double minValue,
    required double maxValue,
    required double currentValue,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, color: Colors.black54),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: (maxValue - minValue + 1).toInt(),
            itemBuilder: (context, index) {
              final value = minValue + index.toDouble();
              final isSelected = value == currentValue;

              return GestureDetector(
                onTap: () {
                  onChanged(value);
                },
                child: Container(
                  width: 60,
                  alignment: Alignment.center,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue : Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.5),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    "${value.toInt()}",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
