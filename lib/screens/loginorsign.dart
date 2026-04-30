import 'package:figma_project/screens/login.dart';
import 'package:figma_project/screens/signup.dart';
import 'package:flutter/material.dart';



class Loginorsign extends StatefulWidget {
  const Loginorsign({super.key});

  @override
  State<Loginorsign> createState() => _LoginorsignState();
}

class _LoginorsignState extends State<Loginorsign> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
       body: SafeArea(
            child: Column(
              children: [
                 Image.asset(
                    'assets/images/logors.PNG',
                    width: double.infinity,
                   fit: BoxFit.cover,
                   height: 479,
                 ),

                Column(
                  children: [
                    Text("We are what we do",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                   SizedBox(height: 12),
                    Text(
                      "Thousand of people are using silent moon\nfor small meditation",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    )
                  ],
                ),


                SizedBox(height: 24),
                Column(
                   children: [
                     Padding(
                         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                         child: SizedBox(
                             width: double.infinity,
                             height: 55,
                             child: ElevatedButton(
                               onPressed: (){
                                 Navigator.push(context, MaterialPageRoute(builder: (context) => Login()),
                                 );
                               },
                               style: ElevatedButton.styleFrom(
                                 backgroundColor: Colors.deepPurple,
                                 shape: RoundedRectangleBorder(
                                   borderRadius: BorderRadius.circular(30),
                                 ),
                               ),
                               child: const Text(
                                 "Log In",
                                 style: TextStyle(
                                     fontSize: 18,
                                     fontWeight: FontWeight.w600,
                                     color: Colors.white
                                 ),
                               ),
                             )
                         )
                     ),
                   ],
                ),


                Column(
                  children: [
                    Padding(padding: EdgeInsets.symmetric(horizontal: 104, vertical: 5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                         children: [
                            Text(
                                "DON'T HAVE AN ACCOUNT?",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                            ),
                           GestureDetector(
                             onTap: (){
                               Navigator.push(context, MaterialPageRoute(builder: (context)=>Signup(),
                               ),
                               );
                             },

                             child:
                             Text(
                               "Signup",
                               style: TextStyle(
                                 fontSize: 14,
                                 color: Colors.deepPurple,
                                 fontWeight: FontWeight.bold,
                               ),
                             ),
                           )
                         ],


                      )
                    )
                  ],
                )

              ],
            ),
          ),
    );
  }
}
