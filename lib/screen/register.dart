import 'package:cal_counting/model/profile.dart';
import 'package:cal_counting/newusequestionscreen/gender.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:form_field_validator/form_field_validator.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _textcontroller = TextEditingController();
  final formkey = GlobalKey<FormState>();
  Profile profile = Profile(
    email: '',
    password: '',
    gender: '',
    weight: 0,
    height: 0,
  );
  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  bool _isObscure = true;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: firebase,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(
              title: Text("Error"),
            ),
            body: Center(child: Text("${snapshot.error}")),
          );
        }
        if (snapshot.connectionState == ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(
              title: Text("ย้อนกลับ", style: TextStyle(color: const Color.fromARGB(255, 7, 7, 7))),
              backgroundColor: const Color.fromARGB(255, 44, 245, 121).withOpacity(0.2),
            ),
            body: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage("https://i.pinimg.com/564x/0a/42/3f/0a423f86e64be2ab17e2d836fa427e8f.jpg"),
                  fit: BoxFit.cover,
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Form(
                      key: formkey,
                      child: Container(
                        width: double.infinity,
                        constraints: BoxConstraints(maxWidth: 400),
                        color: Colors.transparent,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 20),
                            Center(
                              child: Text("สมัครสมาชิก", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
                            ),
                            SizedBox(height: 10), // Adjusting spacing before email
                            Text("Email", style: TextStyle(fontSize: 18, color: Colors.black)),
                            TextFormField(
                              controller: _textcontroller,
                              decoration: InputDecoration(
                                hintText: "โปรดป้อนอีเมล",
                                hintStyle: TextStyle(color: Colors.grey),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    _textcontroller.clear();
                                  },
                                  icon: Icon(Icons.clear),
                                ),
                              ),
                              validator: MultiValidator([
                                RequiredValidator(errorText: "กรุณาป้อนอีเมล"),
                                EmailValidator(errorText: "กรุณาใส่อีเมลให้ถูกต้อง"),
                              ]).call,
                              keyboardType: TextInputType.emailAddress,
                              onSaved: (String? email) {
                                profile.email = email!;
                              },
                            ),
                            const SizedBox(height: 10), // Space after email
                            Text("Password", style: TextStyle(fontSize: 18, color: Colors.black)),
                            TextFormField(
                              decoration: InputDecoration(
                                hintText: "โปรดใส่รหัสผ่าน",
                                hintStyle: TextStyle(color: Colors.grey),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _isObscure = !_isObscure;
                                    });
                                  },
                                  icon: Icon(
                                    _isObscure ? Icons.visibility_off : Icons.visibility,
                                  ),
                                ),
                              ),
                              validator: RequiredValidator(errorText: "กรุณาป้อนรหัสผ่าน").call,
                              obscureText: _isObscure,
                              onSaved: (String? password) {
                                profile.password = password!;
                              },
                            ),
                            SizedBox(height: 10), // Reduced space before the button
                            Center(
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (formkey.currentState!.validate()) {
                                    formkey.currentState!.save();
                                    try {
                                      await FirebaseAuth.instance
                                          .createUserWithEmailAndPassword(
                                        email: profile.email,
                                        password: profile.password,
                                      ).then((value) {
                                        formkey.currentState!.reset();
                                        Fluttertoast.showToast(
                                          msg: "สร้างบัญชีเรียบร้อยแล้ว",
                                          gravity: ToastGravity.BOTTOM,
                                        );
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => Gender(email: profile.email),
                                          ),
                                        );
                                      });
                                    } on FirebaseAuthException catch (e) {
                                      String error = e.message ?? "เกิดข้อผิดพลาด";
                                      if (e.code == "email-already-in-use") {
                                        error = "อีเมลนี้ถูกใช้งานแล้ว";
                                      } else if (e.code == "weak-password") {
                                        error = "รหัสต้องมีความยาว 6 ตัวอักษรขึ้นไป";
                                      }
                                      Fluttertoast.showToast(
                                        msg: error,
                                        gravity: ToastGravity.CENTER,
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: const Color.fromARGB(255, 0, 0, 0),
                                  backgroundColor: Color.fromARGB(255, 189, 255, 217),
                                  minimumSize: Size(double.infinity, 50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text("ยืนยัน", style: TextStyle(fontSize: 18)),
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
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text("Error")),
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
