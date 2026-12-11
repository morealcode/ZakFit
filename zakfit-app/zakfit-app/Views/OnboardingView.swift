//
//  ObjectifsView.swift
//  zakfit-app
//
//  Created by morealcode on 11/12/2026.
//

import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var page = 0

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()

                if page < 2 {
                    Button("Passer", action: onFinish)
                        .foregroundStyle(ZakFitColors.accent)
                }
            }
            .frame(height: 32)

            Text("ZakFit")
                .font(.largeTitle.bold())
                .foregroundStyle(ZakFitColors.accent)

            TabView(selection: $page) {
                contenu(
                    symbole: "fork.knife",
                    titre: "Suivez votre alimentation",
                    description: "Enregistrez vos repas et consultez vos apports nutritionnels."
                )
                .tag(0)

                contenu(
                    symbole: "figure.walk",
                    titre: "Gardez une trace de vos activités",
                    description: "Notez vos séances, leur durée et les calories brûlées."
                )
                .tag(1)

                contenu(
                    symbole: "chart.bar.xaxis",
                    titre: "Progressez à votre rythme",
                    description: "Consultez votre tableau de bord et suivez vos objectifs."
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            Button {
                if page < 2 {
                    withAnimation {
                        page += 1
                    }
                } else {
                    onFinish()
                }
            } label: {
                Text(page < 2 ? "Continuer" : "Commencer")
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(
                        ZakFitColors.accent,
                        in: RoundedRectangle(cornerRadius: 16)
                    )
            }
        }
        .padding(24)
        .background(ZakFitColors.background.ignoresSafeArea())
    }

    private func contenu(
        symbole: String,
        titre: String,
        description: String
    ) -> some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: symbole)
                .font(.system(size: 48, weight: .medium))
                .foregroundStyle(ZakFitColors.accent)
                .frame(width: 120, height: 120)
                .background(
                    ZakFitColors.peach,
                    in: RoundedRectangle(cornerRadius: 36)
                )

            Text(titre)
                .font(.title.bold())
                .multilineTextAlignment(.center)
                .foregroundStyle(.primary)

            Text(description)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(ZakFitColors.secondaryText)
                .padding(.horizontal, 12)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 8)
    }
}

#Preview {
    OnboardingView(onFinish: {})
}
