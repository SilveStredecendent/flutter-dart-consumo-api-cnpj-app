import 'dart:convert'; 
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:http/http.dart' as http; 

class Empresa {
  final String razaoSocial;
  final String nomeFantasia;
  final String municipio;
  final String uf;
  final String situacao;

  Empresa({
    required this.razaoSocial,
    required this.nomeFantasia,
    required this.municipio,
    required this.uf,
    required this.situacao,
  });

  factory Empresa.fromJson(Map<String, dynamic> json) {
    return Empresa(
      razaoSocial: json['razao_social'] ?? 'Não informado',
      nomeFantasia:
          (json['nome_fantasia'] != null &&
                  json['nome_fantasia'].toString().isNotEmpty)
              ? json['nome_fantasia']
              : 'Não informado',
      municipio: json['municipio'] ?? 'Não informado',
      uf: json['uf'] ?? '--',
      situacao: json['descricao_situacao_cadastral'] ?? 'Não informado',
    );
  }
}

class CnpjScreen extends StatefulWidget {
  const CnpjScreen({super.key});

  @override
  State<CnpjScreen> createState() => _CnpjScreenState();
}

class _CnpjScreenState extends State<CnpjScreen> {
  final TextEditingController _ctrl = TextEditingController();
  bool _carregando = false;
  String? _erro;
  Empresa? _empresa;

  @override
  void dispose() {
    _ctrl.dispose(); 
    super.dispose();
  }

  Future<void> _buscar() async {
    final cnpj = _ctrl.text.replaceAll(RegExp(r'\D'), '');

    if (cnpj.length != 14) {
      setState(() {
        _erro = 'O CNPJ deve ter 14 dígitos.';
        _empresa = null;
      });
      return;
    }

    setState(() {
      _carregando = true;
      _erro = null;
      _empresa = null;
    });

    try {
      final url = Uri.parse('https://brasilapi.com.br/api/cnpj/v1/$cnpj');
      final resposta = await http.get(url);

      if (resposta.statusCode == 200) {
        final json = jsonDecode(resposta.body) as Map<String, dynamic>;
        setState(() => _empresa = Empresa.fromJson(json));
      } else if (resposta.statusCode == 404) {
        setState(() => _erro = 'CNPJ não encontrado. Verifique o número.');
      } else {
        setState(() => _erro = 'Erro na API (código ${resposta.statusCode}).');
      }
    } on http.ClientException {
      setState(() => _erro = 'Sem conexão. Verifique sua internet.');
    } catch (e) {
      setState(() => _erro = 'Erro inesperado: $e');
    } finally {
      setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesquisa de CNPJ'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 19, 242, 30),
        foregroundColor: const Color.fromARGB(255, 255, 255, 255),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            TextField(
              controller: _ctrl,
              keyboardType: TextInputType.number,
              maxLength: 14,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                labelText: 'CNPJ (apenas números)',
                hintText: 'Ex: 00000000000191',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _carregando ? null : _buscar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 19, 242, 30),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: _carregando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Icon(Icons.search),
              label: Text(_carregando ? 'Consultando...' : 'Consultar'),
            ),
            const SizedBox(height: 24),
            if (_carregando)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(color: Color.fromARGB(255, 19, 242, 30)),
                    SizedBox(height: 12),
                    Text('Buscando dados...', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            if (_erro != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _erro!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_empresa != null) _buildCard(_empresa!),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(Empresa e) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dados da Empresa',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 19, 242, 30),
              ),
            ),
            const Divider(height: 24),
            _linha('Razão Social', e.razaoSocial),
            const SizedBox(height: 12),
            _linha('Nome Fantasia', e.nomeFantasia),
            const SizedBox(height: 12),
            _linha('Município / UF', '${e.municipio} / ${e.uf}'),
            const SizedBox(height: 12),
            _linha('Situação Cadastral', e.situacao),
          ],
        ),
      ),
    );
  }

  Widget _linha(String rotulo, String valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(valor,
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600)),
      ],
    );
  }
}