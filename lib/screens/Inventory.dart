import 'package:flutter/material.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {

  int srCounter = 1;

  final bfController = TextEditingController();
  final sizeController = TextEditingController();
  final rollController = TextEditingController();
  final wtController = TextEditingController();

  String gsm = "120";
  String shade = "N";
  String mill = "JK Paper"; 
  String status = "Half";

  List<Map<String, dynamic>> inventory = [];

  void addEntry() {
    setState(() {

      inventory.add({
        "sr": srCounter++,
        "bf": bfController.text,
        "gsm": gsm,
        "size": sizeController.text,
        "roll": rollController.text,
        "shade": shade,
        "mill": mill,
        "wt": wtController.text,
        "status": status
      });

      bfController.clear();
      sizeController.clear();
      rollController.clear();
      wtController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Factory Inventory"),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),

              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [

                    TextField(
                      controller: bfController,
                      decoration: const InputDecoration(
                        labelText: "BF",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height:10),

                    DropdownButtonFormField<String>(
                      value: gsm,
                      decoration: const InputDecoration(
                        labelText: "GSM",
                        border: OutlineInputBorder(),
                      ),
                      items: ["120","140","170"]
                          .map((e)=>DropdownMenuItem(
                          value:e, child:Text(e)))
                          .toList(),
                      onChanged: (v)=>setState(()=>gsm=v!),
                    ),

                    const SizedBox(height:10),

                    TextField(
                      controller: sizeController,
                      decoration: const InputDecoration(
                        labelText: "Size",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height:10),

                    TextField(
                      controller: rollController,
                      decoration: const InputDecoration(
                        labelText: "Roll No",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height:10),

                    DropdownButtonFormField<String>(
                      value: shade,
                      decoration: const InputDecoration(
                        labelText: "Shade",
                        border: OutlineInputBorder(),
                      ),
                      items: ["N","White","Brown"]
                          .map((e)=>DropdownMenuItem(
                          value:e, child:Text(e)))
                          .toList(),
                      onChanged: (v)=>setState(()=>shade=v!),
                    ),

                    const SizedBox(height:10),

                    DropdownButtonFormField<String>(
                      value: mill,
                      decoration: const InputDecoration(
                        labelText: "Mill",
                        border: OutlineInputBorder(),
                      ),
                      items: ["JK Paper","ITC","West Coast"]
                          .map((e)=>DropdownMenuItem(
                          value:e, child:Text(e)))
                          .toList(),
                      onChanged: (v)=>setState(()=>mill=v!),
                    ),

                    const SizedBox(height:10),

                    TextField(
                      controller: wtController,
                      decoration: const InputDecoration(
                        labelText: "Weight",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height:10),

                    DropdownButtonFormField<String>(
                      value: status,
                      decoration: const InputDecoration(
                        labelText: "Status",
                        border: OutlineInputBorder(),
                      ),
                      items: ["Half","Full","Completed"]
                          .map((e)=>DropdownMenuItem(
                          value:e, child:Text(e)))
                          .toList(),
                      onChanged: (v)=>setState(()=>status=v!),
                    ),

                    const SizedBox(height:20),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: addEntry,
                        child: const Text(
                          "ADD ROLL",
                          style: TextStyle(fontSize:18),
                        ),
                      ),
                    ),

                  ],
                ),
              ),
            ),

            const SizedBox(height:20),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: inventory.length,
              itemBuilder: (context,index){

                var row = inventory[index];

                return Card(
                  child: ListTile(
                    title: Text("Roll ${row["roll"]}"),
                    subtitle: Text(
                        "GSM: ${row["gsm"]} | WT: ${row["wt"]} | ${row["status"]}"),
                    trailing: Text("SR ${row["sr"]}"),
                  ),
                );

              },
            )

          ],
        ),
      ),
    );
  }
}