import Foundation

enum TypeRepas: String, Codable, Sendable {
    case petitDejeuner = "petit_dejeuner"
    case dejeuner
    case diner
    case collation
}

enum TypeActivite: String, Codable, Sendable {
    case cardio
    case musculation
    case yoga
    case marche
}

enum TypeObjectif: String, Codable, Sendable {
    case caloriesQuotidiennes = "calories_quotidiennes"
    case activitePhysique = "activite_physique"
}

enum UniteObjectif: String, Codable, Sendable {
    case kcalJour = "kcal_jour"
    case minutesSemaine = "minutes_semaine"
    case seancesSemaine = "seances_semaine"
    case kcalSemaine = "kcal_semaine"
}