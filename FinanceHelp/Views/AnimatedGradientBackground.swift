//
//  AnimatedGradientBackground.swift
//  FinanceHelp
//
//  Created by Дэвид Кихтенко on 18.06.2026.
//

import SwiftUI

// MARK: - Animated Gradient Background
struct AnimatedGradientBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var start: UnitPoint = .topLeading
    @State private var end: UnitPoint = .bottomTrailing

    private var colors: [Color] {
        if colorScheme == .dark {
            return [
                Color(red: 0.10, green: 0.12, blue: 0.20),
                Color(red: 0.18, green: 0.10, blue: 0.22),
                Color(red: 0.08, green: 0.18, blue: 0.16),
                Color(red: 0.12, green: 0.12, blue: 0.12)
            ]
        } else {
            return [
                Color(red: 0.78, green: 0.90, blue: 1.00),
                Color(red: 0.95, green: 0.78, blue: 1.00),
                Color(red: 0.74, green: 1.00, blue: 0.88),
                Color(red: 1.00, green: 0.90, blue: 0.72)
            ]
        }
    }

    var body: some View {
        LinearGradient(colors: colors, startPoint: start, endPoint: end)
            .overlay(
                Color(.systemGroupedBackground)
                    .opacity(colorScheme == .dark ? 0.35 : 0.55)
            )
            .onAppear {
                withAnimation(.easeInOut(duration: 18).repeatForever(autoreverses: true)) {
                    start = .bottomTrailing
                    end = .topLeading
                }
            }
            .onChange(of: colorScheme) { _, _ in
                start = .topLeading
                end = .bottomTrailing
                withAnimation(.easeInOut(duration: 18).repeatForever(autoreverses: true)) {
                    start = .bottomTrailing
                    end = .topLeading
                }
            }
    }
}
