//
//  CompletionView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI

struct CompletionView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showAnimation = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.green.opacity(0.3), Color.blue.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.2))
                        .frame(width: 200, height: 200)
                        .scaleEffect(showAnimation ? 1.2 : 0.8)
                        .animation(
                            Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                            value: showAnimation
                        )
                    
                    Circle()
                        .fill(Color.green)
                        .frame(width: 150, height: 150)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 80, weight: .bold))
                        .foregroundColor(.white)
                }
                .scaleEffect(showAnimation ? 1 : 0.5)
                .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showAnimation)
                
                VStack(spacing: 16) {
                    Text("Поздравляем!")
                        .font(.system(size: 36, weight: .bold))
                    
                    Text("Строительство успешно завершено")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    
                    Text("Все этапы пройдены и документы подписаны. Спасибо за то, что выбрали нас!")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                
                Spacer()
                
                Button(action: {
                    dismiss()
                }) {
                    Text("Вернуться на главную")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            showAnimation = true
        }
    }
}
