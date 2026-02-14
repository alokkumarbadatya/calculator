//
//  ContentView.swift
//  calculator
//
//  Created by alok kumar badatya on 14/02/26.
//

import SwiftUI
import Combine

struct CalculatorApp: App {
    var body: some Scene {
        WindowGroup {
            CalculatorView()
        }
    }
}


enum CalculatorButton: String {
    case zero = "0"
    case one = "1"
    case two = "2"
    case three = "3"
    case four = "4"
    case five = "5"
    case six = "6"
    case seven = "7"
    case eight = "8"
    case nine = "9"
    case decimal = "."
    case equals = "="
    case plus = "+"
    case minus = "−"
    case multiply = "×"
    case divide = "÷"
    case percent = "%"
    case negative = "+/−"
    case clear = "AC"
    case backspace = "⌫"
    
    var buttonColor: Color {
        switch self {
        case .clear, .backspace, .percent:
            return Color(red: 0.5, green: 0.5, blue: 0.5)
        case .divide, .multiply, .minus, .plus, .equals:
            return Color.orange
        default:
            return Color(red: 0.2, green: 0.2, blue: 0.2)
        }
    }
    
    var textColor: Color {
        switch self {
        case .clear, .backspace, .percent:
            return .white
        default:
            return .white
        }
    }
}

class CalculatorViewModel: ObservableObject {
    @Published var displayValue = "0"
    
    private var currentNumber: Double = 0
    private var previousNumber: Double = 0
    private var operation: CalculatorButton?
    private var isTyping = false
    
    func buttonTapped(_ button: CalculatorButton) {
        switch button {
        case .zero, .one, .two, .three, .four, .five, .six, .seven, .eight, .nine:
            if isTyping {
                if displayValue.count < 9 {
                    displayValue += button.rawValue
                }
            } else {
                displayValue = button.rawValue
                isTyping = true
            }
            
        case .decimal:
            if isTyping {
                if !displayValue.contains(".") && displayValue.count < 9 {
                    displayValue += "."
                }
            } else {
                displayValue = "0."
                isTyping = true
            }
            
        case .clear:
            displayValue = "0"
            currentNumber = 0
            previousNumber = 0
            operation = nil
            isTyping = false
            
        case .backspace:
            if isTyping && displayValue.count > 1 {
                displayValue.removeLast()
            } else {
                displayValue = "0"
                isTyping = false
            }
            
        case .negative:
            if let value = Double(displayValue) {
                currentNumber = -value
                displayValue = formatNumber(currentNumber)
            }
            
        case .percent:
            if let value = Double(displayValue) {
                currentNumber = value / 100
                displayValue = formatNumber(currentNumber)
            }
            
        case .plus, .minus, .multiply, .divide:
            if let value = Double(displayValue) {
                currentNumber = value
            }
            
            if let op = operation, isTyping {
                performOperation(op)
            }
            
            operation = button
            previousNumber = currentNumber
            isTyping = false
            
        case .equals:
            if let op = operation, let value = Double(displayValue) {
                currentNumber = value
                performOperation(op)
                operation = nil
            }
            isTyping = false
        }
    }
    
    private func performOperation(_ operation: CalculatorButton) {
        switch operation {
        case .plus:
            currentNumber = previousNumber + currentNumber
        case .minus:
            currentNumber = previousNumber - currentNumber
        case .multiply:
            currentNumber = previousNumber * currentNumber
        case .divide:
            if currentNumber != 0 {
                currentNumber = previousNumber / currentNumber
            }
        default:
            break
        }
        
        displayValue = formatNumber(currentNumber)
    }
    
    private func formatNumber(_ number: Double) -> String {
        if number.truncatingRemainder(dividingBy: 1) == 0 && abs(number) < 1_000_000_000 {
            return String(format: "%.0f", number)
        } else {
            let formatter = NumberFormatter()
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 6
            formatter.numberStyle = .decimal
            return formatter.string(from: NSNumber(value: number)) ?? "0"
        }
    }
}

struct CalculatorView: View {
    @StateObject private var viewModel = CalculatorViewModel()
    
    let buttons: [[CalculatorButton]] = [
        [.backspace, .clear, .percent, .divide],
        [.seven, .eight, .nine, .multiply],
        [.four, .five, .six, .minus],
        [.one, .two, .three, .plus],
        [.negative, .zero, .decimal, .equals]
    ]
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 12) {
                Spacer()
                
                // Display
                HStack {
                    Spacer()
                    Text(viewModel.displayValue)
                        .font(.system(size: 80, weight: .light))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.bottom, 20)
                
                // Buttons
                ForEach(buttons, id: \.self) { row in
                    HStack(spacing: 12) {
                        ForEach(row, id: \.self) { button in
                            CalculatorButtonView(
                                button: button,
                                action: { viewModel.buttonTapped(button) }
                            )
                        }
                    }
                }
                .padding(.bottom, 8)
            }
            .padding(12)
        }
    }
}

struct CalculatorButtonView: View {
    let button: CalculatorButton
    let action: () -> Void
    
    var body: some View {
        GeometryReader { geometry in
            Button(action: action) {
                Text(button.rawValue)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(button.textColor)
                    .frame(
                        width: buttonSize(for: geometry.size.width),
                        height: buttonSize(for: geometry.size.width)
                    )
                    .background(button.buttonColor)
                    .cornerRadius(buttonSize(for: geometry.size.width) / 2)
            }
        }
    }
    
    private func buttonSize(for screenWidth: CGFloat) -> CGFloat {
        let spacing: CGFloat = 2
        let totalSpacing: CGFloat = spacing * 5
        return (screenWidth - totalSpacing) / 4
    }
}

#Preview {
    CalculatorView()
}


