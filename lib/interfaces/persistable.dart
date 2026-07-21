/// Interface définissant le contrat de sérialisation/désérialisation.
/// Toute classe qui l'implémente doit fournir toJson().
abstract class JsonSerializable {
  Map<String, dynamic> toJson();
}