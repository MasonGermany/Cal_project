import 'package:flutter/material.dart';
import 'package:cal_counting/screen/mainscreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_svg/flutter_svg.dart'; // นำเข้า flutter_svg package
import 'package:form_field_validator/form_field_validator.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formkey = GlobalKey<FormState>();
  final Future<FirebaseApp> firebase = Firebase.initializeApp();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _obscureText = true;
  final GoogleSignIn googleSignIn = GoogleSignIn();

  Future<User?> _signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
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
            appBar: AppBar(title: const Text("Error")),
            body: Center(child: Text("${snapshot.error}")),
          );
        }
        if (snapshot.connectionState == ConnectionState.done) {
          double topPadding =
              MediaQuery.of(context).size.height * 0.2; //ขยับการ์ด

          return Scaffold(
            body: Stack(
              children: [
                // Background GIF
                Positioned.fill(
                  child: Image.asset(
                    "assets/images/loginBG.gif",
                    fit: BoxFit.cover, // Cover the whole screen
                  ),
                ),
                // Form centered on the screen
                Positioned(
                  top: topPadding, // ใช้ topPadding ขยับการ์ดขึ้นมา
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 239, 239, 239)
                            .withOpacity(0.9),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromARGB(66, 255, 255, 255),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Form(
                        key: formkey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "Login",
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 0, 0, 0),
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: emailController,
                              decoration: InputDecoration(
                                labelText: "Email",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                prefixIcon: const Icon(Icons.email),
                              ),
                              validator: MultiValidator([
                                RequiredValidator(
                                    errorText: "Please enter email"),
                                EmailValidator(errorText: "Invalid email"),
                              ]).call,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: passwordController,
                              decoration: InputDecoration(
                                labelText: "Password",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                prefixIcon: const Icon(Icons.lock),
                                suffixIcon: IconButton(
                                  icon: Icon(_obscureText
                                      ? Icons.visibility_off
                                      : Icons.visibility),
                                  onPressed: () {
                                    setState(() {
                                      _obscureText = !_obscureText;
                                    });
                                  },
                                ),
                              ),
                              validator: RequiredValidator(
                                      errorText: "Please enter password")
                                  .call,
                              obscureText: _obscureText,
                            ),
                            const SizedBox(height: 30),
                            ElevatedButton(
                              onPressed: () async {
                                if (formkey.currentState!.validate()) {
                                  try {
                                    await FirebaseAuth.instance
                                        .signInWithEmailAndPassword(
                                      email: emailController.text,
                                      password: passwordController.text,
                                    )
                                        .then((userCredential) {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => Mainscreen(
                                            userEmail:
                                                userCredential.user!.email ??
                                                    "No Email",
                                          ),
                                        ),
                                      );
                                    });
                                  } on FirebaseAuthException catch (e) {
                                    Fluttertoast.showToast(
                                      msg: e.message ?? "Login failed",
                                      gravity: ToastGravity.CENTER,
                                    );
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color.fromARGB(255, 35, 35, 36),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 15),
                                minimumSize: const Size(300, 50),
                              ),
                              child: const Text(
                                "เข้าสู่ระบบ",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Color.fromARGB(255, 248, 248, 248),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () async {
                                User? user = await _signInWithGoogle();
                                if (user != null) {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => Mainscreen(
                                        userEmail: user.email ?? "No Email",
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: Image.asset(
                                'assets/images/google.png', // path to your Google icon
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
                                backgroundColor: const Color.fromARGB(
                                    255, 184, 184, 184), // สีพื้นหลังของปุ่ม
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      15), // การทำมุมโค้งของปุ่ม
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 15),
                                minimumSize: const Size(300, 50), // ขนาดของปุ่ม
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
