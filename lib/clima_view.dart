import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:http_example/clima_viewmodel.dart';
import 'package:http_example/main.dart';
import 'package:provider/provider.dart';
import 'package:weather_icons/weather_icons.dart';
import 'package:geolocator/geolocator.dart';

class ClimaView extends StatefulWidget {
  @override
  _ClimaViewState createState() => _ClimaViewState();
}

class _ClimaViewState extends State<ClimaView> {
  String _resultado = '';
  String condicao = '';
  String _cidadePadrao = '';

  Future<void> _obterCidadePadrao() async {
    final position = await Geolocator.getCurrentPosition(locationSettings: LocationSettings(accuracy: LocationAccuracy.high));
    final cidade = await placemarkFromCoordinates(position.latitude, position.longitude);
    setState(() {
    _cidadePadrao = cidade[0].locality ?? '';
  });
  }

  @override
  void initState() {
    super.initState();
    _obterCidadePadrao();
  }

  void buscarClima(String cidade) async {
    const API_KEY = '53d51d81e9ae45c3830223832251908';
    final url = Uri.parse(
      'https://api.weatherapi.com/v1/current.json?key=$API_KEY&q=$cidade&lang=pt',
    );

    final resposta = await http.get(url);

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(resposta.body);
      final temp = dados['current']['temp_c'];
      condicao = dados['current']['condition']['text'];
      final sensacaoTermica = dados['current']['feelslike_c'];
      final velocidadeVento = dados['current']['wind_kph'];

      setState(() {
        _resultado =
            'Cidade: $cidade, Temperatura: $temp°C, Condição: $condicao, Sensação Térmica: $sensacaoTermica°C, Velocidade do Vento: $velocidadeVento km/h';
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

    IconData getWeatherIcon(String condicao) {
      if (condicao == 'Chuva' || condicao == 'Chuva moderada') {
        return WeatherIcons.rain;
      } else if (condicao == 'Parcialmente nublado' || condicao == 'Nublado') {
        return WeatherIcons.cloudy;
      } else if (condicao == 'Sol' || condicao == 'Céu limpo') {
        return WeatherIcons.day_sunny;
      } else if (condicao == 'Neve') {
        return WeatherIcons.snow;
      } else {
        return WeatherIcons.day_sunny;
      }
    }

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
          Icon(getWeatherIcon(condicao)),
        ],
      ),
    );
  }
}
