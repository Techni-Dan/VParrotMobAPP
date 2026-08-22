// Formatage des prix avec séparateur de milliers (ex: 15000 -> 15 000 €)
String formatPrice(double price) {
  String priceStr = price.toStringAsFixed(0);
  return '${priceStr.replaceAllBetweenDigits(' ')} €';
}

// Extension utilitaire sur les chaînes de caractères pour ajouter des espaces tous les 3 chiffres
extension StringExtension on String {
  String replaceAllBetweenDigits(String replaceWith) {
    return replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}$replaceWith',
    );
  }
}
