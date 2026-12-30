import AppKit

SelfUpdate.waitForPredecessor()
let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
#if DEBUG
    Trial.hush()
    application.setActivationPolicy(Trial.isOn ? .accessory : .regular)
#else
    application.setActivationPolicy(.regular)
#endif
_ = NSApplicationMain(CommandLine.argc, CommandLine.unsafeArgv)
