import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tiroid Takip',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HastaListesi(),
    );
  }
}

class HastaListesi extends StatefulWidget {
  const HastaListesi({super.key});

  @override
  State<HastaListesi> createState() => _HastaListesiState();
}

class _HastaListesiState extends State<HastaListesi> {
  DatabaseHelper dbHelper = DatabaseHelper();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tiroid Hasta Verileri"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: dbHelper.getHastalar(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("Veri yüklenemedi.\nLütfen uygulamayı silip tekrar yükleyin."),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            item_builder: (context, index) {
              var hasta = snapshot.data![index];
              
              // Veritabanındaki sütun isimleri genelde büyük harfle başlar: ID, Yas, Cinsiyet
              // Eğer hala null gelirse bunları küçük harf yaparak tekrar deneyebiliriz.
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: 3,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal.shade100,
                    child: Text("${index + 1}", style: const TextStyle(color: Colors.teal)),
                  ),
                  title: Text(
                    "Hasta ID: ${hasta['ID'] ?? hasta['id'] ?? 'Bilinmiyor'}", 
                    style: const TextStyle(fontWeight: FontWeight.bold)
                  ),
                  subtitle: Text(
                    "Yaş: ${hasta['Yas'] ?? hasta['yas'] ?? '-'} | Cinsiyet: ${hasta['Cinsiyet'] ?? hasta['cinsiyet'] ?? '-'}"
                  ),
                  trailing: const Icon(Icons.analytics_outlined, color: Colors.teal),
                ),
              );
            },
          );
        },
      ),
    );
  }
}