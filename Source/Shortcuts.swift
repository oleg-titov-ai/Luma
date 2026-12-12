import Carbon
import AppKit

@MainActor
final class Shortcuts {
    private var handler: EventHandlerRef?
    private var keys: [EventHotKeyRef] = []
    private let action: (UInt32) -> Void
    static let signature: OSType = 0x4C554D41
    init(action: @escaping (UInt32) -> Void) { self.action = action }

    func start() -> Bool {
        stop()
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let target = GetApplicationEventTarget()
        guard InstallEventHandler(target, { _, event, context in
            guard let event, let context else { return OSStatus(eventNotHandledErr) }
            var key = EventHotKeyID()
            guard GetEventParameter(event, EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &key) == noErr,
                  key.signature == 0x4C554D41 else { return OSStatus(eventNotHandledErr) }
            let owner = Unmanaged<Shortcuts>.fromOpaque(context).takeUnretainedValue()
            let id = key.id
            MainActor.assumeIsolated { owner.action(id) }
            return noErr
        }, 1, &type, Unmanaged.passUnretained(self).toOpaque(), &handler) == noErr else { return false }
        for (id, code) in [kVK_ANSI_0, kVK_ANSI_1, kVK_ANSI_2].enumerated() {
            var ref: EventHotKeyRef?
            let key = EventHotKeyID(signature: Self.signature, id: UInt32(id))
            guard RegisterEventHotKey(UInt32(code), UInt32(controlKey | optionKey | cmdKey), key,
                                      target, 0, &ref) == noErr, let ref else { stop(); return false }
            keys.append(ref)
        }
        return true
    }

    func stop() {
        for ref in keys { UnregisterEventHotKey(ref) }
        keys.removeAll()
        if let handler { RemoveEventHandler(handler) }
        handler = nil
    }
}
