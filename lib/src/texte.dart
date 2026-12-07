const _avecAccents = 'àâäáãåçéèêëíìîïñóòôöõúùûüýÿœæ';
const _sansAccents = 'aaaaaaceeeeiiiinooooouuuuyyoa';

/// `'Fièvre'` donne `'fievre'` : minuscules, sans accents. Pour comparer
/// ce que tape l'utilisateur avec les titres.
String normaliser(String texte) {
  final buffer = StringBuffer();
  for (final c in texte.toLowerCase().split('')) {
    final i = _avecAccents.indexOf(c);
    buffer.write(i < 0 ? c : _sansAccents[i]);
  }
  return buffer.toString();
}
