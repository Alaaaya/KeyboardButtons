import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let w = UIWindow(frame: UIScreen.main.bounds)
        w.rootViewController = UINavigationController(rootViewController: ViewController())
        w.makeKeyAndVisible()
        window = w
        return true
    }
}

class ViewController: UIViewController, UITextViewDelegate {
    let textView = UITextView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "KeyboardButtons"
        view.backgroundColor = .systemBackground
        textView.font = .systemFont(ofSize: 17)
        textView.text = "اكتب هون وجرّب أزرار الكيبورد: نسخ، قص، لصق، تحديد الكل."
        textView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(textView)
        NSLayoutConstraint.activate([
            textView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            textView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            textView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            textView.heightAnchor.constraint(equalToConstant: 220),
        ])

        let hint = UILabel()
        hint.numberOfLines = 0
        hint.font = .systemFont(ofSize: 14)
        hint.textColor = .secondaryLabel
        hint.text = "1. Settings → General → Keyboard → Keyboards → Add New Keyboard → KeyboardButtons\n2. اضغط داخل الحقل → 🌐 (أو مطوّل على الكيبورد) واختار KeyboardButtons.\n3. فوق الكيبورد: نسخ، قص، لصق، تحديد الكل."
        hint.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hint)
        NSLayoutConstraint.activate([
            hint.topAnchor.constraint(equalTo: textView.bottomAnchor, constant: 16),
            hint.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            hint.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
        ])
    }
}
