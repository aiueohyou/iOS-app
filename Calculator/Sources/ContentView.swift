import SwiftUI

enum CalcOp: String {
    case add = "+"
    case subtract = "−"
    case multiply = "×"
    case divide = "÷"
}

struct ContentView: View {
    @State private var display: String = "0"
    @State private var accumulator: Double? = nil
    @State private var pendingOp: CalcOp? = nil
    @State private var enteringNewNumber: Bool = true
    @State private var history: [String] = []
    @State private var lastExpression: String = ""
    @State private var showHistory: Bool = false
    @State private var errorMessage: String? = nil

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 16) {
                header
                Spacer(minLength: 0)
                displayArea
                keypad
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            .padding(.top, 12)
        }
        .sheet(isPresented: $showHistory) {
            historySheet
        }
    }

    private var header: some View {
        HStack {
            Text("計算機")
                .font(.title2.bold())
                .foregroundColor(.white)
            Spacer()
            Button {
                showHistory = true
            } label: {
                Label("履歴", systemImage: "clock.arrow.circlepath")
                    .font(.body.weight(.semibold))
                    .foregroundColor(.orange)
            }
            .accessibilityLabel("計算履歴を表示")
        }
    }

    private var displayArea: some View {
        VStack(alignment: .trailing, spacing: 8) {
            Text(lastExpression.isEmpty ? " " : lastExpression)
                .font(.title3)
                .foregroundColor(.gray)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .trailing)
            Text(errorMessage ?? formattedDisplay)
                .font(.system(size: 72, weight: .light, design: .rounded))
                .foregroundColor(errorMessage == nil ? .white : .red)
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityLabel("表示 \(errorMessage ?? formattedDisplay)")
        }
        .padding(.horizontal, 8)
    }

    private var keypad: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            keyButton("AC", style: .function) { clearAll() }
            keyButton("+/-", style: .function) { toggleSign() }
            keyButton("%", style: .function) { percent() }
            keyButton("÷", style: opStyle(.divide)) { setOperator(.divide) }

            keyButton("7", style: .number) { inputDigit("7") }
            keyButton("8", style: .number) { inputDigit("8") }
            keyButton("9", style: .number) { inputDigit("9") }
            keyButton("×", style: opStyle(.multiply)) { setOperator(.multiply) }

            keyButton("4", style: .number) { inputDigit("4") }
            keyButton("5", style: .number) { inputDigit("5") }
            keyButton("6", style: .number) { inputDigit("6") }
            keyButton("−", style: opStyle(.subtract)) { setOperator(.subtract) }

            keyButton("1", style: .number) { inputDigit("1") }
            keyButton("2", style: .number) { inputDigit("2") }
            keyButton("3", style: .number) { inputDigit("3") }
            keyButton("+", style: opStyle(.add)) { setOperator(.add) }

            keyButton("0", style: .number, wide: true) { inputDigit("0") }
            keyButton(".", style: .number) { inputDecimal() }
            keyButton("=", style: .equals) { equals() }
        }
    }

    private var historySheet: some View {
        NavigationStack {
            Group {
                if history.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "clock")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                        Text("まだ計算履歴がありません")
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black)
                } else {
                    List {
                        ForEach(Array(history.enumerated().reversed()), id: \.offset) { _, item in
                            Text(item)
                                .foregroundColor(.white)
                                .listRowBackground(Color(white: 0.12))
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .background(Color.black)
                }
            }
            .navigationTitle("履歴")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("消去") { history.removeAll() }
                        .disabled(history.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { showHistory = false }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Buttons

    private enum KeyStyle {
        case number, function, op, opActive, equals
    }

    private func opStyle(_ op: CalcOp) -> KeyStyle {
        (pendingOp == op && enteringNewNumber) ? .opActive : .op
    }

    private func keyButton(_ label: String, style: KeyStyle, wide: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 32, weight: .medium, design: .rounded))
                .foregroundColor(foreground(for: style))
                .frame(maxWidth: .infinity)
                .frame(height: 76)
                .background(background(for: style))
                .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
        }
        .gridCellColumns(wide ? 2 : 1)
        .accessibilityLabel(label)
    }

    private func background(for style: KeyStyle) -> Color {
        switch style {
        case .number: return Color(white: 0.20)
        case .function: return Color(white: 0.65)
        case .op, .equals: return .orange
        case .opActive: return .white
        }
    }

    private func foreground(for style: KeyStyle) -> Color {
        switch style {
        case .number, .op, .equals: return .white
        case .function: return .black
        case .opActive: return .orange
        }
    }

    // MARK: - Logic

    private var currentValue: Double {
        Double(display) ?? 0
    }

    private var formattedDisplay: String {
        // Keep raw text while typing (e.g. "0.", "-0"); group thousands otherwise.
        if display.hasSuffix(".") || display == "-0" { return display }
        guard let value = Double(display) else { return display }
        return format(value)
    }

    private func format(_ value: Double) -> String {
        if !value.isFinite { return "エラー" }
        if value == value.rounded() && abs(value) < 1e15 {
            let f = NumberFormatter()
            f.numberStyle = .decimal
            f.maximumFractionDigits = 0
            return f.string(from: NSNumber(value: value)) ?? String(Int64(value))
        }
        var s = String(format: "%.10g", value)
        if s.contains("e") || s.contains("E") {
            s = String(format: "%.6g", value)
        }
        return s
    }

    private func plainString(_ value: Double) -> String {
        if value == value.rounded() && abs(value) < 1e15 {
            return String(Int64(value))
        }
        return String(format: "%.10g", value)
    }

    private func inputDigit(_ digit: String) {
        errorMessage = nil
        if enteringNewNumber {
            display = digit
            enteringNewNumber = false
        } else {
            let digits = display.filter { $0.isNumber }.count
            guard digits < 12 else { return }
            display = (display == "0") ? digit : display + digit
        }
    }

    private func inputDecimal() {
        errorMessage = nil
        if enteringNewNumber {
            display = "0."
            enteringNewNumber = false
        } else if !display.contains(".") {
            display += "."
        }
    }

    private func clearAll() {
        display = "0"
        accumulator = nil
        pendingOp = nil
        enteringNewNumber = true
        lastExpression = ""
        errorMessage = nil
    }

    private func toggleSign() {
        errorMessage = nil
        if display.hasPrefix("-") {
            display.removeFirst()
        } else if display != "0" {
            display = "-" + display
        }
        enteringNewNumber = false
    }

    private func percent() {
        errorMessage = nil
        let value = currentValue / 100.0
        display = plainString(value)
        enteringNewNumber = true
    }

    private func setOperator(_ op: CalcOp) {
        errorMessage = nil
        if let acc = accumulator, let pending = pendingOp, !enteringNewNumber {
            guard let result = apply(pending, acc, currentValue) else { return }
            accumulator = result
            display = plainString(result)
            lastExpression = "\(format(result)) \(op.rawValue)"
        } else {
            accumulator = currentValue
            lastExpression = "\(formattedDisplay) \(op.rawValue)"
        }
        pendingOp = op
        enteringNewNumber = true
    }

    private func equals() {
        guard let acc = accumulator, let pending = pendingOp else { return }
        let rhs = currentValue
        guard let result = apply(pending, acc, rhs) else { return }
        let expr = "\(format(acc)) \(pending.rawValue) \(format(rhs)) = \(format(result))"
        lastExpression = "\(format(acc)) \(pending.rawValue) \(format(rhs)) ="
        history.append(expr)
        if history.count > 50 { history.removeFirst(history.count - 50) }
        display = plainString(result)
        accumulator = nil
        pendingOp = nil
        enteringNewNumber = true
    }

    private func apply(_ op: CalcOp, _ lhs: Double, _ rhs: Double) -> Double? {
        let result: Double
        switch op {
        case .add: result = lhs + rhs
        case .subtract: result = lhs - rhs
        case .multiply: result = lhs * rhs
        case .divide:
            if rhs == 0 {
                errorMessage = "エラー"
                lastExpression = "0では割れません"
                accumulator = nil
                pendingOp = nil
                enteringNewNumber = true
                return nil
            }
            result = lhs / rhs
        }
        if !result.isFinite {
            errorMessage = "エラー"
            lastExpression = "計算できません"
            accumulator = nil
            pendingOp = nil
            enteringNewNumber = true
            return nil
        }
        return result
    }
}

#Preview {
    ContentView()
}
