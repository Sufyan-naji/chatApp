import 'package:chat_app/constants.dart';
import 'package:chat_app/helper/show_snakbar.dart';
import 'package:chat_app/views/chat_view.dart';
import 'package:chat_app/widgts/custom_button.dart';
import 'package:chat_app/widgts/textfield.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class RegisterView extends StatefulWidget {
  RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  GlobalKey<FormState> formKey = GlobalKey();
  String? email;
  String? password;

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: isLoading,
      child: Scaffold(
        backgroundColor: kPrimaryColor,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Form(
              key: formKey,
              child: ListView(
                //   mainAxisAlignment: MainAxisAlignment.center,
                // crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 100),
                  Center(child: Image.asset('assets/images/scholar.png')),
                  Center(
                    child: Text(
                      'Scholar Chat',
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontFamily: 'pacifico',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 32,
                      ),
                    ),
                  ),

                  SizedBox(height: 80),

                  Text(
                    'Register',
                    style: TextStyle(color: Colors.white, fontSize: 27),
                  ),
                  SizedBox(height: 10),
                  CustomTextfield(
                    onChanged: (value) {
                      email = value;
                    },
                    hintText: 'Email',
                  ),

                  SizedBox(height: 12),
                  CustomTextfield(
                    obscureText: true,
                    hintText: 'Password',
                    onChanged: (value) {
                      password = value;
                    },
                  ),
                  SizedBox(height: 40),

                  CustomButton(
                    onTap: () async {
                      if (formKey.currentState!.validate()) {
                        isLoading = true;
                        setState(() {});
                        try {
                          await registerUser();
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => ChatView(email: email!,)),
                          );
                        } on FirebaseAuthException catch (e) {
                          if (e.code == 'weak-password') {
                            showSnackbar(
                              context,
                              'The password provided is too weak.',
                            );
                          } else if (e.code == 'email-already-in-use') {
                            showSnackbar(
                              context,
                              'The account already exists for that email.',
                            );
                          }
                        }

                        isLoading = false;
                        setState(() {});
                      }
                    },
                    text: 'Register',
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an acount',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                      MaterialButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },

                        child: Text(
                          'Login',
                          style: TextStyle(
                            fontSize: 18,
                            color: Color(0xffC7E5F5),
                          ),
                        ),
                        // minWidth: 250,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> registerUser() async {
    UserCredential credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email!, password: password!);
  }
}
