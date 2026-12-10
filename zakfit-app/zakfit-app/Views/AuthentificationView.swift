//
//  AuthentificationView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct AuthentificationView: View {
    @Environment(SessionStore.self) private var session
    @State private var viewModel = AuthViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 40) {
                    marque

                    formulaire
                }
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 24)
                .padding(.top, 48)
                .padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
            .background(ZakFitColors.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var marque: some View {
        VStack(spacing: 12) {
            Text("ZF")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(width: 84, height: 84)
                .background(
                    ZakFitColors.accent,
                    in: RoundedRectangle(cornerRadius: 26)
                )
                .shadow(color: ZakFitColors.accent.opacity(0.2), radius: 14, y: 8)

            Text("ZakFit")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(Color.primary)

            Text("Votre suivi santé au quotidien")
                .font(.body)
                .foregroundStyle(ZakFitColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }

    private var formulaire: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.estEnInscription ? "CRÉER UN COMPTE" : "BIENVENUE")
                    .font(.caption.bold())
                    .tracking(1.5)
                    .foregroundStyle(ZakFitColors.accent)

                Text(viewModel.estEnInscription ? "Inscription" : "Connexion")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(Color.primary)

                Text(
                    viewModel.estEnInscription
                        ? "Renseignez vos informations pour commencer."
                        : "Connectez-vous pour accéder à votre suivi."
                )
                .font(.subheadline)
                .foregroundStyle(ZakFitColors.secondaryText)
                .padding(.top, 2)
            }

            VStack(spacing: 18) {
                if viewModel.estEnInscription {
                    HStack(alignment: .top, spacing: 12) {
                        champTexte(
                            "Prénom",
                            placeholder: "Zak",
                            text: $viewModel.prenom,
                            contentType: .givenName
                        )

                        champTexte(
                            "Nom",
                            placeholder: "Martin",
                            text: $viewModel.nom,
                            contentType: .familyName
                        )
                    }
                }

                champTexte(
                    "Adresse email",
                    placeholder: "nom@exemple.fr",
                    text: $viewModel.email,
                    contentType: .emailAddress,
                    estEmail: true
                )

                champMotDePasse(
                    "Mot de passe",
                    placeholder: "8 caractères minimum",
                    text: $viewModel.motDePasse,
                    contentType: viewModel.estEnInscription ? .newPassword : .password
                )

                if viewModel.estEnInscription {
                    champMotDePasse(
                        "Confirmation du mot de passe",
                        placeholder: "Répétez le mot de passe",
                        text: $viewModel.confirmationMotDePasse,
                        contentType: .newPassword
                    )
                }
            }

            if let erreur = viewModel.erreur {
                Text(erreur)
                    .font(.subheadline)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                Task {
                    await viewModel.envoyer(avec: session)
                }
            } label: {
                HStack {
                    Spacer()

                    if viewModel.chargement {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text(viewModel.estEnInscription ? "Créer mon compte" : "Se connecter")
                            .fontWeight(.semibold)
                    }

                    Spacer()
                }
                .foregroundStyle(.white)
                .frame(height: 58)
                .background(
                    ZakFitColors.accent,
                    in: RoundedRectangle(cornerRadius: 16)
                )
                .shadow(color: ZakFitColors.accent.opacity(0.2), radius: 10, y: 5)
            }
            .disabled(viewModel.chargement)

            Button {
                viewModel.changerMode()
            } label: {
                Text(
                    viewModel.estEnInscription
                        ? "Déjà un compte ? Se connecter"
                        : "Pas encore de compte ? S’inscrire"
                )
                .font(.subheadline.weight(.semibold))
                .underline()
                .foregroundStyle(ZakFitColors.accent)
                .frame(maxWidth: .infinity)
                .padding(.top, 2)
            }
            .disabled(viewModel.chargement)
        }
        .padding(24)
        .background(.white, in: RoundedRectangle(cornerRadius: 26))
        .overlay {
            RoundedRectangle(cornerRadius: 26)
                .stroke(ZakFitColors.fieldBorder.opacity(0.6), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.06), radius: 22, y: 10)
    }

    private func champTexte(
        _ titre: String,
        placeholder: String,
        text: Binding<String>,
        contentType: UITextContentType,
        estEmail: Bool = false
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titre)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.primary)

            TextField(placeholder, text: text)
                .textContentType(contentType)
                .keyboardType(estEmail ? .emailAddress : .default)
                .textInputAutocapitalization(estEmail ? .never : .words)
                .autocorrectionDisabled(estEmail)
                .padding(.horizontal, 16)
                .frame(height: 58)
                .background(
                    ZakFitColors.background.opacity(0.45),
                    in: RoundedRectangle(cornerRadius: 15)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(ZakFitColors.fieldBorder, lineWidth: 1)
                }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func champMotDePasse(
        _ titre: String,
        placeholder: String,
        text: Binding<String>,
        contentType: UITextContentType
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titre)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.primary)

            SecureField(placeholder, text: text)
                .textContentType(contentType)
                .textInputAutocapitalization(.never)
                .padding(.horizontal, 16)
                .frame(height: 58)
                .background(
                    ZakFitColors.background.opacity(0.45),
                    in: RoundedRectangle(cornerRadius: 15)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(ZakFitColors.fieldBorder, lineWidth: 1)
                }
        }
    }
}

#Preview("Connexion") {
    AuthentificationView()
        .environment(SessionStore.previewDeconnecte)
}
