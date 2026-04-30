import 'package:figma_project/screens/getstarted.dart';
import 'package:flutter/material.dart';


class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> {

  @override
  void initState(){
    super.initState();
    _navigateToOnboarding1();
  }
  void _navigateToOnboarding1() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> const Getstarted()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
       children:[
          // background image
         SizedBox(
           height: double.infinity,
           width: double.infinity,
           child: Image.asset(
              'assets/images/welcome.png',
             fit: BoxFit.cover,
           ),
         ),

         Positioned(
            bottom: 40,
           left: 0,
           right: 0,
           child: Center(
              child:  CircularProgressIndicator(
              color: Colors.white,
              ),
           ),
         )
       ]
      ),
    );
  }
}
