import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_example/clima_viewmodel.dart';
import 'package:http_example/main.dart';
import 'package:provider/provider.dart';

class ClimaView extends StatefulWidget {
  @override
  _ClimaViewState createState() => _ClimaViewState();
}
  class _ClimaViewState extends State<ClimaView> {
    String _resultado = '';
  
  void buscarClima(String cidade) async {
    const API_KEY = '53d51d81e9ae45c3830223832251908';
    final url = Uri.parse(
      'https://api.weatherapi.com/v1/current.json?key=$API_KEY&q=$cidade&lang=pt',
    );

    final resposta = await http.get(url);

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(resposta.body);
      final temp = dados['current']['temp_c'];
      final condicao = dados['current']['condition']['text'];     

      setState(() {
        _resultado =
            'Cidade: $cidade, Temperatura: $temp°C, Condição: $condicao';
      });
    } else {
      if (kDebugMode) {
        print('Erro na requisição: ${resposta.statusCode}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<ClimaViewmodel>(context);

    return Scaffold(
      body: Column(
        children: [
          TextField(
            onChanged: viewModel.updateCidade,
            decoration: InputDecoration(labelText: 'Cidade'),
          ),
          ElevatedButton(
            onPressed: viewModel.isValid()
                ? () => buscarClima(viewModel.cidade)
                : null,
            child: Text('Buscar'),
          ),
          Text(_resultado),
        ],
      ),
    );
  }
  
}
