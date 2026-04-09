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
import FirebaseAnalytics
import FirebaseRemoteConfig

class ViewController: UIViewController {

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

    /// Label affichant la valeur Remote Config en temps réel
    private let remoteConfigValueLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedSystemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        label.textColor = .systemTeal
        label.text = "—"
        return label
    }()

    /// Référence Remote Config
    private lazy var remoteConfig: RemoteConfig = {
        let config = RemoteConfig.remoteConfig()
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 0   // Dev mode : pas de cache
        config.configSettings = settings
        // Valeur par défaut locale
        config.setDefaults(["max_retry_nfc": NSNumber(value: 3)])
        return config
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "🔥 Crashlytics Demo"
        view.backgroundColor = UIColor.systemBackground
        setupUI()
        fetchRemoteConfig()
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

        // Logo Firebase
        let logo = UIImageView(image: UIImage(named: "logo_firebase"))
        logo.contentMode = .scaleAspectFit
        logo.heightAnchor.constraint(equalToConstant: 80).isActive = true
        contentStack.addArrangedSubview(logo)
        contentStack.setCustomSpacing(24, after: logo)

        // ── Section 1 : Custom Keys ──
        buildSection(
            title: "🔑 Custom Keys",
            color: .systemBlue,
            buttons: [
                ("Envoyer une Custom Key", #selector(sendCustomKey))
            ]
        )

        // ── Section 2 : User Identifier ──
        buildSection(
            title: "👤 User Identifier",
            color: .systemIndigo,
            buttons: [
                ("Set User ID", #selector(setUserIdentifier))
            ]
        )

        // ── Section 3 : Custom Logs ──
        buildSection(
            title: "📝 Custom Logs",
            color: .systemOrange,
            buttons: [
                ("Envoyer un Custom Log", #selector(sendCustomLog))
            ]
        )

        // ── Section 4 : Analytics (Breadcrumbs) ──
        buildSection(
            title: "📊 Analytics Breadcrumbs",
            color: .systemGreen,
            buttons: [
                ("Log Screen View", #selector(logScreenView)),
                ("Log Custom Event", #selector(logCustomEvent))
            ]
        )

        // ── Section 5 : Non-Fatal Exception ──
        buildSection(
            title: "⚠️ Non-Fatal Exception",
            color: .systemYellow,
            buttons: [
                ("Record Exception", #selector(recordException))
            ]
        )

        // ── Section 6 : Remote Config ──
        buildSection(
            title: "🎛️ Remote Config",
            color: .systemTeal,
            buttons: [
                ("Fetch Remote Config", #selector(refreshRemoteConfig))
            ]
        )

        // Affichage de la valeur courante
        let rcCard = UIView()
        rcCard.backgroundColor = UIColor.systemTeal.withAlphaComponent(0.08)
        rcCard.layer.cornerRadius = 12
        rcCard.translatesAutoresizingMaskIntoConstraints = false

        let rcTitle = UILabel()
        rcTitle.text = "max_retry_nfc"
        rcTitle.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        rcTitle.textColor = .secondaryLabel
        rcTitle.textAlignment = .center
        rcTitle.translatesAutoresizingMaskIntoConstraints = false

        remoteConfigValueLabel.translatesAutoresizingMaskIntoConstraints = false

        let rcSourceLabel = UILabel()
        rcSourceLabel.tag = 999
        rcSourceLabel.font = .systemFont(ofSize: 11)
        rcSourceLabel.textColor = .tertiaryLabel
        rcSourceLabel.textAlignment = .center
        rcSourceLabel.text = "source: —"
        rcSourceLabel.translatesAutoresizingMaskIntoConstraints = false

        rcCard.addSubview(rcTitle)
        rcCard.addSubview(remoteConfigValueLabel)
        rcCard.addSubview(rcSourceLabel)

        NSLayoutConstraint.activate([
            rcTitle.topAnchor.constraint(equalTo: rcCard.topAnchor, constant: 12),
            rcTitle.centerXAnchor.constraint(equalTo: rcCard.centerXAnchor),

            remoteConfigValueLabel.topAnchor.constraint(equalTo: rcTitle.bottomAnchor, constant: 4),
            remoteConfigValueLabel.centerXAnchor.constraint(equalTo: rcCard.centerXAnchor),

            rcSourceLabel.topAnchor.constraint(equalTo: remoteConfigValueLabel.bottomAnchor, constant: 4),
            rcSourceLabel.centerXAnchor.constraint(equalTo: rcCard.centerXAnchor),
            rcSourceLabel.bottomAnchor.constraint(equalTo: rcCard.bottomAnchor, constant: -12)
        ])

        contentStack.addArrangedSubview(rcCard)

        let sep = UIView()
        sep.backgroundColor = .separator
        sep.heightAnchor.constraint(equalToConstant: 1).isActive = true
        contentStack.addArrangedSubview(sep)
        contentStack.setCustomSpacing(20, after: sep)

        // ── Section 7 : Crash ──
        buildSection(
            title: "💥 Crash",
            color: .systemRed,
            buttons: [
                ("Force Crash", #selector(forceCrash))
            ]
        )
    }

    // MARK: - UI Helpers

    private func buildSection(title: String, color: UIColor, buttons: [(String, Selector)]) {
        let header = UILabel()
        header.text = title
        header.font = .boldSystemFont(ofSize: 17)
        header.textColor = color
        contentStack.addArrangedSubview(header)

        for (label, action) in buttons {
            let btn = makeButton(title: label, color: color, action: action)
            contentStack.addArrangedSubview(btn)
        }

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

    // MARK: - 🔑 Custom Keys

    @objc private func sendCustomKey() {
        let key = "user_level"
        let value = "premium"
        Crashlytics.crashlytics().setCustomValue(value, forKey: key)
        showToast("✅ Custom key envoyée : \(key) = \(value)")
    }

    // MARK: - 👤 User Identifier

    @objc private func setUserIdentifier() {
        let userId = "user-42-carte-vitale"
        Crashlytics.crashlytics().setUserID(userId)
        showToast("✅ User ID défini : \(userId)")
    }

    // MARK: - 📝 Custom Logs

    @objc private func sendCustomLog() {
        let message = "Utilisateur a ouvert l'écran paramètres"
        Crashlytics.crashlytics().log(message)
        showToast("✅ Log envoyé : \(message)")
    }

    // MARK: - 📊 Analytics Breadcrumbs

    @objc private func logScreenView() {
        Analytics.logEvent(AnalyticsEventScreenView, parameters: [
            AnalyticsParameterScreenName: "settings_screen",
            AnalyticsParameterScreenClass: "SettingsViewController"
        ])
        showToast("✅ Screen view loggé : settings_screen")
    }

    @objc private func logCustomEvent() {
        Analytics.logEvent("nfc_scan_attempt", parameters: [
            "card_type": "carte_vitale",
            "scan_duration_ms": 1250,
            "success": true
        ])
        showToast("✅ Event loggé : nfc_scan_attempt")
    }

    // MARK: - ⚠️ Non-Fatal Exception

    @objc private func recordException() {
        let error = NSError(
            domain: "fr.carteVitale.nfc",
            code: 408,
            userInfo: [
                NSLocalizedDescriptionKey: "NFC read timeout après 30s",
                "card_type": "carte_vitale_v3",
                "reader_model": "iPhone 15 Pro"
            ]
        )
        Crashlytics.crashlytics().record(error: error)
        showToast("✅ Non-fatal enregistré : NFC timeout (code 408)")
    }

    // MARK: - 🎛️ Remote Config

    /// Fetch et activation au lancement
    private func fetchRemoteConfig() {
        remoteConfig.fetchAndActivate { [weak self] status, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let error = error {
                    self.showToast("❌ Remote Config erreur : \(error.localizedDescription)")
                }
                self.updateRemoteConfigUI()
            }
        }
    }

    /// Refresh manuel via bouton
    @objc private func refreshRemoteConfig() {
        remoteConfig.fetchAndActivate { [weak self] status, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let error = error {
                    self.showToast("❌ Erreur : \(error.localizedDescription)")
                    return
                }
                self.updateRemoteConfigUI()
                let statusText: String
                switch status {
                case .successFetchedFromRemote:
                    statusText = "fetched from remote"
                case .successUsingPreFetchedData:
                    statusText = "using pre-fetched data"
                default:
                    statusText = "error"
                }
                self.showToast("✅ Remote Config : \(statusText)")
            }
        }
    }

    /// Met à jour le label avec la valeur courante
    private func updateRemoteConfigUI() {
        let value = remoteConfig.configValue(forKey: "max_retry_nfc")
        remoteConfigValueLabel.text = "\(value.numberValue.intValue)"

        let sourceText: String
        switch value.source {
        case .remote:  sourceText = "source: remote 🟢"
        case .default: sourceText = "source: default (local) 🟡"
        case .static:  sourceText = "source: static ⚪"
        @unknown default: sourceText = "source: unknown"
        }

        // Met à jour le label source via son tag
        if let sourceLabel = view.viewWithTag(999) as? UILabel {
            sourceLabel.text = sourceText
        }
    }

    // MARK: - 💥 Crash

    /// Compteur persistant pour varier le type de crash à chaque clic
    private static var crashCounter = 0

    @objc private func forceCrash() {
        let crashTypes = [
            "fatalError",
            "Force Unwrap nil",
            "Array Out of Bounds",
            "NSException",
            "Assertion Failure",
        ]
        let nextCrash = ViewController.crashCounter % crashTypes.count
        let crashName = crashTypes[nextCrash]
        ViewController.crashCounter += 1

        let alert = UIAlertController(
            title: "⚠️ Force Crash",
            message: "Type : \(crashName)\nL'app va crasher. Relancez-la pour envoyer le rapport.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Annuler", style: .cancel))
        alert.addAction(UIAlertAction(title: "Crasher", style: .destructive) { [weak self] _ in
            self?.executeCrash(type: nextCrash)
        })
        present(alert, animated: true)
    }

    private func executeCrash(type: Int) {
        switch type {
        case 0: crashWithFatalError()
        case 1: crashWithForceUnwrap()
        case 2: crashWithArrayOutOfBounds()
        case 3: crashWithNSException()
        case 4: crashWithAssertionFailure()
        default: crashWithFatalError()
        }
    }

    // — Chaque méthode = stack trace différente = issue différente dans Crashlytics —

    private func crashWithFatalError() {
        fatalError("💥 fatalError — Formation Crashlytics")
    }

    private func crashWithForceUnwrap() {
        let nilValue: String? = nil
        print(nilValue!)
    }

    private func crashWithArrayOutOfBounds() {
        let array = [1, 2, 3]
        _ = array[99]
    }

    private func crashWithNSException() {
        NSException(name: .genericException, reason: "💥 NSException — Formation Crashlytics", userInfo: nil).raise()
    }

    private func crashWithAssertionFailure() {
        assertionFailure("💥 assertionFailure — Formation Crashlytics")
    }
}
