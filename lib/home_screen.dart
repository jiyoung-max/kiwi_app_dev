import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({ Key? key }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [



            Container(
              height: 60,
              color: Colors.red[100],
              child: Center(child: Text("kiwicoin")),
            ),




            Expanded(
              child: Container(
                color: Colors.blue[100],
                child: Center(child: Text("kiki")),
              ),
            ),





             //하단 바
            Container(
              height: 80,
              color: Colors.white,
              child: Row(
                children: [

                 Expanded(
                   child: Container(
                     color: Colors.white,
                     child: Column(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         Icon(Icons.edit_note, color: Colors.blue),
                        Text("일기기록", style: TextStyle(fontSize: 12)),
                       ],
                     ),
                     ),
                  ),



                  Expanded(
                    child: Container(
                      color: Colors.white,
                      child: Column(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         Icon(Icons.psychology, color: Colors.blue),
                        Text("CBT 기록", style: TextStyle(fontSize: 12)),
                       ],
                     ),
                    ),
                  ),





                 Expanded(
  child: Transform.translate(
    offset: Offset(0, -25),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite, color: Colors.blue, size: 30),
          Text(
            "오늘의 감정",
            style: TextStyle(fontSize: 10, color: Colors.black),
          ),
        ],
      ),
    ),
  ),
),



                    Expanded(
                   child: Container(
                     color: Colors.white,
                    child: Column(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         Icon(Icons.calendar_month, color: Colors.blue),
                        Text("캘린더", style: TextStyle(fontSize: 12)),
                       ],
                     ),
                     ),
                  ),

                  Expanded(
                   child: Container(
                     color: Colors.white,
                    child: Column(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         Icon(Icons.bar_chart, color: Colors.blue),
                        Text("리포트", style: TextStyle(fontSize: 12)),
                       ],
                     ),
                     ),
                  ),

                ],
              ),
            ),

          ],

        )
      )


    );
  }
}