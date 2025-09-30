import 'package:flutter/material.dart';

import '../../presentations/dashboard/widgets/side_menu_widget.dart';
import '../responsive/responsive.dart';

class MainLayout extends StatelessWidget {

  final Widget child;

  const MainLayout({Key? key, required this.child}) : super(key: key);



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      drawer: const SideMenu(), // For mobile/tablet

      body: SafeArea(

        child: Row(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

// We want this side menu only for large screens

            if (Responsive.isDesktop(context))

              const Expanded(

// default flex = 1

                child: SideMenu(),

              ),

            Expanded(

// It takes 5/6 part of the screen

              flex: 5,

              child: child,

            ),

          ],

        ),

      ),

    );

  }

}