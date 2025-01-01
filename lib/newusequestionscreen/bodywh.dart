import 'package:cal_counting/newusequestionscreen/day.dart';
import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';

class Bodyuser extends StatefulWidget {
  final String email;
  final String gender;
  const Bodyuser({super.key, required this.email, required this.gender});

  @override
  State<Bodyuser> createState() => _BodyuserState();
}

class _BodyuserState extends State<Bodyuser> {
  final formkey = GlobalKey<FormState>();
  double weight = 0;
  double height = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height, // ตั้งค่าความสูงของ Container ให้เต็มหน้าจอ
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 255, 255, 255), Color.fromARGB(255, 255, 255, 255)],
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
                    child: Form(
                      key: formkey,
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
                          const Text(
                            "น้ำหนัก (กิโลกรัม)",
                            style: TextStyle(fontSize: 18, color: Colors.black54),
                          ),
                          TextFormField(
                            validator: RequiredValidator(errorText: "กรุณาใส่น้ำหนักของท่าน").call,
                            keyboardType: const TextInputType.numberWithOptions(),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.grey[200],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                            ),
                            onSaved: (String? w) {
                              if (w != null && w.isNotEmpty) {
                                weight = double.parse(w);
                              }
                            },
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "ส่วนสูง (เซนติเมตร)",
                            style: TextStyle(fontSize: 18, color: Colors.black54),
                          ),
                          TextFormField(
                            validator: RequiredValidator(errorText: "กรุณาใส่ส่วนสูงของท่าน").call,
                            keyboardType: const TextInputType.numberWithOptions(),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.grey[200],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                            ),
                            onSaved: (String? h) {
                              if (h != null && h.isNotEmpty) {
                                height = double.parse(h);
                              }
                            },
                          ),
                          const SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: () {
                              if (formkey.currentState != null && formkey.currentState!.validate()) {
                                formkey.currentState!.save();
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
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(255, 49, 49, 49),
                              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              "ไปยังหน้าถัดไป",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white, // เปลี่ยนสีข้อความที่นี่
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
