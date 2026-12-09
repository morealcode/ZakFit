//
//  ProfilView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI
import UIKit

struct ProfilView: View {
    @Environment(SessionStore.self) private var session
    @State private var viewModel: ProfileViewModel

    init(previewProfil: ProfilDTO? = nil) {
        _viewModel = State(
            initialValue: ProfileViewModel(previewProfil: previewProfil)
        )
    }

    @State private var afficherMotDePasseActuel = false
    @State private var afficherNouveauMotDePasse = false
    @State private var afficherConfirmation = false

    private var initiales: String {
        let premiere = viewModel.prenom.first.map(String.init) ?? ""
        let derniere = viewModel.nom.first.map(String.init) ?? ""
        return (premiere + derniere).uppercased()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                enTete

                carteUtilisateur

                carteProfil

                carteMotDePasse

                lienObjectifs

                boutonDeconnexion
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 28)
        }
        .background(ZakFitColors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.load()
        }
    }

    private var enTete: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Profil")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.primary)

            Text("Informations personnelles")
                .font(.title3)
                .foregroundStyle(ZakFitColors.secondaryText)
        }
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var carteUtilisateur: some View {
        HStack(spacing: 16) {
            Text(initiales.isEmpty ? "?" : initiales)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(width: 72, height: 72)
                .background(ZakFitColors.accent, in: Circle())

            VStack(alignment: .leading, spacing: 5) {
                Text("\(viewModel.prenom) \(viewModel.nom)")
                    .font(.title3.bold())
                    .foregroundStyle(.primary)

                Text(viewModel.email)
                    .font(.subheadline)
                    .foregroundStyle(ZakFitColors.secondaryText)
            }

            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ZakFitColors.peach, in: RoundedRectangle(cornerRadius: 22))
    }

    private var carteProfil: some View {
        VStack(alignment: .leading, spacing: 18) {
            titreSection(surtitre: "VOS INFORMATIONS", titre: "Profil")

            HStack(spacing: 12) {
                champ(
                    "Prénom",
                    texte: $viewModel.prenom,
                    contenu: .givenName
                )

                champ(
                    "Nom",
                    texte: $viewModel.nom,
                    contenu: .familyName
                )
            }

            champ(
                "Adresse email",
                texte: $viewModel.email,
                contenu: .emailAddress,
                capitalisation: .never,
                clavier: .emailAddress
            )
            .autocorrectionDisabled()

            HStack(spacing: 12) {
                champ(
                    "Taille (cm) — facultatif",
                    texte: $viewModel.taille,
                    clavier: .decimalPad
                )

                champ(
                    "Poids (kg) — facultatif",
                    texte: $viewModel.poids,
                    clavier: .decimalPad
                )
            }

            if let erreur = viewModel.erreur {
                texteEtat(erreur, couleur: .red)
            }

            if let message = viewModel.messageSucces {
                texteEtat(message, couleur: .green)
            }

            Button {
                Task {
                    await viewModel.saveProfile(session: session)
                }
            } label: {
                HStack {
                    if viewModel.chargement {
                        ProgressView()
                            .tint(ZakFitColors.accent)
                    } else {
                        Text("Enregistrer les modifications")
                            .fontWeight(.semibold)
                    }
                }
                .foregroundStyle(ZakFitColors.accent)
                .padding(.horizontal, 20)
                .frame(minHeight: 54)
                .background(ZakFitColors.peach, in: RoundedRectangle(cornerRadius: 16))
            }
            .disabled(viewModel.chargement)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(ZakFitColors.background, lineWidth: 1)
        }
    }

    private var carteMotDePasse: some View {
        VStack(alignment: .leading, spacing: 16) {
            titreSection(surtitre: "SÉCURITÉ", titre: "Modifier le mot de passe")

            champMotDePasse(
                "Mot de passe actuel",
                texte: $viewModel.motDePasseActuel,
                visible: $afficherMotDePasseActuel
            )

            champMotDePasse(
                "Nouveau mot de passe",
                texte: $viewModel.nouveauMotDePasse,
                visible: $afficherNouveauMotDePasse
            )

            Text("Le nouveau mot de passe doit contenir au moins 8 caractères.")
                .font(.subheadline)
                .foregroundStyle(ZakFitColors.secondaryText)

            champMotDePasse(
                "Confirmer le nouveau mot de passe",
                texte: $viewModel.confirmationMotDePasse,
                visible: $afficherConfirmation
            )

            Button {
                Task {
                    await viewModel.changePassword(session: session)
                }
            } label: {
                HStack {
                    if viewModel.chargement {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Modifier le mot de passe")
                            .fontWeight(.semibold)
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(
                    peutModifierMotDePasse ? ZakFitColors.accent : Color.gray.opacity(0.25),
                    in: RoundedRectangle(cornerRadius: 16)
                )
            }
            .disabled(!peutModifierMotDePasse || viewModel.chargement)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(ZakFitColors.background, lineWidth: 1)
        }
    }

    private var lienObjectifs: some View {
        NavigationLink {
            ObjectifsView()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "waveform.path.ecg")
                    .font(.title3)
                    .foregroundStyle(ZakFitColors.accent)
                    .frame(width: 58, height: 58)
                    .background(ZakFitColors.peach.opacity(0.45), in: RoundedRectangle(cornerRadius: 18))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Mes objectifs")
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text("Calories et activité physique")
                        .font(.subheadline)
                        .foregroundStyle(ZakFitColors.secondaryText)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.headline)
                    .foregroundStyle(ZakFitColors.secondaryText)
            }
            .padding(16)
            .background(.white, in: RoundedRectangle(cornerRadius: 22))
        }
        .buttonStyle(.plain)
    }

    private var boutonDeconnexion: some View {
        Button(role: .destructive) {
            session.deconnecter()
        } label: {
            Text("Se déconnecter")
                .fontWeight(.semibold)
                .foregroundStyle(Color(red: 0.52, green: 0.23, blue: 0.19))
                .padding(.horizontal, 20)
                .frame(minHeight: 54)
                .background(
                    Color(red: 0.97, green: 0.89, blue: 0.87),
                    in: RoundedRectangle(cornerRadius: 16)
                )
        }
    }

    private var peutModifierMotDePasse: Bool {
        !viewModel.motDePasseActuel.isEmpty
            && viewModel.nouveauMotDePasse.count >= 8
            && viewModel.nouveauMotDePasse == viewModel.confirmationMotDePasse
    }

    private func titreSection(surtitre: String, titre: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(surtitre)
                .font(.caption.weight(.bold))
                .tracking(1.4)
                .foregroundStyle(ZakFitColors.accent)

            Text(titre)
                .font(.title3.bold())
                .foregroundStyle(.primary)
        }
    }

    private func champ(
        _ titre: String,
        texte: Binding<String>,
        contenu: UITextContentType? = nil,
        capitalisation: TextInputAutocapitalization = .words,
        clavier: UIKeyboardType = .default
    ) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(titre)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ZakFitColors.secondaryText)

            TextField(titre, text: texte)
                .textContentType(contenu)
                .textInputAutocapitalization(capitalisation)
                .keyboardType(clavier)
                .padding(.horizontal, 14)
                .frame(minHeight: 54)
                .background(.white, in: RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color(red: 0.87, green: 0.83, blue: 0.79), lineWidth: 1)
                }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func champMotDePasse(
        _ titre: String,
        texte: Binding<String>,
        visible: Binding<Bool>
    ) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(titre)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ZakFitColors.secondaryText)

            HStack {
                Group {
                    if visible.wrappedValue {
                        TextField(titre, text: texte)
                    } else {
                        SecureField(titre, text: texte)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

                Button(visible.wrappedValue ? "Masquer" : "Afficher") {
                    visible.wrappedValue.toggle()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ZakFitColors.accent)
                .underline()
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 54)
            .background(.white, in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color(red: 0.87, green: 0.83, blue: 0.79), lineWidth: 1)
            }
        }
    }

    private func texteEtat(_ texte: String, couleur: Color) -> some View {
        Text(texte)
            .font(.subheadline)
            .foregroundStyle(couleur)
    }
}

#Preview("Profil") {
    NavigationStack {
        ProfilView(
            previewProfil: ProfilDTO(
                id: UUID(),
                nom: "Martin",
                prenom: "Zak",
                email: "zak.martin@exemple.fr",
                tailleCm: 178,
                poidsKg: 74
            )
        )
    }
    .environment(SessionStore.previewConnecte)
}
