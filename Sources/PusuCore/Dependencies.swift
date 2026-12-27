import Foundation

/// IOKit güç assertion'ları. Gerçek uygulama `PowerAssertions`, testler sahte bir uygulama kullanır.
public protocol PowerAsserting: AnyObject {
    var isSystemHeld: Bool { get }
    var isDisplayHeld: Bool { get }
    var isUserActivityHeld: Bool { get }

    @discardableResult
    func acquire(system: Bool, display: Bool, reason: String) -> Bool
    @discardableResult
    func declareUserActivity(reason: String) -> Bool
    func releaseUserActivity()
    func releaseAll()
}

public extension PowerAsserting {
    @discardableResult
    func declareUserActivity() -> Bool {
        declareUserActivity(reason: "Pusu keeps the session unlocked")
    }
}

/// Kapak modu (`pmset disablesleep`). Yardımcı varsa onun üzerinden, yoksa yönetici parolasıyla.
public protocol LidControlling: AnyObject {
    /// Güncel root yardımcısı yanıt veriyor mu? (Kapak modunu açmak için gerekir.)
    var helperAvailable: Bool { get }
    /// Herhangi bir sürüm yardımcı yanıt veriyor mu? (Kapatmak/geri yüklemek için yeterli.)
    var helperResponding: Bool { get }
    /// Yardımcı yokken SleepDisabled'ı Pusu mu değiştirdi?
    var usesFallback: Bool { get }

    func helperStatus() -> HelperStatus?
    func sleepDisabled(timeout: TimeInterval) -> Bool?
    func setEnabled(_ enabled: Bool, allowPrompt: Bool) throws
}

public extension LidControlling {
    func sleepDisabled() -> Bool? {
        sleepDisabled(timeout: 15)
    }
}

/// VNC/uzak erişim için ekran kilidi, karartma ve servis durumu.
public protocol RemoteControlling: AnyObject {
    @discardableResult
    func lockScreen() -> Bool
    func isScreenLocked() -> Bool
    @discardableResult
    func sleepDisplay() -> Bool
    @discardableResult
    func wakeDisplay() -> Bool
    /// Ekranı uyutmadan karartır: parlaklık 0 ve siyah renk eğrisi. Ekran macOS için açık
    /// kalır, böylece uzak erişim uygulamaları (Tern vb.) görüntüyü yakalayabilir.
    /// Ekran ve klavye ışığının şu anki seviyesini hatırlar. Uzak erişim modu başlarken, ekran
    /// uyutulmadan önce çağrılır: uyuyan ekranda macOS klavye ışığını zaten kıstığı için karartma
    /// anında okunan değer yanlış olur.
    func rememberPanelLevels()
    /// Hatırlanan seviyeleri unutur (mod bittiğinde).
    func forgetPanelLevels()
    @discardableResult
    func darkenPanel() -> Bool
    /// Karartma sürerken her saniye çağrılır; macOS parlaklığı ya da renk eğrisini geri
    /// getirdiyse (kilitlenme, uyanma, otomatik parlaklık) yeniden karartır.
    func maintainDarkPanel()
    /// Parlaklığı ve renk eğrisini karartmadan önceki haline döndürür.
    func restorePanel()
    /// Kapak kapalıyken uzak bağlantının görebileceği sanal ekranı açar.
    @discardableResult
    func showVirtualDisplay() -> Bool
    func hideVirtualDisplay()
    var virtualDisplayActive: Bool { get }
    /// Ekranı şu an izleyen (yakalayan/paylaşan) biri var mı? (Tern Screen, Ekran Paylaşımı…)
    func screenIsBeingWatched() -> Bool
    /// Bu Mac'e bağlı bir klavye/trackpad/fareye en son ne zaman dokunuldu? Uzaktan gönderilen
    /// olaylar (Tern, Ekran Paylaşımı) sayılmaz. Kilit ekranındayken de çalışır.
    func lastLocalInputDate() -> Date?
    /// Pusu dışında bir uygulama ekranın açık kalmasını istiyor mu (video, toplantı, sunum)?
    /// O zaman "boştayken ekranı karart" devreye girmez.
    func otherAppKeepsDisplayOn() -> Bool
    /// Ana ekran şu an uyuyor mu? (Uyanık tutulmak istenirken macOS'un uyuttuğu anlaşılsın diye.)
    func displayIsAsleep() -> Bool
    func screenSharingState(timeout: TimeInterval) -> ScreenSharingState
    func remoteManagementRunning(timeout: TimeInterval) -> Bool
}

public extension RemoteControlling {
    func screenSharingState() -> ScreenSharingState {
        screenSharingState(timeout: 15)
    }

    func remoteManagementRunning() -> Bool {
        remoteManagementRunning(timeout: 15)
    }
}

extension RemoteControlling {
    public func otherAppKeepsDisplayOn() -> Bool { false }
    public func displayIsAsleep() -> Bool { false }
}
