import Foundation
import Vapor
import Fluent

struct SeedAlimentsCommand: AsyncCommand {
    struct Signature: CommandSignature {}

    var help: String {
        "Ajoute des aliments de démonstration dans la base."
    }

    private struct AlimentSeed {
        let nom: String
        let calories: Decimal
        let proteines: Decimal
        let glucides: Decimal
        let lipides: Decimal
    }

    // Valeurs arrondies pour 100 g. Les formes crues et cuites sont
    // distinguées lorsque leur composition varie significativement.
    private static let catalogue = """
    Flocons d’avoine secs;372;13.5;58.7;7.0
    Riz blanc cru;360;7.1;79.0;0.7
    Riz blanc cuit;130;2.7;28.0;0.3
    Riz complet cru;370;7.5;77.0;2.7
    Riz complet cuit;123;2.7;25.6;1.0
    Pâtes blanches sèches;371;13.0;75.0;1.5
    Pâtes blanches cuites;158;5.8;30.9;0.9
    Pâtes complètes sèches;348;13.0;65.0;2.5
    Quinoa cru;368;14.1;64.2;6.1
    Quinoa cuit;120;4.4;21.3;1.9
    Semoule de couscous sèche;376;12.8;77.4;0.6
    Semoule de couscous cuite;112;3.8;23.2;0.2
    Boulgour cuit;83;3.1;18.6;0.2
    Semoule de blé sèche;360;12.0;73.0;1.0
    Pain blanc;265;8.5;49.0;3.2
    Pain complet;247;13.0;41.0;4.2
    Baguette;289;9.0;56.0;1.5
    Pain de seigle;259;8.5;48.0;3.3
    Pain de mie;270;8.0;50.0;4.0
    Tortilla de blé;310;8.0;52.0;8.0
    Pomme de terre crue;77;2.0;17.0;0.1
    Pomme de terre bouillie;87;1.9;20.0;0.1
    Patate douce cuite;90;2.0;20.0;0.2
    Frites;312;3.4;41.0;15.0
    Corn-flakes;357;7.5;84.0;0.4
    Muesli nature;370;10.0;64.0;7.0
    Blanc de poulet cuit;165;31.0;0.0;3.6
    Blanc de dinde cuit;135;29.0;0.0;1.6
    Steak de bœuf grillé;180;26.0;0.0;8.0
    Bœuf haché 15 % MG;215;26.0;0.0;15.0
    Bœuf haché 5 % MG;137;21.0;0.0;5.0
    Côte de porc cuite;231;27.0;0.0;14.0
    Filet mignon de porc cuit;143;26.0;0.0;3.5
    Jambon blanc;145;21.0;1.0;6.0
    Bacon grillé;541;37.0;1.0;42.0
    Magret de canard cuit;250;26.0;0.0;15.0
    Cuisse de poulet rôtie;215;27.0;0.0;11.0
    Saumon cuit;206;22.0;0.0;12.0
    Thon au naturel égoutté;116;26.0;0.0;0.8
    Cabillaud cuit;82;18.0;0.0;0.7
    Sardines en conserve égouttées;208;25.0;0.0;11.0
    Maquereau cuit;262;24.0;0.0;18.0
    Crevettes cuites;99;24.0;0.2;0.3
    Colin cuit;90;19.0;0.0;1.0
    Œuf entier;155;13.0;1.1;11.0
    Blanc d’œuf;52;11.0;0.7;0.2
    Tofu nature;144;17.0;3.0;9.0
    Pois chiches cuits;164;8.9;27.4;2.6
    Lentilles cuites;116;9.0;20.0;0.4
    Haricots rouges cuits;127;8.7;22.8;0.5
    Haricots blancs cuits;139;9.7;25.0;0.4
    Pois cassés cuits;118;8.3;21.1;0.4
    Lait écrémé;34;3.4;5.0;0.1
    Lait demi-écrémé;46;3.3;4.8;1.6
    Lait entier;64;3.3;4.7;3.6
    Yaourt nature;60;3.5;4.7;3.3
    Yaourt grec nature 2 % MG;73;10.0;3.9;2.0
    Fromage blanc 3 % MG;75;8.0;4.0;3.0
    Skyr nature;63;11.0;4.0;0.2
    Cottage cheese;98;11.0;3.4;4.3
    Cheddar;403;25.0;1.3;33.0
    Emmental;380;28.0;0.0;29.0
    Mozzarella;280;28.0;3.0;17.0
    Parmesan;431;38.0;4.0;29.0
    Feta;264;14.0;4.0;21.0
    Comté;410;28.0;0.0;34.0
    Beurre;717;0.9;0.1;81.0
    Crème fraîche 30 % MG;292;2.1;3.0;30.0
    Yaourt aux fruits;100;4.0;15.0;2.5
    Tomate;18;0.9;3.9;0.2
    Concombre;15;0.7;3.6;0.1
    Laitue;15;1.4;2.9;0.2
    Carotte;41;0.9;9.6;0.2
    Brocoli cuit;35;2.4;7.2;0.4
    Chou-fleur cuit;25;1.9;5.0;0.3
    Épinards crus;23;2.9;3.6;0.4
    Courgette;17;1.2;3.1;0.3
    Poivron rouge;31;1.0;6.0;0.3
    Oignon;40;1.1;9.3;0.1
    Ail;149;6.4;33.0;0.5
    Champignons de Paris;22;3.1;3.3;0.3
    Haricots verts cuits;31;1.8;7.0;0.2
    Aubergine;25;1.0;6.0;0.2
    Avocat;160;2.0;8.5;14.7
    Maïs doux cuit;96;3.4;21.0;0.5
    Chou blanc;25;1.3;6.0;0.1
    Asperges;20;2.2;3.9;0.1
    Betterave cuite;44;1.7;10.0;0.2
    Céleri branche;16;0.7;3.0;0.2
    Poireau cuit;31;1.5;7.0;0.3
    Pomme;52;0.3;13.8;0.2
    Banane;89;1.1;22.8;0.3
    Orange;47;0.9;11.8;0.1
    Poire;57;0.4;15.2;0.1
    Fraise;32;0.7;7.7;0.3
    Raisin;69;0.7;18.1;0.2
    Myrtille;57;0.7;14.5;0.3
    Framboise;52;1.2;11.9;0.7
    Ananas;50;0.5;13.1;0.1
    Mangue;60;0.8;15.0;0.4
    Kiwi;61;1.1;14.7;0.5
    Pêche;39;0.9;9.5;0.3
    Melon;34;0.8;8.2;0.2
    Pastèque;30;0.6;7.6;0.2
    Citron;29;1.1;9.3;0.3
    Dattes séchées;282;2.5;75.0;0.4
    Raisins secs;299;3.1;79.0;0.5
    Figues séchées;249;3.3;64.0;0.9
    Prune;46;0.7;11.4;0.3
    Cerises;63;1.1;16.0;0.2
    Clémentine;47;0.9;12.0;0.2
    Pamplemousse;42;0.8;10.7;0.1
    Amandes;579;21.0;22.0;50.0
    Noix;654;15.0;14.0;65.0
    Cacahuètes;567;26.0;16.0;49.0
    Noisettes;628;15.0;17.0;61.0
    Noix de cajou;553;18.0;30.0;44.0
    Graines de chia;486;17.0;42.0;31.0
    Graines de tournesol;584;21.0;20.0;51.0
    Huile d’olive;884;0.0;0.0;100.0
    Huile de colza;884;0.0;0.0;100.0
    Huile de tournesol;884;0.0;0.0;100.0
    Miel;304;0.3;82.0;0.0
    Sucre blanc;387;0.0;100.0;0.0
    Chocolat noir 70 %;598;8.0;46.0;43.0
    Chocolat au lait;535;7.6;59.0;30.0
    Croissant;406;8.2;45.0;21.0
    Petit-beurre;448;7.0;72.0;13.0
    Pizza margherita;266;11.0;33.0;10.0
    """

    func run(using context: CommandContext, signature: Signature) async throws {
        let aliments = try Self.decoderCatalogue()
        let database = context.application.db

        let alimentsExistants = try await Aliment.query(on: database).all()
        var nomsExistants = Set(alimentsExistants.map(\.nom))

        var ajoutes = 0
        var dejaPresents = 0

        for seed in aliments {
            guard nomsExistants.insert(seed.nom).inserted else {
                dejaPresents += 1
                continue
            }

            let aliment = Aliment()
            aliment.nom = seed.nom
            aliment.caloriesPour100g = seed.calories
            aliment.proteinesPour100g = seed.proteines
            aliment.glucidesPour100g = seed.glucides
            aliment.lipidesPour100g = seed.lipides

            try await aliment.save(on: database)
            ajoutes += 1
        }

        context.console.print(
            "\(ajoutes) aliment(s) ajouté(s), \(dejaPresents) déjà présent(s)."
        )
    }

    private static func decoderCatalogue() throws -> [AlimentSeed] {
        let locale = Locale(identifier: "en_US_POSIX")

        return try catalogue
            .split(whereSeparator: { $0.isNewline })
            .map { ligne in
                let colonnes = ligne.split(
                    separator: ";",
                    omittingEmptySubsequences: false
                )

                guard colonnes.count == 5,
                      let calories = Decimal(
                          string: String(colonnes[1]),
                          locale: locale
                      ),
                      let proteines = Decimal(
                          string: String(colonnes[2]),
                          locale: locale
                      ),
                      let glucides = Decimal(
                          string: String(colonnes[3]),
                          locale: locale
                      ),
                      let lipides = Decimal(
                          string: String(colonnes[4]),
                          locale: locale
                      ) else {
                    throw Abort(
                        .internalServerError,
                        reason: "Ligne invalide dans le catalogue d’aliments : \(ligne)"
                    )
                }

                return AlimentSeed(
                    nom: String(colonnes[0]),
                    calories: calories,
                    proteines: proteines,
                    glucides: glucides,
                    lipides: lipides
                )
            }
    }
}