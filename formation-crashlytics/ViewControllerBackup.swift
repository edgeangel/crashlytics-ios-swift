//
//  ViewController.swift
//  formation-crashlytics
//
//  Created by Mathieu Lima EdgeAngel on 07/04/2026.
//
//  ──────────────────────────────────────────────────────────────
//  APP DE FORMATION — Firebase Crashlytics iOS
//  Démo live : crashes, exceptions, custom keys, user ID, logs
//  ──────────────────────────────────────────────────────────────

import UIKit
import FirebaseCrashlytics

class ViewControllerBackup: UIViewController {

    // MARK: - Sections

    /// Libellés des boutons groupés par thème
    private let sections: [(title: String, items: [(label: String, action: Selector)])] = []

    // MARK: - UI

    private lazy var scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()

    private lazy var contentStack: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 16
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "🔥 Crashlytics Demo"
        view.backgroundColor = UIColor.systemBackground
        setupUI()
        setupCustomKeys()   // ← custom keys dès le lancement
    }

    // MARK: - Setup initial

    /// Définit des custom keys dès l'ouverture de l'écran
    /// → visibles dans chaque rapport Crashlytics (onglet "Keys")
    private func setupCustomKeys() {
        Crashlytics.crashlytics().setCustomValue("formation-sesam-vitale", forKey: "session")
        Crashlytics.crashlytics().setCustomValue("ios", forKey: "platform")
        Crashlytics.crashlytics().setCustomValue("1.0.0", forKey: "app_version")
        Crashlytics.crashlytics().setCustomValue(false, forKey: "user_logged_in")

        // Bulk set via dictionnaire
        let context: [String: Any] = [
            "screen": "MainViewController",
            "locale": Locale.current.identifier,
            "launch_count": UserDefaults.standard.integer(forKey: "launch_count") + 1
        ]
        Crashlytics.crashlytics().setCustomKeysAndValues(context)

        // Incrémente le compteur de lancement
        let count = UserDefaults.standard.integer(forKey: "launch_count")
        UserDefaults.standard.set(count + 1, forKey: "launch_count")
    }

    // MARK: - UI Building

    private func setupUI() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 24),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])

        buildSection(title: "💥 Crashes fatals",
                     color: .systemRed,
                     buttons: [
                        ("Force crash (fatalError)", #selector(forceCrash)),
                        ("Index hors limite (Array)", #selector(crashArrayOutOfBounds))
                     ])

        buildSection(title: "⚠️ Exceptions non-fatales",
                     color: .systemOrange,
                     buttons: [
                        ("Log non-fatal error", #selector(logNonFatal)),
                        ("Log NSError simulé", #selector(logNSError))
                     ])

        buildSection(title: "🔑 Custom Keys",
                     color: .systemBlue,
                     buttons: [
                        ("Set custom key (string)", #selector(setCustomKeyString)),
                        ("Set custom key (int)", #selector(setCustomKeyInt)),
                        ("Set custom key (bool)", #selector(setCustomKeyBool)),
                        ("Bulk setCustomKeysAndValues", #selector(setCustomKeysBulk)),
                        ("Override existing key", #selector(overrideCustomKey))
                     ])

        buildSection(title: "👤 User Identifier",
                     color: .systemPurple,
                     buttons: [
                        ("Set user ID", #selector(setUserIdentifier)),
                        ("Clear user ID", #selector(clearUserIdentifier))
                     ])

        buildSection(title: "📝 Custom Logs",
                     color: .systemGreen,
                     buttons: [
                        ("Log message", #selector(logCustomMessage)),
                        ("Crash avec log précédent", #selector(crashWithLog))
                     ])
    }

    private func buildSection(title: String, color: UIColor, buttons: [(String, Selector)]) {
        // Header
        let header = UILabel()
        header.text = title
        header.font = .boldSystemFont(ofSize: 17)
        header.textColor = color
        contentStack.addArrangedSubview(header)

        // Boutons
        for (label, action) in buttons {
            let btn = makeButton(title: label, color: color, action: action)
            contentStack.addArrangedSubview(btn)
        }

        // Séparateur
        let sep = UIView()
        sep.backgroundColor = .separator
        sep.heightAnchor.constraint(equalToConstant: 1).isActive = true
        contentStack.addArrangedSubview(sep)
        contentStack.setCustomSpacing(20, after: sep)
    }

    private func makeButton(title: String, color: UIColor, action: Selector) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.backgroundColor = color.withAlphaComponent(0.1)
        btn.setTitleColor(color, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        btn.layer.cornerRadius = 10
        btn.heightAnchor.constraint(equalToConstant: 48).isActive = true
        btn.addTarget(self, action: action, for: .touchUpInside)
        return btn
    }

    // MARK: - ── CRASHES FATALS ──

    /// 💥 Crash via fatalError — iOS le capture comme fatal crash
    @objc private func forceCrash() {
        fatalError("🔥 Crash déclenché manuellement pour la formation")
    }

    /// 💥 Crash via accès tableau hors limite
    @objc private func crashArrayOutOfBounds() {
        let arr = [1, 2, 3]
        let _ = arr[99]   // EXC_BAD_INSTRUCTION
    }

    // MARK: - ── EXCEPTIONS NON-FATALES ──

    /// ⚠️ recordError — l'app ne crash pas, mais l'erreur remonte dans Crashlytics
    @objc private func logNonFatal() {
        let error = NSError(
            domain: "com.sesam-vitale.formation",
            code: 404,
            userInfo: [NSLocalizedDescriptionKey: "Ressource introuvable (simulation non-fatale)"]
        )
        Crashlytics.crashlytics().record(error: error)
        showToast("⚠️ Non-fatal envoyé à Crashlytics")
    }

    /// ⚠️ recordError avec NSError plus riche
    @objc private func logNSError() {
        let userInfo: [String: Any] = [
            NSLocalizedDescriptionKey: "Timeout réseau simulé",
            NSLocalizedFailureReasonErrorKey: "Le serveur n'a pas répondu sous 30s",
            "endpoint": "/api/v1/patients",
            "http_status": 504
        ]
        let error = NSError(domain: "com.sesam-vitale.network", code: 504, userInfo: userInfo)
        Crashlytics.crashlytics().record(error: error)
        showToast("⚠️ NSError loggé")
    }

    // MARK: - ── CUSTOM KEYS ──

    /// 🔑 setCustomValue — string
    @objc private func setCustomKeyString() {
        Crashlytics.crashlytics().setCustomValue("écran-principal", forKey: "current_screen")
        showToast("✅ current_screen = 'écran-principal'")
    }

    /// 🔑 setCustomValue — int
    @objc private func setCustomKeyInt() {
        Crashlytics.crashlytics().setCustomValue(42, forKey: "retry_count")
        showToast("✅ retry_count = 42")
    }

    /// 🔑 setCustomValue — bool
    @objc private func setCustomKeyBool() {
        Crashlytics.crashlytics().setCustomValue(true, forKey: "feature_flag_beta")
        showToast("✅ feature_flag_beta = true")
    }

    /// 🔑 setCustomKeysAndValues — dictionnaire complet
    /// → idéal pour capturer l'état applicatif d'un coup
    @objc private func setCustomKeysBulk() {
        let snapshot: [String: Any] = [
            "user_role": "praticien",
            "module": "lecteur-carte-vitale",
            "session_duration_s": 127,
            "offline_mode": false,
            "sdk_version": "2.4.1"
        ]
        Crashlytics.crashlytics().setCustomKeysAndValues(snapshot)
        showToast("✅ 5 keys envoyées en bulk")
    }

    /// 🔑 Override — mettre à jour une key existante
    @objc private func overrideCustomKey() {
        Crashlytics.crashlytics().setCustomValue("step_1", forKey: "checkout_step")
        // Simule une navigation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            Crashlytics.crashlytics().setCustomValue("step_2", forKey: "checkout_step")
            self.showToast("✅ checkout_step: step_1 → step_2")
        }
    }

    // MARK: - ── USER IDENTIFIER ──

    /// 👤 setUserID — recommandé : hash/ID anonymisé, pas de données PII
    @objc private func setUserIdentifier() {
        Crashlytics.crashlytics().setUserID("user_hash_abc123")
        showToast("✅ User ID défini")
    }

    /// 👤 clearUserID
    @objc private func clearUserIdentifier() {
        Crashlytics.crashlytics().setUserID("")
        showToast("✅ User ID effacé")
    }

    // MARK: - ── CUSTOM LOGS ──

    /// 📝 log() — messages visibles UNIQUEMENT dans Crashlytics dashboard (pas dans console Xcode)
    @objc private func logCustomMessage() {
        Crashlytics.crashlytics().log("Utilisateur a ouvert l'écran principal")
        Crashlytics.crashlytics().log("Chargement du module carte vitale — début")
        showToast("📝 Messages loggés (visibles post-crash)")
    }

    /// 📝 log() + crash — montre la breadcrumb avant le crash
    @objc private func crashWithLog() {
        Crashlytics.crashlytics().log("Étape 1 : authentification OK")
        Crashlytics.crashlytics().log("Étape 2 : lecture carte vitale — timeout")
        Crashlytics.crashlytics().setCustomValue("lecture-carte", forKey: "last_action")
        fatalError("💥 Crash avec contexte de logs")
    }

    // MARK: - Helper

    private func showToast(_ message: String) {
        let toast = UILabel()
        toast.text = message
        toast.font = .systemFont(ofSize: 13)
        toast.textColor = .white
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.75)
        toast.textAlignment = .center
        toast.layer.cornerRadius = 8
        toast.clipsToBounds = true
        toast.numberOfLines = 0
        toast.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toast)
        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toast.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            toast.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            toast.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24)
        ])
        toast.alpha = 0
        UIView.animate(withDuration: 0.3) { toast.alpha = 1 } completion: { _ in
            UIView.animate(withDuration: 0.4, delay: 2.0) { toast.alpha = 0 } completion: { _ in
                toast.removeFromSuperview()
            }
        }
    }
}
