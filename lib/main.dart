import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(MainApp());
}

class MainApp extends StatefulWidget {
  MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  double size = 0;
  String inputvalue = "";
  String calculatedvalue = "";
  String operator = "";
  List<String> history=[];

  @override
  void initState(){
    super.initState();
    loadHistory();
  }
  Future<void> loadHistory() async{
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      history=prefs.getStringList("history") ?? [];
    });
  }

  Future<void> saveHistory() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList("history", history);
  }
  
  Future<void> clearHistory() async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.remove("history");

  setState(() {
    history.clear();
  });
}

  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size.width / 5;
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              alignment: Alignment.topRight,
              child: Text(
                inputvalue,
                style: TextStyle(fontSize: 50, color: Colors.white),
              ),
            ),

            Text(
              "History",
              style: TextStyle(
                color: Colors.orange,
                fontSize: 20,
              ),
            ),

            SizedBox(
              height: 120,
              child: ListView.builder(
                itemCount: history.length,
                itemBuilder: (context, index) {
                  return Text(
                    history[index],
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  );
                },
              ),
            ),

            TextButton(
              onPressed: clearHistory,
              child: Text("Clear History"),
            ),

            Spacer(),

            Column(
              children: [
                Row(
                  children: [
                    calcButton("7", Colors.white38),
                    calcButton("8", Colors.white38),
                    calcButton("9", Colors.white38),
                    calcButton("/", Colors.orange),
                  ],
                ),
                Row(
                  children: [
                    calcButton("4", Colors.white38),
                    calcButton("5", Colors.white38),
                    calcButton("6", Colors.white38),
                    calcButton("*", Colors.orange),
                  ],
                ),
                Row(
                  children: [
                    calcButton("1", Colors.white38),
                    calcButton("2", Colors.white38),
                    calcButton("3", Colors.white38),
                    calcButton("-", Colors.orange),
                  ],
                ),
                Row(
                  children: [
                    calcButton("0", Colors.white38),
                    calcButton(".", Colors.white38),
                    calcButton("=", Colors.white38),
                    calcButton("+", Colors.orange),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    calcButton("clear", Colors.black),
                  ],
                )
              ],
            ),
            
          ],
        ),
      ),
    );
  }

  Widget calcButton(String text, Color bgcolor) {
    return InkWell(
      onTap: () {
        if (text == "clear") {
          setState(() {
            inputvalue = "";
            calculatedvalue = "";
            operator = "";
          });
        } else if (text == "+" || text == "-" || text == "*" || text == "/") {
          setState(() {
            calculatedvalue = inputvalue;
            inputvalue = "";

            operator = text;
          });
        } else if (text == "=") {
          if (calculatedvalue.isEmpty ||
            inputvalue.isEmpty ||
            operator.isEmpty) {
            return;
          }

          setState(() {
            double calc = double.parse(calculatedvalue);
            double input = double.parse(inputvalue);

            String result = ""        ;

            if (operator == "+") {
              result = (calc + input).toString();
            } else if (operator ==       "-") {
              result = (calc - input).toString();
            } else if (operator == "*") {
              result = (calc * input).toString();
            } else if (operator == "/") {
              if (input == 0) {
                result = "Error";      
              } else {
                result = (calc / input).toString();
              }
            }

            history.insert(
              0,
              "$calculatedvalue $operator $inputvalue = $result",
            );

            inputvalue = result;  
          });
          saveHistory();
        } else {
          setState(() {
            inputvalue = inputvalue + text;
          });
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: bgcolor,
          borderRadius: BorderRadius.circular(100),
        ),
        margin: EdgeInsets.all(9),
        height: MediaQuery.of(context).size.width / 6.5,
        width: size,
        alignment: Alignment.center,
        child: Text(text, style: TextStyle(color: Colors.white, fontSize: 30)),
      ),
    );
  }
}
