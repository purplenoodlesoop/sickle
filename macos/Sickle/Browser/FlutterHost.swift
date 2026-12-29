import AppKit
import FlutterMacOS
import Molt

/// The one Flutter engine every window's sidebar and the overlay draw into, each as a
/// view of it, so all of Sickle's interface runs in one Dart isolate. AppKit owns the
/// windows; the engine runs in multi-view mode, which macOS embedders switch on before
/// the first view attaches. An engine without that mode cannot host Sickle, and says so
/// at launch rather than quietly running one engine per window.
@MainActor
final class FlutterHost {
    static let shared = FlutterHost()

    enum Role: String {
        case sidebar
        case overlay
    }

    let engine = FlutterEngine(name: "sickle", project: nil)
    private var roles: [FlutterViewIdentifier: Role] = [:]
    private let views: FlutterMethodChannel

    private init() {
        let multiView = NSSelectorFromString("enableMultiView")
        guard engine.responds(to: multiView) else {
            fatalError("This Flutter engine cannot host several views; Sickle needs multi-view.")
        }
        engine.perform(multiView)
        FrameTiming.install()
        FrameProbe.shared?.install()
        views = FlutterMethodChannel(name: "sickle/views", binaryMessenger: engine.binaryMessenger)
        views.setMethodCallHandler { [weak self] call, result in
            MainActor.assumeIsolated {
                guard call.method == "role", let id = (call.arguments as? NSNumber)?.int64Value
                else { return result(nil) }
                result(self?.roles[id]?.rawValue)
            }
        }
        MoltPlugin.register(with: engine.registrar(forPlugin: "MoltPlugin"))
        engine.run(withEntrypoint: nil)
    }

    var messenger: FlutterBinaryMessenger { engine.binaryMessenger }

    /// A new view of the engine for the given role; its identifier is the suffix of the
    /// channels that reach the Dart side drawing it.
    func view(_ role: Role) -> FlutterViewController {
        let controller = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
        roles[controller.viewIdentifier] = role
        return controller
    }

    func forget(_ controller: FlutterViewController) {
        roles[controller.viewIdentifier] = nil
    }

    static func suffix(of controller: FlutterViewController) -> String {
        String(controller.viewIdentifier)
    }
}
