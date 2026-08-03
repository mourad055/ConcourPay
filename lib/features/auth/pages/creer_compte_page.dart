import 'package:flutter/material.dart';

const kGreen = Color(0xFF1B8A4A);

class CreerComptePage extends StatefulWidget {
  const CreerComptePage({super.key});

  @override
  State<CreerComptePage> createState() => _CreerComptePageState();
}

class _CreerComptePageState extends State<CreerComptePage> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _prenomsCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomsCtrl.dispose();
    _emailCtrl.dispose();
    _telCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 420,
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 20,
              )],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: kGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: const Text('CP', style: TextStyle(
                            color: Colors.white, fontSize: 12,
                            fontWeight: FontWeight.bold,
                          )),
                        ),
                        const SizedBox(width: 8),
                        RichText(text: const TextSpan(
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF111111)),
                          children: [
                            TextSpan(text: 'Concours'),
                            TextSpan(text: 'Pay', style: TextStyle(color: kGreen)),
                          ],
                        )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Text('Créer un compte', style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF111111),
                  )),
                  const SizedBox(height: 6),
                  const Text('Rejoignez la plateforme officielle.', style: TextStyle(
                    fontSize: 13, color: Color(0xFF666666),
                  )),
                  const SizedBox(height: 24),

                  // Nom & Prénoms
                  Row(children: [
                    Expanded(child: _buildField('Nom *', _nomCtrl, 'NGUEMA')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField('Prénoms *', _prenomsCtrl, 'Marie Claire')),
                  ]),

                  _buildField('Email *', _emailCtrl, 'votre@email.com',
                      keyboard: TextInputType.emailAddress),
                  _buildField('Téléphone *', _telCtrl, '6XX XXX XXX',
                      keyboard: TextInputType.phone),

                  // Mot de passe
                  const Text('Mot de passe *', style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF333333),
                  )),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: !_showPassword,
                    decoration: InputDecoration(
                      hintText: 'Min. 6 caractères',
                      hintStyle: const TextStyle(color: Color(0xFF999999), fontSize: 13),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFD0D0D0), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFD0D0D0), width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: kGreen, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      suffixIcon: IconButton(
                        icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility,
                            color: const Color(0xFF999999)),
                        onPressed: () => setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Requis';
                      if (val.length < 6) return 'Min. 6 caractères';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Bouton
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          // TODO: appel API register
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('CRÉER MON COMPTE',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Lien connexion
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 12, color: Color(0xFF666666)),
                          children: [
                            TextSpan(text: 'Déjà un compte ? '),
                            TextSpan(text: 'Se connecter',
                              style: TextStyle(color: kGreen, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, String hint,
      {TextInputType keyboard = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF333333),
        )),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: keyboard,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF999999), fontSize: 13),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD0D0D0), width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD0D0D0), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: kGreen, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          validator: (val) => val == null || val.isEmpty ? 'Requis' : null,
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}
