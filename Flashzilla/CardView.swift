//
//  CardView.swift
//  Flashzilla
//
//  Created by Vitaliy Novichenko on 16.12.2025.
//

import SwiftUI

extension Shape {
    func fill(using offset: CGSize) -> some View {
        if offset.width == 0 {
            self.fill(.white)
        } else if offset.width < 0 {
            self.fill(.red)
        } else {
            self.fill(.green)
        }
    }
}

struct CardView: View {
    // Настройки доступности: различать без цвета и VoiceOver
    @Environment(\.accessibilityDifferentiateWithoutColor) var accessibilityDifferentiateWithoutColor
    @Environment(\.accessibilityVoiceOverEnabled) var accessibilityVoiceOverEnabled
    
    // Текущее смещение карточки (жест перетаскивания)
    @State private var offset = CGSize.zero
    // Показ ответа
    @State private var isShowingAnswer = false
    
    let card: Card
    // Колбэк для удаления карточки (когда свайп достаточно большой)
    var removal: ((Bool) -> Void)? = nil
    
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25)
                // Основная заливка: белая, но с уменьшением непрозрачности при смещении (если можно различать цвет)
                .fill(
                    accessibilityDifferentiateWithoutColor
                    ? .white
                    : .white
                        .opacity(1 - Double(abs(offset.width / 50)))
                )
                // Фоновая заливка для индикации правильного/неправильного свайпа
                .background(
                    accessibilityDifferentiateWithoutColor
                    ? nil
                    : RoundedRectangle(cornerRadius: 25)
                        .fill(using: offset)
                )
                .shadow(radius: 10)
            VStack {
                if accessibilityVoiceOverEnabled {
                    // Для VoiceOver показываем либо вопрос, либо ответ
                    Text(isShowingAnswer ? card.answer : card.prompt)
                } else {
                    Text(card.prompt)
                        .font(.largeTitle)
                        .foregroundStyle(.black)
                    if isShowingAnswer {
                        Text(card.answer)
                            .font(.title)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(20)
            .multilineTextAlignment(.center)
        }
        .frame(width: 450, height: 250)
        // Небольшой поворот при смещении
        .rotationEffect(.degrees(offset.width / 5.0))
        // Горизонтальное смещение усиливаем для визуального эффекта
        .offset(x: offset.width * 5)
        // Прозрачность меняется в зависимости от смещения
        .opacity(2 - Double(abs(offset.width / 50)))
        .accessibilityAddTraits(.isButton)
        // Жест перетаскивания: обновляем смещение, при большом — удаляем карточку
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    offset = gesture.translation
                }
                .onEnded({ _ in
                    if offset.width > 100 {
                        // Удалить карточку
                        removal?(false)
                    } else {
                        removal?(true)
                        offset = .zero
                    }
                })
        )
        // Тап — показать/скрыть ответ
        .onTapGesture {
            isShowingAnswer.toggle()
        }
        // Анимация для смещения
        .animation(.bouncy, value: offset)
    }
}

#Preview {
    CardView(card: .example)
}
