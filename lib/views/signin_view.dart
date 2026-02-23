import 'package:chat_app/constants.dart';
import 'package:chat_app/helper/show_snakbar.dart';
import 'package:chat_app/views/chat_view.dart';
import 'package:chat_app/views/register_view.dart';
import 'package:chat_app/widgts/custom_button.dart';
import 'package:chat_app/widgts/textfield.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class SigninView extends StatefulWidget {
  const SigninView({super.key});

  @override
  State<SigninView> createState() => _SigninViewState();
}

class _SigninViewState extends State<SigninView> {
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
        body: Padding(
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
                  'Sign In',
                  style: TextStyle(color: Colors.white, fontSize: 27),
                ),
                SizedBox(height: 10),
                CustomTextfield(
                  hintText: 'Email',
                  onChanged: (value) {
                    email = value;
                  },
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
                  text: 'Sign In',
                  onTap: () async {
                    if (formKey.currentState!.validate()) {
                      setState(() {
                        isLoading = true;
                      });
                      try {
                        await loginUser();
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => ChatView(email: email!,)),
                        );
                      } on FirebaseAuthException catch (e) {
                        if (e.code == 'user-not-found') {
                          showSnackbar(
                            context,
                            'No user found for that email.',
                          );
                        } else if (e.code == 'wrong-password') {
                          showSnackbar(
                            context,
                            'Wrong password provided for that user.',
                          );
                        } else if (e.code == 'invalid-credential' ||
                            e.code == 'invalid-login-credentials') {
                          showSnackbar(
                            context,
                            'Email or password is incorrect.',
                          );
                        } else {
                          showSnackbar(context, e.message ?? e.code);
                        }
                      } catch (ex) {
                        showSnackbar(context, ex.toString());
                      }

                      setState(() {
                        isLoading = false;
                      });
                    }
                  },
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'don\'t have an acount',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                    MaterialButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RegisterView(),
                          ),
                        );
                      },

                      child: Text(
                        'Register',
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
    );
  }

  Future<void> loginUser() async {
    UserCredential credential = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email!, password: password!);
  }
}
