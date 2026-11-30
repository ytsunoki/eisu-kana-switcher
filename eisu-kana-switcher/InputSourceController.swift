import Carbon

enum InputKind {
    case eisu  // 英数 (ABC/US)
    case kana  // かな (日本語)
}

/// 入力ソースの取得 (TIS API) と切り替え (キーイベント送信) を行う。
enum InputSourceController {
    /// 自分で送ったキーイベントの目印
    static let syntheticEventMarker: Int64 = 0x45_4B_53_57  // "EKSW"

    private static func stringProperty(_ source: TISInputSource, _ key: CFString) -> String? {
        guard let ptr = TISGetInputSourceProperty(source, key) else { return nil }
        return Unmanaged<CFString>.fromOpaque(ptr).takeUnretainedValue() as String
    }

    private static func languages(_ source: TISInputSource) -> [String] {
        guard let ptr = TISGetInputSourceProperty(source, kTISPropertyInputSourceLanguages) else { return [] }
        return (Unmanaged<CFArray>.fromOpaque(ptr).takeUnretainedValue() as? [String]) ?? []
    }

    static func isJapanese(_ source: TISInputSource) -> Bool {
        if let id = stringProperty(source, kTISPropertyInputSourceID), id.hasPrefix("com.apple.inputmethod.Kotoeri") {
            return true
        }
        return languages(source).contains("ja")
    }

    static func current() -> InputKind {
        let src = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
        return isJapanese(src) ? .kana : .eisu
    }

    /// 切り替え先に対応する JIS キーボードのキーコード。
    static func keyCode(for kind: InputKind) -> CGKeyCode {
        switch kind {
        case .eisu: return CGKeyCode(kVK_JIS_Eisu)
        case .kana: return CGKeyCode(kVK_JIS_Kana)
        }
    }

    /// 英数/かなキーを押したのと同じイベントを送って切り替える。
    /// TISSelectInputSource は、表示だけ日本語になり入力に反映されないことがあるため使わない。
    @discardableResult
    static func select(_ kind: InputKind) -> Bool {
        let src = CGEventSource(stateID: .hidSystemState)
        let code = keyCode(for: kind)
        guard let down = CGEvent(keyboardEventSource: src, virtualKey: code, keyDown: true),
              let up = CGEvent(keyboardEventSource: src, virtualKey: code, keyDown: false)
        else { return false }
        for event in [down, up] {
            event.flags = []  // ⌘ などが付くとショートカット扱いになる
            event.setIntegerValueField(.eventSourceUserData, value: syntheticEventMarker)
            event.post(tap: .cghidEventTap)
        }
        return true
    }
}
