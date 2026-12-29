import Foundation

/// Makes the profile that update-test.sh begins with. It has the identifier of the copy that is
/// tested,
/// and so the same folder, which macOS keeps from everybody else.
let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
let profile = support.appending(path: "Sickle", directoryHint: .isDirectory)
try? FileManager.default.removeItem(at: profile)
try FileManager.default.createDirectory(at: profile, withIntermediateDirectories: true)
let files = [
    "spaces": #"[{"id": "test", "name": "Test"}]"#,
    "session": #"{"openSpaces": ["test"], "activeSpace": "test"}"#,
    // Links from other apps open as tabs, and not in Little windows.
    "settings": #"{"externalLinks": "mainWindow"}"#,
]
for (name, content) in files {
    try Data(content.utf8).write(to: profile.appending(path: "\(name).json"))
}
