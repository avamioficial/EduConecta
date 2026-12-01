import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Ingreso de respaldo con correo y contraseña.
/// Si todo sale bien, devuelve el nombre del usuario.
class IngresoCorreoPage extends StatefulWidget {
  const IngresoCorreoPage({super.key});

  @override
  State<IngresoCorreoPage> createState() => _IngresoCorreoPageState();
}

class _IngresoCorreoPageState extends State<IngresoCorreoPage> {
  final _formKey = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _cargando = false;
  bool _ocultar = true;

  @override
  void dispose() {
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  void _mensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _cargando = true);
    try {
      final cliente = Supabase.instance.client;
      final respuesta = await cliente.auth.signInWithPassword(
        email: _correo.text.trim().toLowerCase(),
        password: _clave.text,
      );
      final usuario = respuesta.user;
      if (usuario == null) {
        throw AuthException('No se pudo iniciar la sesión');
      }
      final fila = await cliente
          .from('usuarios')
          .select('nombre')
          .eq('id', usuario.id)
          .single();
      if (!mounted) return;
      Navigator.of(context).pop(fila['nombre'] as String);
    } on AuthException catch (e) {
      if (!mounted) return;
      final texto = e.message.toLowerCase().contains('invalid')
          ? 'Correo o contraseña incorrectos'
          : 'No se pudo iniciar la sesión: ${e.message}';
      _mensaje(texto);
    } catch (e) {
      if (!mounted) return;
      _mensaje('Error inesperado: $e');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entrar con correo')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _correo,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                        labelText: 'Correo', border: OutlineInputBorder()),
                    validator: (v) {
                      final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch((v ?? '').trim());
                      return ok ? null : 'Correo no válido';
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _clave,
                    obscureText: _ocultar,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _ocultar ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () => setState(() => _ocultar = !_ocultar),
                      ),
                    ),
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Escribe tu contraseña'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _cargando ? null : _entrar,
                    child: _cargando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Entrar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}