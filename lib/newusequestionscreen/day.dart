import 'package:cal_counting/newusequestionscreen/bodyfat.dart';
import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';

class ExerciseDay extends StatefulWidget {
  final String email;
  final String gender;
  final double weight;
  final double height;

  const ExerciseDay({
    super.key,
    required this.email,
    required this.gender,
    required this.weight,
    required this.height,
  });

  @override
  State<ExerciseDay> createState() => _ExerciseDayState();
}

class _ExerciseDayState extends State<ExerciseDay> {
  final formkey = GlobalKey<FormState>();
  String selectedday = '';
  int age = 0;

  final List<String> exerciseOptions = [
    'ไม่ออกกำลังกายเลย',
    'ออกกำลังกายเบา ๆ (1-3 ครั้ง/สัปดาห์)',
    'ออกกำลังกายปานกลาง (3-5 ครั้ง/สัปดาห์)',
    'ออกกำลังกายหนัก (6-7 ครั้ง/สัปดาห์)',
    'ออกกำลังกายหนักมาก (ฝึกซ้อมแบบนักกีฬา)',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/dayBG.gif"),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: formkey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 30),
                  const Text(
                    "คุณออกกำลังกายบ่อยแค่ไหน",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black),
                  ),
                  const SizedBox(height: 20),
                  // สร้างปุ่มสำหรับแต่ละตัวเลือก
                  ...exerciseOptions.map((option) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 20),
                      child: SizedBox(
                        width: double.infinity, // ขยายปุ่มให้เต็มความกว้าง
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              selectedday = option;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: selectedday == option
                                ? Colors.blueAccent
                                : Colors.grey.shade300, // เปลี่ยนสีเมื่อเลือก
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 5,
                          ),
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: selectedday == option
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                  const Text(
                    "อายุของคุณ",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.pinkAccent.shade100,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.pink.withOpacity(0.4),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    margin: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: TextFormField(
                      validator:
                          RequiredValidator(errorText: "โปรดใส่อายุของท่าน")
                              .call,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'กรอกอายุของคุณ',
                        hintStyle: TextStyle(color: Colors.black),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      onSaved: (String? y) {
                        if (y != null && y.isNotEmpty) {
                          age = int.parse(y);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      if (formkey.currentState != null &&
                          formkey.currentState!.validate()) {
                        formkey.currentState!.save();
                        if (selectedday.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("กรุณาเลือกตัวเลือกการออกกำลังกาย"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Bodyfat(
                              email: widget.email,
                              gender: widget.gender,
                              weight: widget.weight,
                              height: widget.height,
                              selectedday: selectedday,
                              age: age,
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.orangeAccent.shade200,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 50, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 8,
                      textStyle: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    child: const Text("ไปยังหน้าถัดไป"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
