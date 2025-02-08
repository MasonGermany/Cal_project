import 'package:cal_counting/model/profile.dart';
import 'package:cal_counting/newusequestionscreen/gender.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:google_sign_in/google_sign_in.dart';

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
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<User?> _signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      final GoogleSignInAuthentication googleAuth =
          await googleUser!.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Google sign-in failed: $e",
        gravity: ToastGravity.CENTER,
      );
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: firebase,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(
              title: const Text("Error"),
            ),
            body: Center(child: Text("${snapshot.error}")),
          );
        }
        if (snapshot.connectionState == ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(
              title: const Text("ย้อนกลับ",
                  style: TextStyle(color: Color.fromARGB(255, 7, 7, 7))),
              backgroundColor:
                  const Color.fromARGB(255, 44, 245, 121).withOpacity(0.2),
            ),
            body: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/regisBG.gif"),
                  fit: BoxFit.cover,
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Form(
                      key: formkey,
                      child: AnimatedOpacity(
                        duration: const Duration(seconds: 1),
                        opacity: 1.0,
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxWidth: 400),
                          color: Colors.transparent,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 20),
                              const Center(
                                child: Text(
                                  "สมัครสมาชิก",
                                  style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text("Email",
                                  style: TextStyle(
                                      fontSize: 18, color: Colors.black)),
                              TextFormField(
                                controller: _textcontroller,
                                decoration: InputDecoration(
                                  hintText: "โปรดป้อนอีเมล",
                                  hintStyle:
                                      const TextStyle(color: Colors.grey),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: const BorderSide(
                                        color: Colors.grey, width: 1),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: const BorderSide(
                                        color: Color(0xFF44A5A3), width: 2),
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () {
                                      _textcontroller.clear();
                                    },
                                    icon: const Icon(Icons.clear),
                                  ),
                                ),
                                validator: MultiValidator([
                                  RequiredValidator(
                                      errorText: "กรุณาป้อนอีเมล"),
                                  EmailValidator(
                                      errorText: "กรุณาใส่อีเมลให้ถูกต้อง"),
                                ]).call,
                                keyboardType: TextInputType.emailAddress,
                                onSaved: (String? email) {
                                  profile.email = email!;
                                },
                              ),
                              const SizedBox(height: 10),
                              const Text("Password",
                                  style: TextStyle(
                                      fontSize: 18, color: Colors.black)),
                              TextFormField(
                                decoration: InputDecoration(
                                  hintText: "โปรดใส่รหัสผ่าน",
                                  hintStyle:
                                      const TextStyle(color: Colors.grey),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: const BorderSide(
                                        color: Colors.grey, width: 1),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: const BorderSide(
                                        color: Color(0xFF44A5A3), width: 2),
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _isObscure = !_isObscure;
                                      });
                                    },
                                    icon: Icon(
                                      _isObscure
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                  ),
                                ),
                                validator: RequiredValidator(
                                        errorText: "กรุณาป้อนรหัสผ่าน")
                                    .call,
                                obscureText: _isObscure,
                                onSaved: (String? password) {
                                  profile.password = password!;
                                },
                              ),
                              const SizedBox(height: 10),
                              Center(
                                child: GestureDetector(
                                  onTap: () async {
                                    if (formkey.currentState!.validate()) {
                                      formkey.currentState!.save();
                                      try {
                                        await FirebaseAuth.instance
                                            .createUserWithEmailAndPassword(
                                          email: profile.email,
                                          password: profile.password,
                                        )
                                            .then((value) {
                                          formkey.currentState!.reset();
                                          Fluttertoast.showToast(
                                            msg: "สร้างบัญชีเรียบร้อยแล้ว",
                                            gravity: ToastGravity.BOTTOM,
                                          );
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  Gender(email: profile.email),
                                            ),
                                          );
                                        });
                                      } on FirebaseAuthException catch (e) {
                                        String error =
                                            e.message ?? "เกิดข้อผิดพลาด";
                                        if (e.code == "email-already-in-use") {
                                          error = "อีเมลนี้ถูกใช้งานแล้ว";
                                        } else if (e.code == "weak-password") {
                                          error =
                                              "รหัสต้องมีความยาว 6 ตัวอักษรขึ้นไป";
                                        }
                                        Fluttertoast.showToast(
                                          msg: error,
                                          gravity: ToastGravity.CENTER,
                                        );
                                      }
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(seconds: 1),
                                    width: double.infinity,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF44A5A3),
                                      borderRadius: BorderRadius.circular(15),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.5),
                                          spreadRadius: 2,
                                          blurRadius: 5,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text("ยืนยัน",
                                        style: TextStyle(
                                            fontSize: 18, color: Colors.white)),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              // Google Sign Up Button in Center
                              Center(
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    User? user = await _signInWithGoogle();
                                    if (user != null) {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => Gender(
                                              email: user.email ?? "No Email"),
                                        ),
                                      );
                                    }
                                  },
                                  icon: Image.asset(
                                    'assets/images/google.png',
                                    width: 24,
                                    height: 24,
                                  ),
                                  label: const Text(
                                    "Sign in with Google",
                                    style: TextStyle(
                                      color: Colors
                                          .white, // เปลี่ยนสีของตัวอักษรให้เป็นสีขาว
                                      fontSize: 16, // ขนาดตัวอักษร
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromARGB(255,
                                        184, 184, 184), // สีพื้นหลังของปุ่ม
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          15), // การทำมุมโค้งของปุ่ม
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15),
                                    minimumSize:
                                        const Size(300, 50), // ขนาดของปุ่ม
                                  ),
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
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text("Error")),
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
