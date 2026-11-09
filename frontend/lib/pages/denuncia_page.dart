import 'package:flutter/material.dart';

import '../services/api_service.dart';

class DenunciaPage extends StatefulWidget {
  final int usuarioId;
  final int? veiculoId;
  final String? placaInicial;

  const DenunciaPage({
    super.key,
    required this.usuarioId,
    this.veiculoId,
    this.placaInicial,
  });

  @override
  State<DenunciaPage> createState() => _DenunciaPageState();
}

class _DenunciaPageState extends State<DenunciaPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _placaController;
  final _descricaoController = TextEditingController();
  final ApiService _api = ApiService();

  static const Map<String, String> _tipos = {
    'GOLPE_ANUNCIO_FALSO': 'Golpe de anúncio falso',
    'PAGAMENTO_ANTECIPADO': 'Pagamento antecipado',
    'CLONAGEM_VEICULO': 'Clonagem de veículo',
    'DOCUMENTO_FALSO': 'Documento falso',
    'ADULTERACAO_KM': 'Adulteração de quilometragem',
    'VEICULO_ROUBADO': 'Veículo roubado',
    'OUTRO': 'Outro',
  };

  String? _tipo;
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    _placaController = TextEditingController(text: widget.placaInicial ?? '');
  }

  @override
  void dispose() {
    _placaController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _enviar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _carregando = true);
    try {
      await _api.criarDenuncia(
        usuarioId: widget.usuarioId,
        veiculoId: widget.veiculoId,
        placa: _placaController.text,
        tipo: _tipo!,
        descricao: _descricaoController.text,
      );
      if (!mounted) return;
      _mostrarMensagem('Denúncia registrada com sucesso!');
      Navigator.of(context).pop();
    } catch (e) {
      _mostrarMensagem(ApiService.mensagemDeErro(e));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar denúncia')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Denuncie golpes envolvendo automóveis. '
                'Sua denúncia ficará pendente até ser analisada.',
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _placaController,
                textCapitalization: TextCapitalization.characters,
                maxLength: 8,
                decoration: const InputDecoration(
                  labelText: 'Placa do veículo',
                  hintText: 'ABC1D23',
                  counterText: '',
                ),
                validator: (valor) {
                  final placa = (valor ?? '')
                      .trim()
                      .toUpperCase()
                      .replaceAll('-', '')
                      .replaceAll(' ', '');
                  if (!RegExp(r'^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$').hasMatch(placa)) {
                    return 'Placa inválida. Use ABC1234 ou ABC1D23.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _tipo,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Tipo de golpe'),
                items: _tipos.entries
                    .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                    .toList(),
                onChanged: (valor) => setState(() => _tipo = valor),
                validator: (valor) => valor == null ? 'Escolha o tipo.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descricaoController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  hintText: 'Conte o que aconteceu (mínimo de 20 caracteres)',
                  alignLabelWithHint: true,
                ),
                validator: (valor) {
                  if ((valor ?? '').trim().length < 20) {
                    return 'Descreva com pelo menos 20 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _carregando ? null : _enviar,
                child: _carregando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Enviar denúncia'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
