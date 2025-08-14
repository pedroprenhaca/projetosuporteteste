import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat Teste',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: ChatPage(),
    );
  }
}

class ChatPage extends StatefulWidget {
  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late StompClient stompClient;
  List<String> messages = [];
  TextEditingController controller = TextEditingController();
  TextEditingController nomeUsuario = TextEditingController();
  String? usuario;

  @override
  void initState() {
    super.initState();

    stompClient = StompClient(
      config: StompConfig.sockJS(
        url: 'http://localhost:8080/customtech-suport-websocket',
        onConnect: onConnectCallback,
      ),
    );
  }

  void onConnectCallback(StompFrame connectFrame) {
    print('Conectado com sucesso!');

    stompClient.subscribe(
      destination: "/topics/chatsuport",
      callback: (frame) {
        if (frame.body != null) {
          final data = jsonDecode(frame.body!);
          final mensagem = data['content'];
          setState(() {
            messages.add(mensagem);
          });
        }
      },
    );
  }

  void conectar() {
    if (nomeUsuario.text.isEmpty) return;
    setState(() {
      usuario = nomeUsuario.text;
    });
    if (!stompClient.connected) {
      stompClient.activate();
    }
  }

  void desconectar() {
    if (stompClient.connected) {
      stompClient.deactivate();
      setState(() {
        messages.clear();
      });
    }
  }

  void enviarMensagem() {
    if (usuario != null && controller.text.isNotEmpty) {
      stompClient.send(
        destination: '/app/newMessage',
        body: '{"user":"$usuario","message":"${controller.text}"}',
      );
      controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chat Teste')),
      body: Column(
        children: [
          Row(
            spacing: 10,
            children: [
              Flexible(
                child: TextField(
                  controller: nomeUsuario,
                  decoration: InputDecoration(hintText: 'Nome do usuario'),
                ),
              ),
              Flexible(
                child: ElevatedButton(
                  onPressed: () {
                    conectar();
                  },
                  child: Text('Connect'),
                ),
              ),
              Flexible(
                child: ElevatedButton(
                  onPressed: () {
                    desconectar();
                  },
                  child: Text('Disconnect'),
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return ListTile(title: Text(messages[index]));
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(hintText: 'Digite a mensagem'),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: () {
                    enviarMensagem();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
