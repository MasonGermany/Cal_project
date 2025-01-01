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
  String selectedday = 'ไม่ออกกำลังกายเลย';
  int age = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF000000), Color(0xFF010039)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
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
                  const SizedBox(height: 20),
                  const Text(
                    "คุณออกกำลังกายบ่อยแค่ไหน",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: DropdownButton<String>(
                      hint: const Text(
                        "เลือกความถี่ในการออกกำลังกาย",
                        style: TextStyle(color: Colors.black),
                      ),
                      value: selectedday,
                      isExpanded: true,
                      items: <String>[
                        'ไม่ออกกำลังกายเลย',
                        'ออกกำลังกายเบา ๆ (1-3 ครั้ง/สัปดาห์)',
                        'ออกกำลังกายปานกลาง (3-5 ครั้ง/สัปดาห์)',
                        'ออกกำลังกายหนัก (6-7 ครั้ง/สัปดาห์)',
                        'ออกกำลังกายหนักมาก (ฝึกซ้อมแบบนักกีฬา)'
                      ].map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(
                            value,
                            style: const TextStyle(color: Colors.black),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            selectedday = newValue;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "อายุของคุณ",
                    style: TextStyle(fontSize: 20, color: Colors.white),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: TextFormField(
                      validator: RequiredValidator(errorText: "โปรดใส่อายุของท่าน").call,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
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
                      foregroundColor: Colors.white, backgroundColor: const Color.fromARGB(255, 126, 121, 121), // Text color
                      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 10), // Button padding
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12), // Rounded corners
                      ),
                      elevation: 5, // Shadow effect
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), // Text style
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
