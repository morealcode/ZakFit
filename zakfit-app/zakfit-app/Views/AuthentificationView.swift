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
            Form {
                if viewModel.estEnInscription {
                    Section("Informations personnelles") {
                        TextField("Nom", text: $viewModel.nom)
                            .textContentType(.familyName)

                        TextField("Prénom", text: $viewModel.prenom)
                            .textContentType(.givenName)
                    }
                }

                Section("Identifiants") {
                    TextField("Email", text: $viewModel.email)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    SecureField("Mot de passe", text: $viewModel.motDePasse)
                        .textContentType(
                            viewModel.estEnInscription ? .newPassword : .password
                        )

                    if viewModel.estEnInscription {
                        SecureField(
                            "Confirmer le mot de passe",
                            text: $viewModel.confirmationMotDePasse
                        )
                        .textContentType(.newPassword)
                    }
                }

                if let erreur = viewModel.erreur {
                    Text(erreur)
                        .foregroundStyle(.red)
                }

                Section {
                    Button {
                        Task {
                            await viewModel.envoyer(avec: session)
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if viewModel.chargement {
                                ProgressView()
                            } else {
                                Text(viewModel.estEnInscription ? "Créer mon compte" : "Se connecter")
                            }
                            Spacer()
                        }
                    }
                    .disabled(viewModel.chargement)

                    Button(
                        viewModel.estEnInscription
                            ? "J’ai déjà un compte"
                            : "Créer un compte"
                    ) {
                        viewModel.changerMode()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle(viewModel.estEnInscription ? "Inscription" : "Connexion")
        }
    }
}
