import UIKit

/// Копия списка и карточек в файл: её читает веб-версия (меню → «Загрузить копию из файла…»)
extension ShopStore {
    /// Файл с текущими данными во временной папке; формат тот же, что у shopamp.json
    func makeBackupFile() throws -> URL {
        let day = DateFormatter()
        day.locale = Locale(identifier: "en_US_POSIX")
        day.dateFormat = "yyyy-MM-dd"
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("shopamp-\(day.string(from: Date())).json")
        try JSONEncoder().encode(state).write(to: url, options: .atomic)
        return url
    }

    /// Системное окно «Поделиться»: сохранить в «Файлы», отправить через AirDrop и т. д.
    func shareBackup() {
        guard let url = try? makeBackupFile() else {
            notify("Не получилось сохранить копию")
            return
        }
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        guard var top = scene?.windows.first(where: \.isKeyWindow)?.rootViewController else { return }
        while let next = top.presentedViewController { top = next }
        let share = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        // на iPad окну нужна точка привязки
        share.popoverPresentationController?.sourceView = top.view
        share.popoverPresentationController?.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 0, height: 0)
        top.present(share, animated: true)
    }
}
