import CoreGraphics
import Foundation
import IOKit

/// "Uygulamaları aktif tut": Teams gibi "boşta" kararını oturumun son girdi sayacına
/// (`CGEventSource.secondsSinceLastEventType(.combinedSessionState…)`, Electron'un
/// `powerMonitor.getSystemIdleTime`'ı) göre veren uygulamalar için. Güç kayıtları (uyku engeli,
/// "kullanıcı etkin" bildirimi) bu sayacı sıfırlamaz; teslim edilmiş bir fare olayı sıfırlar.
///
/// Olay kaynaksız gönderilir (Caffeine'in yöntemi) ve PostEvent izni ister. Ölçüldü (2026-12-10):
/// oturum sayacını sıfırlar, imleci oynatmaz, çekirdeğin `HIDIdleTime` sayacına ve uyuyan ekrana
/// dokunmaz. 1.0.8–1.0.10'daki "donanım" kaynaklı (`.hidSystemState`) olay `HIDIdleTime`'ı da
/// sıfırlıyordu, yani gerçek girdinin geçtiği katmana karışıyordu; klavye ve fare ara ara takıldı.
public protocol ActivityPosting: AnyObject {
    /// Son girdiden beri geçen süre: `HIDIdleTime` ile oturum sayacının küçüğü.
    func secondsSinceLastInput() -> TimeInterval
    /// İmleci yerinde "oynatan" bir fare olayı gönderir. Ekran uyuyorsa göndermez (uyandırırdı).
    @discardableResult
    func nudge() -> Bool
}

public final class SyntheticActivity: ActivityPosting {
    public init() {}

    public func secondsSinceLastInput() -> TimeInterval {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOHIDSystem"))
        guard service != 0 else { return 0 }
        defer { IOObjectRelease(service) }
        guard let value = IORegistryEntryCreateCFProperty(service, "HIDIdleTime" as CFString, kCFAllocatorDefault, 0)?
            .takeRetainedValue() as? NSNumber
        else { return 0 }
        // İki sayaçtan küçüğü: biri girdiyi kaçırsa bile kullanıcı çalışırken araya girilmez.
        let hid = value.doubleValue / 1_000_000_000
        let session = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: Self.anyInput)
        return min(hid, session)
    }

    private static let anyInput = CGEventType(rawValue: ~0)!

    @discardableResult
    public func nudge() -> Bool {
        guard CGDisplayIsAsleep(CGMainDisplayID()) == 0,
              let position = CGEvent(source: nil)?.location,
              // Kaynaksız olay (Caffeine'in yöntemi); ayrıntı yukarıda.
              let event = CGEvent(
                  mouseEventSource: nil,
                  mouseType: .mouseMoved,
                  mouseCursorPosition: position,
                  mouseButton: .left
              )
        else { return false }
        // Sıfır piksellik hareket: imleç yerinden oynamaz, ama boşta süresi sıfırlanır.
        event.post(tap: .cghidEventTap)
        return true
    }
}

/// "Boştayken ekranı karart": Mac'e (kendi klavye ve trackpad'ine) bu kadar süre dokunulmazsa panel ve
/// klavye ışığı kararır; Mac, oturum ve uygulamalar uyanık kalır.
public enum IdleDimPolicy {
    public static let defaultDelay: TimeInterval = 10 * 60
    public static let minimumDelay: TimeInterval = 30
    /// Karartma başlarken kendi yaptığımız değişiklikler (parlaklık, ışık) bir girdi gibi görünmesin.
    public static let inputGrace: TimeInterval = 3
}

public enum AppActivityPolicy {
    /// Kontrol aralığı (saniye).
    public static let checkInterval = 30
    /// Kullanıcı bu kadar süredir hiçbir şeye dokunmadıysa olay gönderilir; çalışırken araya girilmez.
    /// Teams ~5 dakikada "Uzakta" yapar: 3 dakika (+ en çok 30 sn kontrol aralığı) yeterli pay bırakır
    /// ve olay dakikada bir yerine 3–4 dakikada bir gider.
    public static let idleThreshold: TimeInterval = 180
}
