import UIKit

class KeyboardViewController: UIInputViewController {

    private let actionBar = UIStackView()
    private var isShift = false
    private let letterRows: [[String]] = [
        ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"],
        ["a", "s", "d", "f", "g", "h", "j", "k", "l"],
        ["z", "x", "c", "v", "b", "n", "m"],
    ]
    private var shiftButton: UIButton?

    override func viewDidLoad() {
        super.viewDidLoad()
        buildUI()
    }

    // MARK: - Layout

    private func buildUI() {
        view.backgroundColor = .secondarySystemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        view.heightAnchor.constraint(equalToConstant: 290).isActive = true

        let root = UIStackView(arrangedSubviews: [actionBar, buildKeyboard()])
        root.axis = .vertical
        root.spacing = 6
        root.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(root)

        actionBar.axis = .horizontal
        actionBar.distribution = .fillEqually
        actionBar.spacing = 4
        actionBar.heightAnchor.constraint(equalToConstant: 36).isActive = true
        addAction("نسخ", #selector(copyTapped), to: actionBar)
        addAction("قص", #selector(cutTapped), to: actionBar)
        addAction("لصق", #selector(pasteTapped), to: actionBar)
        addAction("تحديد الكل", #selector(selectAllTapped), to: actionBar)

        NSLayoutConstraint.activate([
            root.topAnchor.constraint(equalTo: view.topAnchor, constant: 6),
            root.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            root.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            root.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -6),
        ])
    }

    private func addAction(_ title: String, _ action: Selector, to stack: UIStackView) {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        b.backgroundColor = .tertiarySystemBackground
        b.layer.cornerRadius = 6
        b.addTarget(self, action: action, for: .touchUpInside)
        stack.addArrangedSubview(b)
    }

    private func buildKeyboard() -> UIStackView {
        let keyboard = UIStackView()
        keyboard.axis = .vertical
        keyboard.spacing = 6
        keyboard.distribution = .fillEqually

        for row in letterRows {
            let r = UIStackView()
            r.axis = .horizontal
            r.spacing = 4
            r.distribution = .fillEqually
            for ch in row {
                r.addArrangedSubview(key(ch))
            }
            keyboard.addArrangedSubview(r)
        }

        let bottom = UIStackView()
        bottom.axis = .horizontal
        bottom.spacing = 4
        bottom.distribution = .fill
        let shift = key("⇧")
        shift.addTarget(self, action: #selector(shiftTapped), for: .touchUpInside)
        shift.widthAnchor.constraint(equalTo: bottom.widthAnchor, multiplier: 0.13).isActive = true
        shiftButton = shift
        let space = key("مسافة")
        space.addTarget(self, action: #selector(spaceTapped), for: .touchUpInside)
        let del = key("⌫")
        del.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        del.widthAnchor.constraint(equalTo: bottom.widthAnchor, multiplier: 0.15).isActive = true
        let ret = key("⏎")
        ret.addTarget(self, action: #selector(returnTapped), for: .touchUpInside)
        ret.widthAnchor.constraint(equalTo: bottom.widthAnchor, multiplier: 0.15).isActive = true
        [shift, space, del, ret].forEach { bottom.addArrangedSubview($0) }
        keyboard.addArrangedSubview(bottom)

        return keyboard
    }

    private func key(_ title: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 20)
        b.backgroundColor = .systemBackground
        b.layer.cornerRadius = 6
        b.addTarget(self, action: #selector(letterTapped(_:)), for: .touchUpInside)
        return b
    }

    // MARK: - Typing

    @objc private func letterTapped(_ sender: UIButton) {
        guard let title = sender.title(for: .normal) else { return }
        textDocumentProxy.insertText(isShift ? title.uppercased() : title)
        if isShift { toggleShift() }
    }

    @objc private func spaceTapped() { textDocumentProxy.insertText(" ") }
    @objc private func deleteTapped() { textDocumentProxy.deleteBackward() }
    @objc private func returnTapped() { textDocumentProxy.insertText("\n") }
    @objc private func shiftTapped() { toggleShift() }

    private func toggleShift() {
        isShift.toggle()
        for r in view.allSubviews() {
            guard let stack = r as? UIStackView, let buttons = stack.arrangedSubviews as? [UIButton] else { continue }
            for b in buttons {
                guard let t = b.title(for: .normal), t.count == 1, t.first?.isLetter == true else { continue }
                b.setTitle(isShift ? t.uppercased() : t.lowercased(), for: .normal)
            }
        }
    }

    // MARK: - Edit actions

    private var selectedText: String? {
        if let s = textDocumentProxy.selectedText, !s.isEmpty { return s }
        return nil
    }

    @objc private func copyTapped() {
        let text = selectedText ?? lastLine()
        guard !text.isEmpty else { return }
        UIPasteboard.general.string = text
    }

    @objc private func cutTapped() {
        let text = selectedText ?? lastLine()
        guard !text.isEmpty else { return }
        UIPasteboard.general.string = text
        if selectedText != nil {
            textDocumentProxy.deleteBackward()
        } else {
            for _ in text { textDocumentProxy.deleteBackward() }
        }
    }

    @objc private func pasteTapped() {
        if let s = UIPasteboard.general.string, !s.isEmpty { textDocumentProxy.insertText(s) }
    }

    @objc private func selectAllTapped() {
        let proxy = textDocumentProxy
        for name in ["selectAll:", "selectAll"] {
            let sel = NSSelectorFromString(name)
            if (proxy as AnyObject).responds(to: sel) {
                _ = (proxy as AnyObject).perform(sel, with: nil)
                return
            }
        }
    }

    private func lastLine() -> String {
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        if let s = before.components(separatedBy: "\n").last, !s.isEmpty { return s }
        return textDocumentProxy.documentContextAfterInput ?? ""
    }
}

extension UIView {
    func allSubviews() -> [UIView] {
        var out: [UIView] = []
        for v in subviews { out.append(v); out.append(contentsOf: v.allSubviews()) }
        return out
    }
}
