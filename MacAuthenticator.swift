import Cocoa
import Carbon
import CryptoKit
import CoreImage
import Security
import ServiceManagement
import UniformTypeIdentifiers

// MARK: - Versão do App
// Atualizada automaticamente pelo deploy.sh. O build.sh copia este valor para o Info.plist
// e o verificador de atualizações compara com a tag da última release no GitHub.

enum AppInfo {
    static let version = "1.0.0"
    static let githubRepo = "wassupandre/MacAuthenticator"
    static let releaseAssetName = "MacAuthenticator.zip"
}

// MARK: - Localização (Multi-idiomas)

enum L10n {
    enum Lang: String {
        case en, pt, es, fr, de, it, ja, zh
    }

    // Detecta o idioma mais prioritário configurado no macOS (Ajustes do Sistema > Idioma e Região)
    static let current: Lang = {
        for identifier in Locale.preferredLanguages {
            let code = identifier.lowercased()
            if code.hasPrefix("pt") { return .pt }
            if code.hasPrefix("en") { return .en }
            if code.hasPrefix("es") { return .es }
            if code.hasPrefix("fr") { return .fr }
            if code.hasPrefix("de") { return .de }
            if code.hasPrefix("it") { return .it }
            if code.hasPrefix("ja") { return .ja }
            if code.hasPrefix("zh") { return .zh }
        }
        return .en
    }()

    enum Key {
        case unnamed
        case dragToReorder
        case moveToRemoved
        case clickToCopy
        case copied
        case invalid
        case noAccountsTitle
        case noAccountsSubtitle
        case removedHeader
        case back
        case noRemovedAccounts
        case restore
        case deleteForever
        case importQRMenu
        case removedMenu
        case removedMenuCount
        case configureShortcutMenu
        case configureShortcutMenuValue
        case shortcutWindowTitle
        case shortcutPrompt
        case shortcutPressKeys
        case shortcutModifierRequired
        case shortcutInUseError
        case clearShortcut
        case cancel
        case ok
        case autoStart
        case quitApp
        case checkForUpdates
        case checkingForUpdates
        case upToDate
        case updateFailed
        case updateNotWritable
        case selectQRTitle
        case noQRDetected
        case unsupportedQR
        case alreadyRegistered
        case keychainSaveError
        case missingBatches
    }

    static func tr(_ key: Key) -> String {
        return translations[current]?[key] ?? translations[.en]![key]!
    }

    static func removedMenuTitle(count: Int) -> String {
        if count == 0 { return tr(.removedMenu) }
        return String(format: tr(.removedMenuCount), count)
    }

    static func shortcutMenuTitle(_ display: String?) -> String {
        guard let display = display, !display.isEmpty else {
            return tr(.configureShortcutMenu)
        }
        return String(format: tr(.configureShortcutMenuValue), display)
    }

    private static let translations: [Lang: [Key: String]] = [
        .en: [
            .unnamed: "Unnamed",
            .dragToReorder: "Drag to reorder",
            .moveToRemoved: "Move to Removed",
            .clickToCopy: "Click to copy",
            .copied: "Copied!",
            .invalid: "INVALID",
            .noAccountsTitle: "No accounts registered",
            .noAccountsSubtitle: "Right-click the menu bar icon to import",
            .removedHeader: "Removed",
            .back: "‹ Back",
            .noRemovedAccounts: "No removed accounts",
            .restore: "Restore",
            .deleteForever: "Delete permanently",
            .importQRMenu: "Import QR code…",
            .removedMenu: "Removed",
            .removedMenuCount: "Removed (%d)",
            .configureShortcutMenu: "Configure shortcut…",
            .configureShortcutMenuValue: "Configure shortcut (%@)…",
            .shortcutWindowTitle: "Configure Shortcut",
            .shortcutPrompt: "Press the desired key combination to open macAuthenticator:",
            .shortcutPressKeys: "Waiting for keys…",
            .shortcutModifierRequired: "Use at least one modifier key (⌘, ⌥, ⌃ or ⇧).",
            .shortcutInUseError: "This shortcut is already reserved by the system or another app.",
            .clearShortcut: "Clear",
            .cancel: "Cancel",
            .ok: "OK",
            .autoStart: "Launch at login",
            .quitApp: "Quit macAuthenticator",
            .checkForUpdates: "Check for updates…",
            .checkingForUpdates: "Checking for updates…",
            .upToDate: "You're up to date! macAuthenticator %@ is the latest version.",
            .updateFailed: "Could not update macAuthenticator.",
            .updateNotWritable: "Move macAuthenticator.app to a folder you can write to (such as Applications) and try again.",
            .selectQRTitle: "Select the QR code images (you can choose several)",
            .noQRDetected: "No QR code was detected in the image.",
            .unsupportedQR: "The QR code does not contain supported 2FA accounts.",
            .alreadyRegistered: "These accounts are already registered (also check Removed).",
            .keychainSaveError: "Could not save accounts to the macOS Keychain.",
            .missingBatches: "This Google Authenticator export has %d QR codes, but only %d were imported. In the Authenticator, tap “Next” to show the other codes and import them too (you can select several images at once)."
        ],
        .pt: [
            .unnamed: "Sem nome",
            .dragToReorder: "Arraste para reordenar",
            .moveToRemoved: "Mover para Removidos",
            .clickToCopy: "Clique para copiar",
            .copied: "Copiado!",
            .invalid: "INVÁLIDO",
            .noAccountsTitle: "Nenhuma conta cadastrada",
            .noAccountsSubtitle: "Clique com o botão direito no ícone para importar",
            .removedHeader: "Removidos",
            .back: "‹ Voltar",
            .noRemovedAccounts: "Nenhuma conta removida",
            .restore: "Restaurar",
            .deleteForever: "Excluir permanentemente",
            .importQRMenu: "Importar QR code…",
            .removedMenu: "Removidos",
            .removedMenuCount: "Removidos (%d)",
            .configureShortcutMenu: "Configurar atalho…",
            .configureShortcutMenuValue: "Configurar atalho (%@)…",
            .shortcutWindowTitle: "Configurar Atalho",
            .shortcutPrompt: "Pressione a combinação de teclas desejada para abrir o macAuthenticator:",
            .shortcutPressKeys: "Aguardando teclas…",
            .shortcutModifierRequired: "Use pelo menos uma tecla modificadora (⌘, ⌥, ⌃ ou ⇧).",
            .shortcutInUseError: "Este atalho já está reservado pelo sistema ou outro aplicativo.",
            .clearShortcut: "Limpar",
            .cancel: "Cancelar",
            .ok: "OK",
            .autoStart: "Início automático",
            .quitApp: "Sair do macAuthenticator",
            .checkForUpdates: "Verificar atualizações…",
            .checkingForUpdates: "Verificando atualizações…",
            .upToDate: "Você já está na versão mais recente (macAuthenticator %@).",
            .updateFailed: "Não foi possível atualizar o macAuthenticator.",
            .updateNotWritable: "Mova o macAuthenticator.app para uma pasta com permissão de escrita (como Aplicativos) e tente novamente.",
            .selectQRTitle: "Selecione as imagens dos QR codes (é possível escolher várias)",
            .noQRDetected: "Nenhum QR code foi detectado na imagem.",
            .unsupportedQR: "O QR code não contém contas 2FA suportadas.",
            .alreadyRegistered: "Essas contas já estão cadastradas (verifique também em Removidos).",
            .keychainSaveError: "Não foi possível salvar as contas no Keychain do macOS.",
            .missingBatches: "Esta exportação do Google Authenticator tem %d QR codes, mas só %d foram importados. No Authenticator, toque em “Próximo” para ver os outros códigos e importe-os também (é possível selecionar várias imagens de uma vez)."
        ],
        .es: [
            .unnamed: "Sin nombre",
            .dragToReorder: "Arrastra para reordenar",
            .moveToRemoved: "Mover a Eliminados",
            .clickToCopy: "Haz clic para copiar",
            .copied: "¡Copiado!",
            .invalid: "INVÁLIDO",
            .noAccountsTitle: "No hay cuentas registradas",
            .noAccountsSubtitle: "Haz clic derecho en el ícono para importar",
            .removedHeader: "Eliminados",
            .back: "‹ Volver",
            .noRemovedAccounts: "No hay cuentas eliminadas",
            .restore: "Restaurar",
            .deleteForever: "Eliminar permanentemente",
            .importQRMenu: "Importar código QR…",
            .removedMenu: "Eliminados",
            .removedMenuCount: "Eliminados (%d)",
            .configureShortcutMenu: "Configurar atajo…",
            .configureShortcutMenuValue: "Configurar atajo (%@)…",
            .shortcutWindowTitle: "Configurar Atajo",
            .shortcutPrompt: "Presiona la combinación de teclas deseada para abrir macAuthenticator:",
            .shortcutPressKeys: "Esperando teclas…",
            .shortcutModifierRequired: "Usa al menos una tecla modificadora (⌘, ⌥, ⌃ o ⇧).",
            .shortcutInUseError: "Este atajo ya está reservado por el sistema u otra aplicación.",
            .clearShortcut: "Limpiar",
            .cancel: "Cancelar",
            .ok: "OK",
            .autoStart: "Inicio automático",
            .quitApp: "Salir de macAuthenticator",
            .checkForUpdates: "Buscar actualizaciones…",
            .checkingForUpdates: "Buscando actualizaciones…",
            .upToDate: "Ya tienes la versión más reciente (macAuthenticator %@).",
            .updateFailed: "No se pudo actualizar macAuthenticator.",
            .updateNotWritable: "Mueve macAuthenticator.app a una carpeta con permiso de escritura (como Aplicaciones) e inténtalo de nuevo.",
            .selectQRTitle: "Selecciona las imágenes de los códigos QR (puedes elegir varias)",
            .noQRDetected: "No se detectó ningún código QR en la imagen.",
            .unsupportedQR: "El código QR no contiene cuentas 2FA compatibles.",
            .alreadyRegistered: "Estas cuentas ya están registradas (revisa también en Eliminados).",
            .keychainSaveError: "No se pudieron guardar las cuentas en el Llavero de macOS.",
            .missingBatches: "Esta exportación de Google Authenticator tiene %d códigos QR, pero solo se importaron %d. En Authenticator, toca “Siguiente” para ver los demás e impórtalos también (puedes seleccionar varias imágenes a la vez)."
        ],
        .fr: [
            .unnamed: "Sans nom",
            .dragToReorder: "Glisser pour réorganiser",
            .moveToRemoved: "Déplacer vers Supprimés",
            .clickToCopy: "Cliquer pour copier",
            .copied: "Copié !",
            .invalid: "INVALIDE",
            .noAccountsTitle: "Aucun compte enregistré",
            .noAccountsSubtitle: "Faites un clic droit sur l’icône pour importer",
            .removedHeader: "Supprimés",
            .back: "‹ Retour",
            .noRemovedAccounts: "Aucun compte supprimé",
            .restore: "Restaurer",
            .deleteForever: "Supprimer définitivement",
            .importQRMenu: "Importer un code QR…",
            .removedMenu: "Supprimés",
            .removedMenuCount: "Supprimés (%d)",
            .configureShortcutMenu: "Configurer le raccourci…",
            .configureShortcutMenuValue: "Configurer le raccourci (%@)…",
            .shortcutWindowTitle: "Configurer le raccourci",
            .shortcutPrompt: "Appuyez sur la combinaison de touches souhaitée pour ouvrir macAuthenticator :",
            .shortcutPressKeys: "En attente des touches…",
            .shortcutModifierRequired: "Utilisez au moins une touche de modification (⌘, ⌥, ⌃ ou ⇧).",
            .shortcutInUseError: "Ce raccourci est déjà réservé par le système ou une autre application.",
            .clearShortcut: "Effacer",
            .cancel: "Annuler",
            .ok: "OK",
            .autoStart: "Lancement automatique",
            .quitApp: "Quitter macAuthenticator",
            .checkForUpdates: "Rechercher des mises à jour…",
            .checkingForUpdates: "Recherche de mises à jour…",
            .upToDate: "Vous utilisez déjà la dernière version (macAuthenticator %@).",
            .updateFailed: "Impossible de mettre à jour macAuthenticator.",
            .updateNotWritable: "Déplacez macAuthenticator.app dans un dossier accessible en écriture (comme Applications) et réessayez.",
            .selectQRTitle: "Sélectionnez les images des codes QR (plusieurs possibles)",
            .noQRDetected: "Aucun code QR n’a été détecté dans l’image.",
            .unsupportedQR: "Le code QR ne contient pas de comptes 2FA pris en charge.",
            .alreadyRegistered: "Ces comptes sont déjà enregistrés (vérifiez aussi Supprimés).",
            .keychainSaveError: "Impossible d’enregistrer les comptes dans le Trousseau macOS.",
            .missingBatches: "Cette exportation de Google Authenticator contient %d codes QR, mais seuls %d ont été importés. Dans Authenticator, touchez « Suivant » pour afficher les autres et importez-les aussi (vous pouvez sélectionner plusieurs images à la fois)."
        ],
        .de: [
            .unnamed: "Unbenannt",
            .dragToReorder: "Ziehen zum Neuordnen",
            .moveToRemoved: "In Entfernt verschieben",
            .clickToCopy: "Zum Kopieren klicken",
            .copied: "Kopiert!",
            .invalid: "UNGÜLTIG",
            .noAccountsTitle: "Keine Konten registriert",
            .noAccountsSubtitle: "Rechtsklick auf das Symbol zum Importieren",
            .removedHeader: "Entfernt",
            .back: "‹ Zurück",
            .noRemovedAccounts: "Keine entfernten Konten",
            .restore: "Wiederherstellen",
            .deleteForever: "Endgültig löschen",
            .importQRMenu: "QR-Code importieren…",
            .removedMenu: "Entfernt",
            .removedMenuCount: "Entfernt (%d)",
            .configureShortcutMenu: "Kurzbefehl festlegen…",
            .configureShortcutMenuValue: "Kurzbefehl festlegen (%@)…",
            .shortcutWindowTitle: "Kurzbefehl festlegen",
            .shortcutPrompt: "Drücken Sie die gewünschte Tastenkombination für macAuthenticator:",
            .shortcutPressKeys: "Warte auf Tasten…",
            .shortcutModifierRequired: "Verwenden Sie mindestens eine Sondertaste (⌘, ⌥, ⌃ oder ⇧).",
            .shortcutInUseError: "Dieser Kurzbefehl ist bereits vom System oder einer anderen App belegt.",
            .clearShortcut: "Löschen",
            .cancel: "Abbrechen",
            .ok: "OK",
            .autoStart: "Autostart",
            .quitApp: "macAuthenticator beenden",
            .checkForUpdates: "Nach Updates suchen…",
            .checkingForUpdates: "Suche nach Updates…",
            .upToDate: "Sie verwenden bereits die neueste Version (macAuthenticator %@).",
            .updateFailed: "macAuthenticator konnte nicht aktualisiert werden.",
            .updateNotWritable: "Verschieben Sie macAuthenticator.app in einen beschreibbaren Ordner (z. B. Programme) und versuchen Sie es erneut.",
            .selectQRTitle: "QR-Code-Bilder auswählen (mehrere möglich)",
            .noQRDetected: "Im Bild wurde kein QR-Code erkannt.",
            .unsupportedQR: "Der QR-Code enthält keine unterstützten 2FA-Konten.",
            .alreadyRegistered: "Diese Konten sind bereits registriert (prüfen Sie auch Entfernt).",
            .keychainSaveError: "Konten konnten nicht im macOS-Schlüsselbund gespeichert werden.",
            .missingBatches: "Dieser Google-Authenticator-Export besteht aus %d QR-Codes, importiert wurden aber nur %d. Tippen Sie im Authenticator auf „Weiter“, um die anderen anzuzeigen, und importieren Sie sie ebenfalls (mehrere Bilder gleichzeitig möglich)."
        ],
        .it: [
            .unnamed: "Senza nome",
            .dragToReorder: "Trascina per riordinare",
            .moveToRemoved: "Sposta in Rimossi",
            .clickToCopy: "Fai clic per copiare",
            .copied: "Copiato!",
            .invalid: "NON VALIDO",
            .noAccountsTitle: "Nessun account registrato",
            .noAccountsSubtitle: "Fai clic destro sull'icona per importare",
            .removedHeader: "Rimossi",
            .back: "‹ Indietro",
            .noRemovedAccounts: "Nessun account rimosso",
            .restore: "Ripristina",
            .deleteForever: "Elimina definitivamente",
            .importQRMenu: "Importa codice QR…",
            .removedMenu: "Rimossi",
            .removedMenuCount: "Rimossi (%d)",
            .configureShortcutMenu: "Configura scorciatoia…",
            .configureShortcutMenuValue: "Configura scorciatoia (%@)…",
            .shortcutWindowTitle: "Configura scorciatoia",
            .shortcutPrompt: "Premi la combinazione di tasti desiderata per aprire macAuthenticator:",
            .shortcutPressKeys: "In attesa dei tasti…",
            .shortcutModifierRequired: "Usa almeno un tasto modificatore (⌘, ⌥, ⌃ o ⇧).",
            .shortcutInUseError: "Questa scorciatoia è già riservata dal sistema o da un'altra app.",
            .clearShortcut: "Cancella",
            .cancel: "Annulla",
            .ok: "OK",
            .autoStart: "Avvio automatico",
            .quitApp: "Esci da macAuthenticator",
            .checkForUpdates: "Verifica aggiornamenti…",
            .checkingForUpdates: "Verifica aggiornamenti in corso…",
            .upToDate: "Stai già usando la versione più recente (macAuthenticator %@).",
            .updateFailed: "Impossibile aggiornare macAuthenticator.",
            .updateNotWritable: "Sposta macAuthenticator.app in una cartella con permessi di scrittura (come Applicazioni) e riprova.",
            .selectQRTitle: "Seleziona le immagini dei codici QR (anche più di una)",
            .noQRDetected: "Nessun codice QR rilevato nell'immagine.",
            .unsupportedQR: "Il codice QR non contiene account 2FA supportati.",
            .alreadyRegistered: "Questi account sono già registrati (controlla anche Rimossi).",
            .keychainSaveError: "Impossibile salvare gli account nel Portachiavi di macOS.",
            .missingBatches: "Questa esportazione di Google Authenticator ha %d codici QR, ma ne sono stati importati solo %d. In Authenticator tocca “Avanti” per vedere gli altri e importa anche quelli (puoi selezionare più immagini insieme)."
        ],
        .ja: [
            .unnamed: "名称未設定",
            .dragToReorder: "ドラッグして並べ替え",
            .moveToRemoved: "削除済みに移動",
            .clickToCopy: "クリックしてコピー",
            .copied: "コピーしました",
            .invalid: "無効",
            .noAccountsTitle: "登録されたアカウントがありません",
            .noAccountsSubtitle: "アイコンを右クリックしてインポート",
            .removedHeader: "削除済み",
            .back: "‹ 戻る",
            .noRemovedAccounts: "削除済みのアカウントはありません",
            .restore: "復元",
            .deleteForever: "完全に削除",
            .importQRMenu: "QRコードを読み込む…",
            .removedMenu: "削除済み",
            .removedMenuCount: "削除済み (%d)",
            .configureShortcutMenu: "ショートカットを設定…",
            .configureShortcutMenuValue: "ショートカットを設定 (%@)…",
            .shortcutWindowTitle: "ショートカットを設定",
            .shortcutPrompt: "macAuthenticator を開くキーの組み合わせを押してください：",
            .shortcutPressKeys: "キー入力を待機中…",
            .shortcutModifierRequired: "修飾キー（⌘、⌥、⌃、⇧）を1つ以上含めてください。",
            .shortcutInUseError: "このショートカットはシステムまたは他のアプリで使用されています。",
            .clearShortcut: "クリア",
            .cancel: "キャンセル",
            .ok: "OK",
            .autoStart: "ログイン時に開く",
            .quitApp: "macAuthenticator を終了",
            .checkForUpdates: "アップデートを確認…",
            .checkingForUpdates: "アップデートを確認中…",
            .upToDate: "最新バージョンを使用しています（macAuthenticator %@）。",
            .updateFailed: "macAuthenticator をアップデートできませんでした。",
            .updateNotWritable: "macAuthenticator.app を書き込み可能なフォルダ（アプリケーションなど）に移動して、もう一度お試しください。",
            .selectQRTitle: "QRコード画像を選択（複数選択可）",
            .noQRDetected: "画像からQRコードが検出されませんでした。",
            .unsupportedQR: "対応している2FAアカウントが含まれていません。",
            .alreadyRegistered: "これらのアカウントは既に登録されています（削除済みも確認してください）。",
            .keychainSaveError: "macOS キーチェーンにアカウントを保存できませんでした。",
            .missingBatches: "この Google Authenticator のエクスポートには %d 個の QR コードがありますが、インポートされたのは %d 個だけです。Authenticator で「次へ」をタップして残りのコードも表示し、インポートしてください（複数の画像をまとめて選択できます）。"
        ],
        .zh: [
            .unnamed: "未命名",
            .dragToReorder: "拖动以重新排序",
            .moveToRemoved: "移至已移除",
            .clickToCopy: "点击复制",
            .copied: "已复制！",
            .invalid: "无效",
            .noAccountsTitle: "暂无已注册账户",
            .noAccountsSubtitle: "右键点击图标以导入二维码",
            .removedHeader: "已移除",
            .back: "‹ 返回",
            .noRemovedAccounts: "暂无已移除账户",
            .restore: "恢复",
            .deleteForever: "永久删除",
            .importQRMenu: "导入二维码…",
            .removedMenu: "已移除",
            .removedMenuCount: "已移除 (%d)",
            .configureShortcutMenu: "设置快捷键…",
            .configureShortcutMenuValue: "设置快捷键 (%@)…",
            .shortcutWindowTitle: "设置快捷键",
            .shortcutPrompt: "请按下用于打开 macAuthenticator 的组合键：",
            .shortcutPressKeys: "等待按键…",
            .shortcutModifierRequired: "请至少使用一个修饰键（⌘、⌥、⌃ 或 ⇧）。",
            .shortcutInUseError: "此快捷键已被系统或其他应用占用。",
            .clearShortcut: "清除",
            .cancel: "取消",
            .ok: "OK",
            .autoStart: "开机自动启动",
            .quitApp: "退出 macAuthenticator",
            .checkForUpdates: "检查更新…",
            .checkingForUpdates: "正在检查更新…",
            .upToDate: "已是最新版本（macAuthenticator %@）。",
            .updateFailed: "无法更新 macAuthenticator。",
            .updateNotWritable: "请将 macAuthenticator.app 移动到可写入的文件夹（例如“应用程序”）后重试。",
            .selectQRTitle: "选择二维码图片（可多选）",
            .noQRDetected: "未在图片中检测到二维码。",
            .unsupportedQR: "该二维码不包含受支持的 2FA 账户。",
            .alreadyRegistered: "这些账户已注册（请同时检查“已移除”列表）。",
            .keychainSaveError: "无法将账户保存到 macOS 钥匙串。",
            .missingBatches: "此 Google 身份验证器导出包含 %d 个二维码，但只导入了 %d 个。请在身份验证器中点按“下一个”显示其余二维码并一并导入（可一次选择多张图片）。"
        ]
    ]
}

// MARK: - Atalho Global (Carbon HotKey)

struct ShortcutConfig: Codable, Equatable {
    var keyCode: UInt32
    var carbonModifiers: UInt32
    var displayString: String

    static func carbonModifiers(from flags: NSEvent.ModifierFlags) -> UInt32 {
        var mods: UInt32 = 0
        if flags.contains(.command) { mods |= UInt32(cmdKey) }
        if flags.contains(.option) { mods |= UInt32(optionKey) }
        if flags.contains(.control) { mods |= UInt32(controlKey) }
        if flags.contains(.shift) { mods |= UInt32(shiftKey) }
        return mods
    }

    static func format(keyCode: UInt32, flags: NSEvent.ModifierFlags) -> String {
        var result = ""
        if flags.contains(.control) { result += "⌃" }
        if flags.contains(.option) { result += "⌥" }
        if flags.contains(.shift) { result += "⇧" }
        if flags.contains(.command) { result += "⌘" }
        result += keyName(for: keyCode)
        return result
    }

    static func keyName(for keyCode: UInt32) -> String {
        let specialKeys: [UInt32: String] = [
            36: "↩", 48: "⇥", 49: "Space", 51: "⌫", 53: "⎋",
            117: "⌦", 123: "←", 124: "→", 125: "↓", 126: "↑",
            122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6",
            98: "F7", 100: "F8", 101: "F9", 109: "F10", 103: "F11", 111: "F12"
        ]
        if let special = specialKeys[keyCode] {
            return special
        }

        // Traduz o keyCode físico usando o layout de teclado atual do macOS
        if let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
           let rawPtr = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) {
            let layoutData = unsafeBitCast(rawPtr, to: CFData.self)
            let layoutPtr = unsafeBitCast(CFDataGetBytePtr(layoutData), to: UnsafePointer<UCKeyboardLayout>.self)
            var deadKeyState: UInt32 = 0
            var chars = [UniChar](repeating: 0, count: 4)
            var actualLength = 0

            let status = UCKeyTranslate(
                layoutPtr,
                UInt16(keyCode),
                UInt16(kUCKeyActionDisplay),
                0,
                UInt32(LMGetKbdType()),
                OptionBits(kUCKeyTranslateNoDeadKeysBit),
                &deadKeyState,
                chars.count,
                &actualLength,
                &chars
            )
            if status == noErr && actualLength > 0 {
                return String(utf16CodeUnits: chars, count: actualLength).uppercased()
            }
        }
        return "Key(\(keyCode))"
    }
}

final class GlobalHotKeyManager {
    static let shared = GlobalHotKeyManager()

    private let defaultsKey = "com.macauthenticator.globalShortcut"
    private let signature: OSType = 0x4D414341 // 'MACA'
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?
    var onTrigger: (() -> Void)?

    private(set) var currentShortcut: ShortcutConfig?

    private init() {
        installEventHandler()
        if let data = UserDefaults.standard.data(forKey: defaultsKey),
           let saved = try? JSONDecoder().decode(ShortcutConfig.self, from: data) {
            _ = apply(saved, persist: false)
        }
    }

    private func installEventHandler() {
        var eventSpec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        InstallEventHandler(
            GetApplicationEventTarget(),
            { _, _, _ -> OSStatus in
                DispatchQueue.main.async {
                    GlobalHotKeyManager.shared.onTrigger?()
                }
                return noErr
            },
            1,
            &eventSpec,
            nil,
            &eventHandlerRef
        )
    }

    @discardableResult
    func apply(_ shortcut: ShortcutConfig?, persist: Bool = true) -> Bool {
        // Libera temporariamente o atalho anterior para testar o novo
        if let existing = hotKeyRef {
            UnregisterEventHotKey(existing)
            hotKeyRef = nil
        }

        guard let shortcut = shortcut else {
            currentShortcut = nil
            if persist {
                UserDefaults.standard.removeObject(forKey: defaultsKey)
            }
            return true
        }

        let hotKeyID = EventHotKeyID(signature: signature, id: 1)
        var newRef: EventHotKeyRef?
        let status = RegisterEventHotKey(
            shortcut.keyCode,
            shortcut.carbonModifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &newRef
        )

        if status == noErr, let validRef = newRef {
            hotKeyRef = validRef
            currentShortcut = shortcut
            if persist, let data = try? JSONEncoder().encode(shortcut) {
                UserDefaults.standard.set(data, forKey: defaultsKey)
            }
            return true
        } else {
            // Se falhar (atalho ocupado pelo sistema), restaura o anterior se houver
            if let previous = currentShortcut {
                var restoreRef: EventHotKeyRef?
                if RegisterEventHotKey(
                    previous.keyCode,
                    previous.carbonModifiers,
                    hotKeyID,
                    GetApplicationEventTarget(),
                    0,
                    &restoreRef
                ) == noErr {
                    hotKeyRef = restoreRef
                }
            }
            return false
        }
    }

    func suspend() {
        if let existing = hotKeyRef {
            UnregisterEventHotKey(existing)
            hotKeyRef = nil
        }
    }

    func resume() {
        if hotKeyRef == nil, let shortcut = currentShortcut {
            let hotKeyID = EventHotKeyID(signature: signature, id: 1)
            var ref: EventHotKeyRef?
            if RegisterEventHotKey(
                shortcut.keyCode,
                shortcut.carbonModifiers,
                hotKeyID,
                GetApplicationEventTarget(),
                0,
                &ref
            ) == noErr {
                hotKeyRef = ref
            }
        }
    }
}

// Campo visual que escuta a combinação de teclas digitada pelo usuário
final class ShortcutRecorderField: NSView {
    var capturedShortcut: ShortcutConfig? {
        didSet { updateDisplay() }
    }
    var onShortcutChanged: ((ShortcutConfig?) -> Void)?
    var onValidationMessage: ((String?) -> Void)?

    private let label = NSTextField(labelWithString: "")

    override var acceptsFirstResponder: Bool { true }

    init(initial: ShortcutConfig?) {
        self.capturedShortcut = initial
        super.init(frame: .zero)

        wantsLayer = true
        layer?.cornerRadius = 8
        layer?.borderWidth = 1.5
        layer?.borderColor = NSColor.controlAccentColor.cgColor
        layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor

        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: 260).isActive = true
        heightAnchor.constraint(equalToConstant: 38).isActive = true

        label.translatesAutoresizingMaskIntoConstraints = false
        label.alignment = .center
        label.font = .monospacedSystemFont(ofSize: 15, weight: .semibold)
        addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: centerXAnchor),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 12),
            label.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -12)
        ])

        updateDisplay()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) não implementado") }

    private func updateDisplay() {
        if let shortcut = capturedShortcut {
            label.stringValue = shortcut.displayString
            label.textColor = .labelColor
        } else {
            label.stringValue = L10n.tr(.shortcutPressKeys)
            label.textColor = .secondaryLabelColor
        }
    }

    override func mouseDown(with event: NSEvent) {
        window?.makeFirstResponder(self)
    }

    override func keyDown(with event: NSEvent) {
        let relevantFlags = event.modifierFlags.intersection([.command, .option, .control, .shift])

        // Esc sozinho cancela a janela
        if event.keyCode == 53 && relevantFlags.isEmpty {
            window?.performClose(nil)
            return
        }

        // Exige pelo menos uma tecla modificadora (Command, Option, Control ou Shift)
        guard !relevantFlags.isEmpty else {
            NSSound.beep()
            onValidationMessage?(L10n.tr(.shortcutModifierRequired))
            return
        }

        let carbonMods = ShortcutConfig.carbonModifiers(from: relevantFlags)
        let display = ShortcutConfig.format(keyCode: UInt32(event.keyCode), flags: relevantFlags)
        let config = ShortcutConfig(
            keyCode: UInt32(event.keyCode),
            carbonModifiers: carbonMods,
            displayString: display
        )

        capturedShortcut = config
        onValidationMessage?(nil)
        onShortcutChanged?(config)
    }
}

final class ShortcutWindowController: NSObject, NSWindowDelegate {
    private var window: NSWindow?
    private var recorder: ShortcutRecorderField?
    private var statusLabel: NSTextField?
    private var okButton: NSButton?
    private var onSaved: (() -> Void)?

    func show(onSaved: @escaping () -> Void) {
        self.onSaved = onSaved

        // Suspende o atalho atual enquanto a janela escuta para não disparar o popover durante a gravação
        GlobalHotKeyManager.shared.suspend()

        if let existing = window {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 340, height: 175),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        win.title = L10n.tr(.shortcutWindowTitle)
        win.isReleasedWhenClosed = false
        win.delegate = self

        let prompt = NSTextField(wrappingLabelWithString: L10n.tr(.shortcutPrompt))
        prompt.font = .systemFont(ofSize: 12)
        prompt.alignment = .center
        prompt.widthAnchor.constraint(equalToConstant: 290).isActive = true

        let initial = GlobalHotKeyManager.shared.currentShortcut
        let recorderField = ShortcutRecorderField(initial: initial)
        self.recorder = recorderField

        let feedback = NSTextField(labelWithString: "")
        feedback.font = .systemFont(ofSize: 11)
        feedback.textColor = .systemRed
        feedback.alignment = .center
        self.statusLabel = feedback

        let clearBtn = NSButton(title: L10n.tr(.clearShortcut), target: self, action: #selector(clearPressed))
        clearBtn.bezelStyle = .rounded

        let cancelBtn = NSButton(title: L10n.tr(.cancel), target: self, action: #selector(cancelPressed))
        cancelBtn.bezelStyle = .rounded

        let saveBtn = NSButton(title: L10n.tr(.ok), target: self, action: #selector(okPressed))
        saveBtn.bezelStyle = .rounded
        saveBtn.keyEquivalent = "\r"
        self.okButton = saveBtn

        recorderField.onValidationMessage = { [weak feedback] message in
            feedback?.stringValue = message ?? ""
        }

        let spacer = NSView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let buttonsRow = NSStackView(views: [clearBtn, spacer, cancelBtn, saveBtn])
        buttonsRow.orientation = .horizontal
        buttonsRow.alignment = .centerY
        buttonsRow.spacing = 8
        buttonsRow.widthAnchor.constraint(equalToConstant: 290).isActive = true

        let mainStack = NSStackView(views: [prompt, recorderField, feedback, buttonsRow])
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.orientation = .vertical
        mainStack.alignment = .centerX
        mainStack.spacing = 10

        let content = NSView()
        content.addSubview(mainStack)
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: content.topAnchor, constant: 18),
            mainStack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            mainStack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            mainStack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16)
        ])

        win.contentView = content
        win.center()
        self.window = win

        NSApp.activate(ignoringOtherApps: true)
        win.makeKeyAndOrderFront(nil)
        win.makeFirstResponder(recorderField)
    }

    @objc private func clearPressed() {
        recorder?.capturedShortcut = nil
        statusLabel?.stringValue = ""
        if let rec = recorder {
            window?.makeFirstResponder(rec)
        }
    }

    @objc private func cancelPressed() {
        GlobalHotKeyManager.shared.resume()
        window?.close()
        window = nil
    }

    @objc private func okPressed() {
        let chosen = recorder?.capturedShortcut
        if GlobalHotKeyManager.shared.apply(chosen) {
            onSaved?()
            window?.close()
            window = nil
        } else {
            NSSound.beep()
            statusLabel?.stringValue = L10n.tr(.shortcutInUseError)
        }
    }

    func windowWillClose(_ notification: Notification) {
        GlobalHotKeyManager.shared.resume()
        window = nil
    }
}

// MARK: - Modelo

enum OTPType: String, Codable {
    case totp    // tempo, secret base32
    case hotp    // contador, secret base32
    case hex     // tempo, secret hexadecimal
    case hhex    // contador, secret hexadecimal
    case steam   // Steam Guard (tempo, base32, 5 caracteres)
    case battle  // Battle.net (tempo, hexadecimal, 8 dígitos)
}

enum OTPAlgorithm: String, Codable {
    case sha1, sha256, sha512
}

struct OTPEntry: Codable {
    var id = UUID()
    var issuer: String
    var account: String
    var secret: String
    var type: OTPType = .totp
    var algorithm: OTPAlgorithm = .sha1
    var digits: Int = 6
    var period: Int = 30
    var counter: UInt64 = 0
}

// Estrutura unificada para salvar contas ativas e removidas no Keychain
struct VaultData: Codable {
    var active: [OTPEntry]
    var removed: [OTPEntry]
}

// MARK: - Lógica OTP

enum OTP {
    static let steamAlphabet = Array("23456789BCDFGHJKMNPQRTVWXY")

    static func base32Decode(_ input: String) -> Data? {
        let alphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567")
        var bits = 0
        var value = 0
        var output = [UInt8]()
        let clean = input.uppercased().filter { $0 != " " && $0 != "-" && $0 != "=" }
        for ch in clean {
            guard let idx = alphabet.firstIndex(of: ch) else { return nil }
            value = (value << 5) | idx
            bits += 5
            if bits >= 8 {
                output.append(UInt8((value >> (bits - 8)) & 0xFF))
                bits -= 8
            }
        }
        return Data(output)
    }

    static func base32Encode(_ data: Data) -> String {
        let alphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567")
        var output = ""
        var buffer = 0
        var bits = 0
        for byte in data {
            buffer = (buffer << 8) | Int(byte)
            bits += 8
            while bits >= 5 {
                output.append(alphabet[(buffer >> (bits - 5)) & 31])
                bits -= 5
            }
            buffer &= (1 << bits) - 1
        }
        if bits > 0 {
            output.append(alphabet[(buffer << (5 - bits)) & 31])
        }
        return output
    }

    static func hexDecode(_ input: String) -> Data? {
        let clean = input.filter { $0 != " " && $0 != "-" }
        guard clean.count % 2 == 0 else { return nil }
        var data = Data()
        var index = clean.startIndex
        while index < clean.endIndex {
            let next = clean.index(index, offsetBy: 2)
            guard let byte = UInt8(clean[index..<next], radix: 16) else { return nil }
            data.append(byte)
            index = next
        }
        return data
    }

    static func hmac(_ algorithm: OTPAlgorithm, key: Data, message: Data) -> [UInt8] {
        let symmetricKey = SymmetricKey(data: key)
        switch algorithm {
        case .sha1:
            return Array(HMAC<Insecure.SHA1>.authenticationCode(for: message, using: symmetricKey))
        case .sha256:
            return Array(HMAC<SHA256>.authenticationCode(for: message, using: symmetricKey))
        case .sha512:
            return Array(HMAC<SHA512>.authenticationCode(for: message, using: symmetricKey))
        }
    }

    static func truncate(_ hash: [UInt8]) -> UInt32 {
        let offset = Int(hash[hash.count - 1] & 0x0F)
        return (UInt32(hash[offset] & 0x7F) << 24)
            | (UInt32(hash[offset + 1]) << 16)
            | (UInt32(hash[offset + 2]) << 8)
            | UInt32(hash[offset + 3])
    }

    static func counterData(_ counter: UInt64) -> Data {
        var be = counter.bigEndian
        return Data(bytes: &be, count: 8)
    }

    static func generate(_ entry: OTPEntry, at date: Date = Date()) -> String? {
        guard (1...10).contains(entry.digits), entry.period > 0 else { return nil }

        let key: Data?
        switch entry.type {
        case .totp, .hotp, .steam:
            key = base32Decode(entry.secret)
        case .hex, .hhex, .battle:
            key = hexDecode(entry.secret)
        }
        guard let keyData = key, !keyData.isEmpty else { return nil }

        let counter: UInt64
        switch entry.type {
        case .hotp, .hhex:
            counter = entry.counter
        default:
            counter = UInt64(date.timeIntervalSince1970) / UInt64(entry.period)
        }

        let hash = hmac(entry.algorithm, key: keyData, message: counterData(counter))
        var number = truncate(hash)

        switch entry.type {
        case .steam:
            var code = ""
            for _ in 0..<5 {
                code.append(steamAlphabet[Int(number % UInt32(steamAlphabet.count))])
                number /= UInt32(steamAlphabet.count)
            }
            return code
        case .battle:
            return pad(number % 100_000_000, to: 8)
        default:
            var mod: UInt64 = 1
            for _ in 0..<entry.digits { mod *= 10 }
            let codeValue = UInt32(UInt64(number) % mod)
            return pad(codeValue, to: entry.digits)
        }
    }

    static func pad(_ value: UInt32, to length: Int) -> String {
        let s = String(value)
        return String(repeating: "0", count: max(0, length - s.count)) + s
    }

    static func secondsRemaining(_ entry: OTPEntry, at date: Date = Date()) -> Int? {
        guard entry.period > 0 else { return nil }
        switch entry.type {
        case .hotp, .hhex:
            return nil
        default:
            return entry.period - (Int(date.timeIntervalSince1970) % entry.period)
        }
    }
}

// MARK: - Importação de QR code

enum QRImport {
    static func readQRCodes(from url: URL) -> [String] {
        guard let image = CIImage(contentsOf: url) else { return [] }
        let detector = CIDetector(
            ofType: CIDetectorTypeQRCode,
            context: nil,
            options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]
        )
        let features = detector?.features(in: image) ?? []
        return features.compactMap { ($0 as? CIQRCodeFeature)?.messageString }
    }

    static func parseAll(uri: String) -> [OTPEntry] {
        let text = uri.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.lowercased().hasPrefix("otpauth-migration://") {
            return parseMigration(uri: text)
        }
        if let entry = parse(uri: text) { return [entry] }
        return []
    }

    private struct ProtoReader {
        let bytes: [UInt8]
        var pos = 0

        init(_ bytes: [UInt8]) { self.bytes = bytes }

        var atEnd: Bool { pos >= bytes.count }

        mutating func readVarint() -> UInt64? {
            var result: UInt64 = 0
            var shift: UInt64 = 0
            while pos < bytes.count {
                let byte = bytes[pos]
                pos += 1
                result |= UInt64(byte & 0x7F) << shift
                if byte & 0x80 == 0 { return result }
                shift += 7
                if shift > 63 { return nil }
            }
            return nil
        }

        mutating func readBytes() -> [UInt8]? {
            guard let length = readVarint(), length <= UInt64(bytes.count - pos) else { return nil }
            let slice = Array(bytes[pos..<(pos + Int(length))])
            pos += Int(length)
            return slice
        }

        mutating func skip(wireType: UInt64) -> Bool {
            switch wireType {
            case 0:
                return readVarint() != nil
            case 1:
                guard pos + 8 <= bytes.count else { return false }
                pos += 8
                return true
            case 2:
                return readBytes() != nil
            case 5:
                guard pos + 4 <= bytes.count else { return false }
                pos += 4
                return true
            default:
                return false
            }
        }
    }

    private static func migrationPayload(uri: String) -> [UInt8]? {
        guard let components = URLComponents(string: uri),
              var base64 = components.queryItems?.first(where: { $0.name == "data" })?.value else { return nil }

        base64 = base64
            .replacingOccurrences(of: " ", with: "+")
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        while base64.count % 4 != 0 { base64 += "=" }

        guard let data = Data(base64Encoded: base64) else { return nil }
        return [UInt8](data)
    }

    // Exportações do Google Authenticator com mais de 10 contas são divididas em vários
    // QR codes ("1 de N"). Retorna (índice, total) do lote presente neste QR.
    static func migrationBatch(uri: String) -> (index: Int, size: Int)? {
        let text = uri.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.lowercased().hasPrefix("otpauth-migration://"),
              let payload = migrationPayload(uri: text) else { return nil }

        var reader = ProtoReader(payload)
        var size = 1, index = 0
        while !reader.atEnd {
            guard let tag = reader.readVarint() else { break }
            let field = tag >> 3
            let wire = tag & 7
            if wire == 0 && (field == 3 || field == 4) {
                guard let value = reader.readVarint() else { break }
                if field == 3 { size = Int(value) } else { index = Int(value) }
            } else if !reader.skip(wireType: wire) {
                break
            }
        }
        return (index, max(1, size))
    }

    private static func parseMigration(uri: String) -> [OTPEntry] {
        guard let payload = migrationPayload(uri: uri) else { return [] }

        var reader = ProtoReader(payload)
        var result = [OTPEntry]()

        while !reader.atEnd {
            guard let tag = reader.readVarint() else { break }
            let field = tag >> 3
            let wire = tag & 7
            if field == 1 && wire == 2 {
                guard let payload = reader.readBytes() else { break }
                if let entry = parseOtpParameters(payload) { result.append(entry) }
            } else if !reader.skip(wireType: wire) {
                break
            }
        }
        return result
    }

    private static func parseOtpParameters(_ bytes: [UInt8]) -> OTPEntry? {
        var reader = ProtoReader(bytes)
        var secret = Data()
        var name = ""
        var issuer = ""
        var algorithmCode: UInt64 = 1
        var digitsCode: UInt64 = 1
        var typeCode: UInt64 = 2
        var counter: UInt64 = 0

        while !reader.atEnd {
            guard let tag = reader.readVarint() else { return nil }
            let field = tag >> 3
            let wire = tag & 7

            switch (field, wire) {
            case (1, 2):
                guard let value = reader.readBytes() else { return nil }
                secret = Data(value)
            case (2, 2):
                guard let value = reader.readBytes() else { return nil }
                name = String(decoding: value, as: UTF8.self)
            case (3, 2):
                guard let value = reader.readBytes() else { return nil }
                issuer = String(decoding: value, as: UTF8.self)
            case (4, 0):
                guard let value = reader.readVarint() else { return nil }
                algorithmCode = value
            case (5, 0):
                guard let value = reader.readVarint() else { return nil }
                digitsCode = value
            case (6, 0):
                guard let value = reader.readVarint() else { return nil }
                typeCode = value
            case (7, 0):
                guard let value = reader.readVarint() else { return nil }
                counter = value
            default:
                if !reader.skip(wireType: wire) { return nil }
            }
        }

        guard !secret.isEmpty else { return nil }

        let algorithm: OTPAlgorithm
        switch algorithmCode {
        case 0, 1: algorithm = .sha1
        case 2: algorithm = .sha256
        case 3: algorithm = .sha512
        default: algorithm = .sha1 // ex.: MD5 (não suportado pelo CryptoKit) não descarta a conta
        }

        let type: OTPType = (typeCode == 1) ? .hotp : .totp
        let digits = (digitsCode == 2) ? 8 : 6

        var account = name
        if let colon = name.firstIndex(of: ":") {
            let prefix = String(name[..<colon]).trimmingCharacters(in: .whitespaces)
            account = String(name[name.index(after: colon)...]).trimmingCharacters(in: .whitespaces)
            if issuer.isEmpty { issuer = prefix }
        }
        if issuer.isEmpty { issuer = account.isEmpty ? L10n.tr(.unnamed) : account }

        return OTPEntry(
            issuer: issuer,
            account: account,
            secret: OTP.base32Encode(secret),
            type: type,
            algorithm: algorithm,
            digits: digits,
            period: 30,
            counter: counter
        )
    }

    static func parse(uri: String) -> OTPEntry? {
        guard let components = URLComponents(string: uri.trimmingCharacters(in: .whitespacesAndNewlines)),
              components.scheme?.lowercased() == "otpauth",
              let host = components.host?.lowercased() else { return nil }

        let type: OTPType
        switch host {
        case "totp": type = .totp
        case "hotp": type = .hotp
        case "steam": type = .steam
        default: return nil
        }

        var params = [String: String]()
        for item in components.queryItems ?? [] {
            if let value = item.value { params[item.name.lowercased()] = value }
        }

        guard let secret = params["secret"], OTP.base32Decode(secret) != nil else { return nil }

        let label = String(components.path.drop(while: { $0 == "/" }))
        var issuer = ""
        var account = label
        if let colon = label.firstIndex(of: ":") {
            issuer = String(label[..<colon]).trimmingCharacters(in: .whitespaces)
            account = String(label[label.index(after: colon)...]).trimmingCharacters(in: .whitespaces)
        }
        if let issuerParam = params["issuer"], !issuerParam.isEmpty { issuer = issuerParam }
        if issuer.isEmpty { issuer = account.isEmpty ? L10n.tr(.unnamed) : account }

        var algorithm = OTPAlgorithm.sha1
        switch params["algorithm"]?.uppercased() {
        case "SHA256": algorithm = .sha256
        case "SHA512": algorithm = .sha512
        default: break
        }

        let digits = Int(params["digits"] ?? "") ?? 6
        let period = Int(params["period"] ?? "") ?? 30
        let counter = UInt64(params["counter"] ?? "") ?? 0

        guard (6...10).contains(digits), period > 0 else { return nil }

        return OTPEntry(
            issuer: issuer,
            account: account,
            secret: secret,
            type: type,
            algorithm: algorithm,
            digits: digits,
            period: period,
            counter: counter
        )
    }
}

// MARK: - Armazenamento Seguro (macOS Keychain)

enum Store {
    private static let service = "com.macauthenticator.2fa"
    private static let account = "entries"

    static func load() -> VaultData {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data else {
            return VaultData(active: [], removed: [])
        }

        if let vault = try? JSONDecoder().decode(VaultData.self, from: data) {
            return vault
        }

        if let legacyEntries = try? JSONDecoder().decode([OTPEntry].self, from: data) {
            let vault = VaultData(active: legacyEntries, removed: [])
            save(vault)
            return vault
        }

        return VaultData(active: [], removed: [])
    }

    @discardableResult
    static func save(_ vault: VaultData) -> Bool {
        guard let data = try? JSONEncoder().encode(vault) else { return false }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let attributes: [String: Any] = [
            kSecValueData as String: data
        ]

        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            var addQuery = query
            addQuery[kSecValueData as String] = data
            addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            return SecItemAdd(addQuery as CFDictionary, nil) == errSecSuccess
        }
        return status == errSecSuccess
    }
}

// MARK: - Atualização Automática (GitHub Releases)

enum UpdateError: Error {
    case invalidResponse
    case missingAsset
    case invalidPackage
    case notInstalledAsApp
    case notWritable
}

enum Updater {
    struct Release {
        let version: String
        let zipURL: URL
    }

    // Compara versões semânticas ("v1.2.10" > "1.2.9")
    static func isVersion(_ remote: String, newerThan local: String) -> Bool {
        func parts(_ v: String) -> [Int] {
            v.trimmingCharacters(in: CharacterSet(charactersIn: "vV "))
                .split(separator: ".")
                .map { Int($0.prefix(while: { $0.isNumber })) ?? 0 }
        }
        let a = parts(remote), b = parts(local)
        for i in 0..<max(a.count, b.count) {
            let x = i < a.count ? a[i] : 0
            let y = i < b.count ? b[i] : 0
            if x != y { return x > y }
        }
        return false
    }

    // Consulta a última release publicada. Retorna nil quando ainda não existe nenhuma.
    static func fetchLatestRelease(completion: @escaping (Result<Release?, Error>) -> Void) {
        let url = URL(string: "https://api.github.com/repos/\(AppInfo.githubRepo)/releases/latest")!
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("macAuthenticator/\(AppInfo.version)", forHTTPHeaderField: "User-Agent")

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error { return completion(.failure(error)) }
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            if status == 404 { return completion(.success(nil)) }

            guard status == 200, let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tag = json["tag_name"] as? String else {
                return completion(.failure(UpdateError.invalidResponse))
            }

            let assets = (json["assets"] as? [[String: Any]]) ?? []
            let asset = assets.first { ($0["name"] as? String) == AppInfo.releaseAssetName }
                ?? assets.first { ($0["name"] as? String)?.lowercased().hasSuffix(".zip") == true }

            guard let link = asset?["browser_download_url"] as? String, let zipURL = URL(string: link) else {
                return completion(.failure(UpdateError.missingAsset))
            }
            completion(.success(Release(version: tag, zipURL: zipURL)))
        }.resume()
    }

    // Baixa o .zip, valida o .app e o instala no lugar do atual, reiniciando o app.
    static func install(_ release: Release, completion: @escaping (Error) -> Void) {
        let currentApp = Bundle.main.bundleURL
        guard currentApp.pathExtension == "app" else { return completion(UpdateError.notInstalledAsApp) }
        guard FileManager.default.isWritableFile(atPath: currentApp.deletingLastPathComponent().path) else {
            return completion(UpdateError.notWritable)
        }

        URLSession.shared.downloadTask(with: release.zipURL) { tempURL, response, error in
            do {
                if let error = error { throw error }
                guard let tempURL = tempURL, (response as? HTTPURLResponse)?.statusCode == 200 else {
                    throw UpdateError.invalidResponse
                }

                let fm = FileManager.default
                let workDir = fm.temporaryDirectory.appendingPathComponent("macAuthenticator-update-\(UUID().uuidString)")
                try fm.createDirectory(at: workDir, withIntermediateDirectories: true)
                let zipPath = workDir.appendingPathComponent("update.zip")
                try fm.moveItem(at: tempURL, to: zipPath)

                // Descompacta com o ditto nativo (preserva assinatura e atributos do bundle)
                let extractDir = workDir.appendingPathComponent("extracted")
                guard run("/usr/bin/ditto", ["-x", "-k", zipPath.path, extractDir.path]) else {
                    throw UpdateError.invalidPackage
                }

                // Valida que o pacote é mesmo o macAuthenticator e que a assinatura está íntegra
                guard let newApp = try fm.contentsOfDirectory(at: extractDir, includingPropertiesForKeys: nil)
                        .first(where: { $0.pathExtension == "app" }),
                      let newBundle = Bundle(url: newApp),
                      newBundle.bundleIdentifier == Bundle.main.bundleIdentifier,
                      newBundle.executableURL.map({ fm.isExecutableFile(atPath: $0.path) }) == true,
                      run("/usr/bin/codesign", ["--verify", "--deep", newApp.path]) else {
                    throw UpdateError.invalidPackage
                }

                // Script auxiliar: espera o app fechar, troca o bundle (com rollback) e reabre a nova versão
                let script = """
                while kill -0 "$1" 2>/dev/null; do sleep 0.2; done
                rm -rf "$3.old"
                if mv "$3" "$3.old" && mv "$2" "$3"; then
                    rm -rf "$3.old"
                    xattr -dr com.apple.quarantine "$3" 2>/dev/null
                else
                    rm -rf "$3"; mv "$3.old" "$3"
                fi
                open "$3"
                rm -rf "$4"
                """
                let helper = Process()
                helper.executableURL = URL(fileURLWithPath: "/bin/sh")
                helper.arguments = ["-c", script, "updater",
                                    String(ProcessInfo.processInfo.processIdentifier),
                                    newApp.path, currentApp.path, workDir.path]
                try helper.run()

                DispatchQueue.main.async { NSApp.terminate(nil) }
            } catch {
                completion(error)
            }
        }.resume()
    }

    @discardableResult
    private static func run(_ tool: String, _ args: [String]) -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: tool)
        process.arguments = args
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus == 0
        } catch {
            return false
        }
    }
}

// MARK: - Interface

final class CodeRow: NSStackView {
    static let rowWidth: CGFloat = 350
    static let rowHeight: CGFloat = 44

    let entry: OTPEntry
    let codeButton = NSButton()
    private let removeButton = NSButton()
    private let dragHandle = NSImageView()
    private let showDragHandle: Bool
    var onRemove: ((OTPEntry) -> Void)?

    init(entry: OTPEntry, showDragHandle: Bool) {
        self.entry = entry
        self.showDragHandle = showDragHandle
        super.init(frame: .zero)

        wantsLayer = true
        layer?.cornerRadius = 6

        orientation = .horizontal
        alignment = .centerY
        distribution = .fill
        spacing = 8
        edgeInsets = NSEdgeInsets(top: 6, left: 10, bottom: 6, right: 10)
        widthAnchor.constraint(equalToConstant: CodeRow.rowWidth).isActive = true
        heightAnchor.constraint(equalToConstant: CodeRow.rowHeight).isActive = true

        // Alça sutil de reordenação à esquerda
        if showDragHandle {
            let symbol = NSImage(systemSymbolName: "line.3.horizontal", accessibilityDescription: L10n.tr(.dragToReorder))
            dragHandle.image = symbol
            dragHandle.contentTintColor = .tertiaryLabelColor
            dragHandle.toolTip = L10n.tr(.dragToReorder)
            dragHandle.setContentHuggingPriority(.required, for: .horizontal)
            dragHandle.setContentCompressionResistancePriority(.required, for: .horizontal)
            dragHandle.widthAnchor.constraint(equalToConstant: 12).isActive = true
            addArrangedSubview(dragHandle)
        }

        // Botão de remover/arquivar do lado esquerdo do nome
        removeButton.isBordered = false
        removeButton.image = NSImage(systemSymbolName: "minus.circle", accessibilityDescription: L10n.tr(.moveToRemoved))
        removeButton.contentTintColor = .tertiaryLabelColor
        removeButton.toolTip = L10n.tr(.moveToRemoved)
        removeButton.target = self
        removeButton.action = #selector(triggerRemove)
        removeButton.setContentHuggingPriority(.required, for: .horizontal)
        removeButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        removeButton.widthAnchor.constraint(equalToConstant: 16).isActive = true
        addArrangedSubview(removeButton)

        // Nome da conta, truncado com "..." se for grande
        let issuer = NSTextField(labelWithString: entry.issuer)
        issuer.font = .systemFont(ofSize: 13, weight: .semibold)
        issuer.lineBreakMode = .byTruncatingTail
        issuer.maximumNumberOfLines = 1
        issuer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let account = NSTextField(labelWithString: entry.account)
        account.font = .systemFont(ofSize: 11)
        account.textColor = .secondaryLabelColor
        account.lineBreakMode = .byTruncatingTail
        account.maximumNumberOfLines = 1
        account.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let info = NSStackView(views: [issuer, account])
        info.orientation = .vertical
        info.alignment = .leading
        info.spacing = 2
        info.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        info.setContentHuggingPriority(.defaultLow, for: .horizontal)
        issuer.widthAnchor.constraint(lessThanOrEqualTo: info.widthAnchor).isActive = true
        account.widthAnchor.constraint(lessThanOrEqualTo: info.widthAnchor).isActive = true

        // Código alinhado à direita
        codeButton.isBordered = false
        codeButton.alignment = .right
        codeButton.toolTip = L10n.tr(.clickToCopy)
        codeButton.target = self
        codeButton.action = #selector(copyCode)
        codeButton.setContentHuggingPriority(.required, for: .horizontal)
        codeButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        codeButton.widthAnchor.constraint(equalToConstant: 110).isActive = true

        addArrangedSubview(info)
        addArrangedSubview(codeButton)
        refresh()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) não implementado") }

    override func resetCursorRects() {
        super.resetCursorRects()
        if showDragHandle {
            addCursorRect(dragHandle.frame, cursor: .openHand)
        }
    }

    func setDraggingAppearance(_ dragging: Bool) {
        if dragging {
            layer?.backgroundColor = NSColor.labelColor.withAlphaComponent(0.10).cgColor
            alphaValue = 0.92
        } else {
            layer?.backgroundColor = NSColor.clear.cgColor
            alphaValue = 1.0
        }
    }

    static func format(_ code: String) -> String {
        guard code.allSatisfy({ $0.isNumber }) else { return code }
        switch code.count {
        case 6: return "\(code.prefix(3)) \(code.suffix(3))"
        case 8: return "\(code.prefix(4)) \(code.suffix(4))"
        default: return code
        }
    }

    var copiedUntil = Date.distantPast

    func refresh() {
        let style = NSMutableParagraphStyle()
        style.alignment = .right

        if Date() < copiedUntil {
            codeButton.attributedTitle = NSAttributedString(
                string: L10n.tr(.copied),
                attributes: [
                    .font: NSFont.systemFont(ofSize: 16, weight: .medium),
                    .foregroundColor: NSColor.systemGreen,
                    .paragraphStyle: style
                ]
            )
            return
        }

        let raw = OTP.generate(entry) ?? L10n.tr(.invalid)
        let expiring = (OTP.secondsRemaining(entry) ?? Int.max) <= 5

        codeButton.attributedTitle = NSAttributedString(
            string: CodeRow.format(raw),
            attributes: [
                .font: NSFont.monospacedDigitSystemFont(ofSize: 22, weight: .medium),
                .foregroundColor: expiring ? NSColor.systemRed : NSColor.labelColor,
                .paragraphStyle: style
            ]
        )
    }

    @objc func triggerRemove() {
        onRemove?(entry)
    }

    @objc func copyCode() {
        guard let code = OTP.generate(entry) else { return }

        let item = NSPasteboardItem()
        item.setString(code, forType: .string)
        item.setData(Data(), forType: NSPasteboard.PasteboardType("org.nspasteboard.TransientType"))
        item.setData(Data(), forType: NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType"))

        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.writeObjects([item])

        let changeCount = pasteboard.changeCount
        DispatchQueue.main.asyncAfter(deadline: .now() + 30) {
            if NSPasteboard.general.changeCount == changeCount {
                NSPasteboard.general.clearContents()
            }
        }

        copiedUntil = Date().addingTimeInterval(1.2)
        refresh()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) { [weak self] in
            self?.refresh()
        }
    }
}

// Container interativo que gerencia a reordenação suave via drag and drop
final class CodeListView: NSView {
    private static let rowSpacing: CGFloat = 6

    private(set) var rows: [CodeRow]
    private var topConstraints = [ObjectIdentifier: NSLayoutConstraint]()
    var onReorder: (([OTPEntry]) -> Void)?
    var onRemoveEntry: ((OTPEntry) -> Void)?

    private var candidateRow: CodeRow?
    private var draggedRow: CodeRow?
    private var dragStartPoint: NSPoint = .zero
    private var initialRowTop: CGFloat = 0
    private var currentIndex: Int = 0
    private var hasReordered = false

    override var isFlipped: Bool { true }

    init(entries: [OTPEntry]) {
        let showHandle = entries.count > 1
        self.rows = entries.map { CodeRow(entry: $0, showDragHandle: showHandle) }
        super.init(frame: .zero)

        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: CodeRow.rowWidth).isActive = true

        let totalHeight = CGFloat(rows.count) * CodeRow.rowHeight
            + CGFloat(max(0, rows.count - 1)) * CodeListView.rowSpacing
        heightAnchor.constraint(equalToConstant: totalHeight).isActive = true

        for (index, row) in rows.enumerated() {
            row.onRemove = { [weak self] entry in
                self?.onRemoveEntry?(entry)
            }
            row.translatesAutoresizingMaskIntoConstraints = false
            addSubview(row)

            let top = row.topAnchor.constraint(equalTo: topAnchor, constant: yPosition(for: index))
            NSLayoutConstraint.activate([
                row.leadingAnchor.constraint(equalTo: leadingAnchor),
                row.trailingAnchor.constraint(equalTo: trailingAnchor),
                top
            ])
            topConstraints[ObjectIdentifier(row)] = top
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) não implementado") }

    private func yPosition(for index: Int) -> CGFloat {
        CGFloat(index) * (CodeRow.rowHeight + CodeListView.rowSpacing)
    }

    override func mouseDown(with event: NSEvent) {
        guard rows.count > 1 else {
            super.mouseDown(with: event)
            return
        }

        let point = convert(event.locationInWindow, from: nil)
        guard let index = rows.firstIndex(where: { $0.frame.contains(point) }) else {
            super.mouseDown(with: event)
            return
        }

        candidateRow = rows[index]
        dragStartPoint = point
        initialRowTop = yPosition(for: index)
        currentIndex = index
        hasReordered = false
    }

    override func mouseDragged(with event: NSEvent) {
        guard let candidate = candidateRow else {
            super.mouseDragged(with: event)
            return
        }

        let point = convert(event.locationInWindow, from: nil)
        let deltaY = point.y - dragStartPoint.y

        if draggedRow == nil {
            guard abs(deltaY) > 4 else { return }
            draggedRow = candidate
            candidate.setDraggingAppearance(true)
            addSubview(candidate, positioned: .above, relativeTo: nil)
            NSCursor.closedHand.push()
        }

        guard let activeRow = draggedRow else { return }
        autoscroll(with: event)

        let maxTop = yPosition(for: rows.count - 1)
        let clampedTop = max(0, min(maxTop, initialRowTop + deltaY))
        topConstraints[ObjectIdentifier(activeRow)]?.constant = clampedTop

        let step = CodeRow.rowHeight + CodeListView.rowSpacing
        let centerY = clampedTop + CodeRow.rowHeight / 2
        let targetIndex = max(0, min(rows.count - 1, Int(centerY / step)))

        if targetIndex != currentIndex {
            rows.remove(at: currentIndex)
            rows.insert(activeRow, at: targetIndex)
            currentIndex = targetIndex
            hasReordered = true

            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.16
                context.allowsImplicitAnimation = true
                for (idx, row) in rows.enumerated() where row !== activeRow {
                    topConstraints[ObjectIdentifier(row)]?.constant = yPosition(for: idx)
                }
                layoutSubtreeIfNeeded()
            }
        }
    }

    override func mouseUp(with event: NSEvent) {
        if let activeRow = draggedRow {
            NSCursor.pop()
            activeRow.setDraggingAppearance(false)

            let finalTop = yPosition(for: currentIndex)
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.16
                context.allowsImplicitAnimation = true
                topConstraints[ObjectIdentifier(activeRow)]?.constant = finalTop
                layoutSubtreeIfNeeded()
            }

            if hasReordered {
                onReorder?(rows.map { $0.entry })
            }
        }

        candidateRow = nil
        draggedRow = nil
        hasReordered = false
    }
}

// Linha da visualização de Removidos (permite restaurar ou excluir definitivamente)
final class RemovedRow: NSStackView {
    let entry: OTPEntry
    var onRestore: ((OTPEntry) -> Void)?
    var onDeleteForever: ((OTPEntry) -> Void)?

    init(entry: OTPEntry) {
        self.entry = entry
        super.init(frame: .zero)

        orientation = .horizontal
        alignment = .centerY
        distribution = .fill
        spacing = 10
        edgeInsets = NSEdgeInsets(top: 6, left: 10, bottom: 6, right: 10)
        widthAnchor.constraint(equalToConstant: CodeRow.rowWidth).isActive = true

        let issuer = NSTextField(labelWithString: entry.issuer)
        issuer.font = .systemFont(ofSize: 13, weight: .semibold)
        issuer.lineBreakMode = .byTruncatingTail
        issuer.maximumNumberOfLines = 1
        issuer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let account = NSTextField(labelWithString: entry.account)
        account.font = .systemFont(ofSize: 11)
        account.textColor = .secondaryLabelColor
        account.lineBreakMode = .byTruncatingTail
        account.maximumNumberOfLines = 1
        account.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let info = NSStackView(views: [issuer, account])
        info.orientation = .vertical
        info.alignment = .leading
        info.spacing = 2
        info.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        info.setContentHuggingPriority(.defaultLow, for: .horizontal)
        issuer.widthAnchor.constraint(lessThanOrEqualTo: info.widthAnchor).isActive = true
        account.widthAnchor.constraint(lessThanOrEqualTo: info.widthAnchor).isActive = true

        let restoreButton = NSButton(title: L10n.tr(.restore), target: self, action: #selector(triggerRestore))
        restoreButton.bezelStyle = .rounded
        restoreButton.controlSize = .small
        restoreButton.setContentHuggingPriority(.required, for: .horizontal)
        restoreButton.setContentCompressionResistancePriority(.required, for: .horizontal)

        let deleteButton = NSButton()
        deleteButton.isBordered = false
        deleteButton.image = NSImage(systemSymbolName: "trash", accessibilityDescription: L10n.tr(.deleteForever))
        deleteButton.contentTintColor = .systemRed
        deleteButton.toolTip = L10n.tr(.deleteForever)
        deleteButton.target = self
        deleteButton.action = #selector(triggerDelete)
        deleteButton.setContentHuggingPriority(.required, for: .horizontal)
        deleteButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        deleteButton.widthAnchor.constraint(equalToConstant: 20).isActive = true

        addArrangedSubview(info)
        addArrangedSubview(restoreButton)
        addArrangedSubview(deleteButton)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) não implementado") }

    @objc func triggerRestore() {
        onRestore?(entry)
    }

    @objc func triggerDelete() {
        onDeleteForever?(entry)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    let popover = NSPopover()
    var vault = Store.load()
    var rows = [CodeRow]()
    var timer: Timer?
    var showingRemoved = false
    let shortcutWindowController = ShortcutWindowController()
    var isCheckingForUpdates = false

    // Desenha o ícone vetorial do cadeado Apple para a barra de menus (Template Image)
    private func makeStatusBarIcon() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size, flipped: true) { rect in
            let w = rect.width
            let h = rect.height
            NSColor.black.setFill()
            NSColor.black.setStroke()

            // 1. Corpo da maçã
            let bodyPoints: [(CGFloat, CGFloat)] = [
                (0.1961, 0.3333), (0.1569, 0.3824), (0.1275, 0.4510), (0.1275, 0.4804),
                (0.1176, 0.4902), (0.1176, 0.6176), (0.1275, 0.6275), (0.1275, 0.6765),
                (0.1569, 0.7647), (0.2059, 0.8627), (0.2647, 0.9412), (0.3137, 0.9804),
                (0.3431, 0.9902), (0.3725, 0.9902), (0.4608, 0.9510), (0.5588, 0.9510),
                (0.6176, 0.9804), (0.7059, 0.9804), (0.7255, 0.9706), (0.8137, 0.8725),
                (0.8725, 0.7451), (0.7745, 0.6569), (0.7451, 0.5784), (0.7549, 0.4706),
                (0.7745, 0.4314), (0.8431, 0.3627), (0.8431, 0.3529), (0.7745, 0.2941),
                (0.7157, 0.2745), (0.6275, 0.2745), (0.5000, 0.3235), (0.3725, 0.2745),
                (0.3137, 0.2745), (0.2549, 0.2941)
            ]

            let bodyPath = NSBezierPath()
            for (index, pt) in bodyPoints.enumerated() {
                let p = NSPoint(x: pt.0 * w, y: pt.1 * h)
                if index == 0 {
                    bodyPath.move(to: p)
                } else {
                    bodyPath.line(to: p)
                }
            }
            bodyPath.close()
            bodyPath.fill()

            // 2. Haste do cadeado no topo
            let cx = 0.5025 * w
            let cy = 0.1740 * h
            let r = 0.1446 * w
            let k = 0.55228475 * r
            let yBottom = 0.2500 * h

            let shacklePath = NSBezierPath()
            shacklePath.lineWidth = 0.062 * w
            shacklePath.lineCapStyle = .butt
            shacklePath.move(to: NSPoint(x: cx - r, y: yBottom))
            shacklePath.line(to: NSPoint(x: cx - r, y: cy))
            shacklePath.curve(
                to: NSPoint(x: cx, y: cy - r),
                controlPoint1: NSPoint(x: cx - r, y: cy - k),
                controlPoint2: NSPoint(x: cx - k, y: cy - r)
            )
            shacklePath.curve(
                to: NSPoint(x: cx + r, y: cy),
                controlPoint1: NSPoint(x: cx + k, y: cy - r),
                controlPoint2: NSPoint(x: cx + r, y: cy - k)
            )
            shacklePath.line(to: NSPoint(x: cx + r, y: yBottom))
            shacklePath.stroke()

            return true
        }

        image.isTemplate = true
        image.accessibilityDescription = "macAuthenticator"
        return image
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = makeStatusBarIcon()
            button.target = self
            button.action = #selector(handleStatusBarClick)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        // Conecta o atalho global para alternar a abertura do popover
        GlobalHotKeyManager.shared.onTrigger = { [weak self] in
            self?.togglePopover()
        }

        popover.behavior = .transient
        rebuildContent()

        timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self, self.popover.isShown, !self.showingRemoved else { return }
            self.rows.forEach { $0.refresh() }
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    func rebuildContent() {
        if showingRemoved {
            rebuildRemovedContent()
            return
        }

        let container = NSView()
        container.translatesAutoresizingMaskIntoConstraints = false

        if vault.active.isEmpty {
            rows = []

            let title = NSTextField(labelWithString: L10n.tr(.noAccountsTitle))
            title.font = .systemFont(ofSize: 13, weight: .medium)
            title.textColor = .labelColor

            let subtitle = NSTextField(labelWithString: L10n.tr(.noAccountsSubtitle))
            subtitle.font = .systemFont(ofSize: 11)
            subtitle.textColor = .secondaryLabelColor

            let emptyStack = NSStackView(views: [title, subtitle])
            emptyStack.translatesAutoresizingMaskIntoConstraints = false
            emptyStack.orientation = .vertical
            emptyStack.alignment = .centerX
            emptyStack.spacing = 4

            container.addSubview(emptyStack)
            NSLayoutConstraint.activate([
                emptyStack.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
                emptyStack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
                emptyStack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
                emptyStack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -20)
            ])
        } else {
            let listView = CodeListView(entries: vault.active)
            listView.onReorder = { [weak self] reorderedEntries in
                guard let self = self else { return }
                self.vault.active = reorderedEntries
                self.rows = listView.rows
                Store.save(self.vault)
            }
            listView.onRemoveEntry = { [weak self] entryToRemove in
                self?.archiveEntry(entryToRemove)
            }
            rows = listView.rows

            // Com muitas contas a lista passa a rolar, limitada a ~75% da altura útil da tela
            let screenHeight = statusItem.button?.window?.screen?.visibleFrame.height
                ?? NSScreen.main?.visibleFrame.height ?? 800
            let maxListHeight = max(200, screenHeight * 0.75 - 32)
            let listContent: NSView

            if listView.fittingSize.height > maxListHeight {
                let scrollView = NSScrollView()
                scrollView.translatesAutoresizingMaskIntoConstraints = false
                scrollView.drawsBackground = false
                scrollView.hasVerticalScroller = true
                scrollView.autohidesScrollers = true
                scrollView.scrollerStyle = .overlay
                scrollView.documentView = listView
                NSLayoutConstraint.activate([
                    listView.topAnchor.constraint(equalTo: scrollView.contentView.topAnchor),
                    listView.leadingAnchor.constraint(equalTo: scrollView.contentView.leadingAnchor),
                    scrollView.widthAnchor.constraint(equalToConstant: CodeRow.rowWidth),
                    scrollView.heightAnchor.constraint(equalToConstant: maxListHeight)
                ])
                listContent = scrollView
            } else {
                listContent = listView
            }

            container.addSubview(listContent)
            NSLayoutConstraint.activate([
                listContent.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
                listContent.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
                listContent.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
                listContent.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
            ])
        }

        container.layoutSubtreeIfNeeded()

        let controller = NSViewController()
        controller.view = container
        popover.contentViewController = controller
        popover.contentSize = container.fittingSize
    }

    private func rebuildRemovedContent() {
        rows = []
        let container = NSView()
        container.translatesAutoresizingMaskIntoConstraints = false

        let backButton = NSButton(title: L10n.tr(.back), target: self, action: #selector(backToMainList))
        backButton.bezelStyle = .rounded
        backButton.controlSize = .small

        let headerTitle = NSTextField(labelWithString: L10n.tr(.removedHeader))
        headerTitle.font = .systemFont(ofSize: 13, weight: .semibold)
        headerTitle.textColor = .labelColor

        let spacer = NSView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let header = NSStackView(views: [backButton, headerTitle, spacer])
        header.orientation = .horizontal
        header.alignment = .centerY
        header.spacing = 8
        header.widthAnchor.constraint(equalToConstant: CodeRow.rowWidth).isActive = true

        var stackViews: [NSView] = [header]

        if vault.removed.isEmpty {
            let empty = NSTextField(labelWithString: L10n.tr(.noRemovedAccounts))
            empty.font = .systemFont(ofSize: 12)
            empty.textColor = .secondaryLabelColor
            empty.alignment = .center
            empty.widthAnchor.constraint(equalToConstant: CodeRow.rowWidth).isActive = true
            stackViews.append(empty)
        } else {
            for entry in vault.removed {
                let row = RemovedRow(entry: entry)
                row.onRestore = { [weak self] item in
                    self?.restoreEntry(item)
                }
                row.onDeleteForever = { [weak self] item in
                    self?.deleteEntryForever(item)
                }
                stackViews.append(row)
            }
        }

        let mainStack = NSStackView(views: stackViews)
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.orientation = .vertical
        mainStack.alignment = .leading
        mainStack.spacing = 10

        container.addSubview(mainStack)
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            mainStack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])
        container.layoutSubtreeIfNeeded()

        let controller = NSViewController()
        controller.view = container
        popover.contentViewController = controller
        popover.contentSize = container.fittingSize
    }

    private func archiveEntry(_ entry: OTPEntry) {
        guard let index = vault.active.firstIndex(where: { $0.id == entry.id }) else { return }
        let removedItem = vault.active.remove(at: index)
        vault.removed.insert(removedItem, at: 0)
        Store.save(vault)
        rebuildContent()
    }

    private func restoreEntry(_ entry: OTPEntry) {
        guard let index = vault.removed.firstIndex(where: { $0.id == entry.id }) else { return }
        let restoredItem = vault.removed.remove(at: index)
        vault.active.append(restoredItem)
        Store.save(vault)
        rebuildContent()
    }

    private func deleteEntryForever(_ entry: OTPEntry) {
        vault.removed.removeAll { $0.id == entry.id }
        Store.save(vault)
        rebuildContent()
    }

    @objc func backToMainList() {
        showingRemoved = false
        rebuildContent()
    }

    @objc func showRemovedList() {
        showingRemoved = true
        rebuildContent()
        showPopover()
    }

    @objc func configureShortcut() {
        popover.performClose(nil)
        shortcutWindowController.show {}
    }

    func showPopover() {
        guard let button = statusItem.button else { return }
        if !showingRemoved {
            rows.forEach { $0.refresh() }
        }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.sharingType = .none
        NSApp.activate(ignoringOtherApps: true)
    }

    func togglePopover() {
        if popover.isShown {
            popover.performClose(nil)
        } else {
            if showingRemoved {
                showingRemoved = false
                rebuildContent()
            }
            showPopover()
        }
    }

    @objc func handleStatusBarClick() {
        guard let event = NSApp.currentEvent else {
            togglePopover()
            return
        }

        if event.type == .rightMouseUp || event.modifierFlags.contains(.control) {
            popover.performClose(nil)
            showContextMenu()
        } else {
            togglePopover()
        }
    }

    private func isAutoStartEnabled() -> Bool {
        if #available(macOS 13.0, *) {
            return SMAppService.mainApp.status == .enabled
        }
        return false
    }

    private func showContextMenu() {
        let menu = NSMenu()

        let importItem = NSMenuItem(title: L10n.tr(.importQRMenu), action: #selector(importQR), keyEquivalent: "")
        importItem.target = self
        menu.addItem(importItem)

        let removedItem = NSMenuItem(
            title: L10n.removedMenuTitle(count: vault.removed.count),
            action: #selector(showRemovedList),
            keyEquivalent: ""
        )
        removedItem.target = self
        menu.addItem(removedItem)

        let shortcutDisplay = GlobalHotKeyManager.shared.currentShortcut?.displayString
        let shortcutItem = NSMenuItem(
            title: L10n.shortcutMenuTitle(shortcutDisplay),
            action: #selector(configureShortcut),
            keyEquivalent: ""
        )
        shortcutItem.target = self
        menu.addItem(shortcutItem)

        let autoStartItem = NSMenuItem(title: L10n.tr(.autoStart), action: #selector(openAutoStartSettings), keyEquivalent: "")
        autoStartItem.target = self
        autoStartItem.state = isAutoStartEnabled() ? .on : .off
        menu.addItem(autoStartItem)

        let updateItem = NSMenuItem(
            title: L10n.tr(isCheckingForUpdates ? .checkingForUpdates : .checkForUpdates),
            action: isCheckingForUpdates ? nil : #selector(checkForUpdates),
            keyEquivalent: ""
        )
        updateItem.target = self
        menu.addItem(updateItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: L10n.tr(.quitApp), action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc func openAutoStartSettings() {
        if #available(macOS 13.0, *) {
            if SMAppService.mainApp.status == .notRegistered,
               Bundle.main.bundleURL.pathExtension == "app" {
                try? SMAppService.mainApp.register()
            }
            SMAppService.openSystemSettingsLoginItems()
        } else if let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc func checkForUpdates() {
        guard !isCheckingForUpdates else { return }
        isCheckingForUpdates = true

        Updater.fetchLatestRelease { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch result {
                case .failure(let error):
                    self.isCheckingForUpdates = false
                    self.showUpdateError(error)
                case .success(let release):
                    guard let release = release,
                          Updater.isVersion(release.version, newerThan: AppInfo.version) else {
                        self.isCheckingForUpdates = false
                        self.showAlert(String(format: L10n.tr(.upToDate), AppInfo.version))
                        return
                    }
                    // Nova versão: baixa, substitui e reinicia sem pedir nada ao usuário
                    Updater.install(release) { error in
                        DispatchQueue.main.async {
                            self.isCheckingForUpdates = false
                            self.showUpdateError(error)
                        }
                    }
                }
            }
        }
    }

    private func showUpdateError(_ error: Error) {
        let detail: String
        switch error {
        case UpdateError.notWritable, UpdateError.notInstalledAsApp:
            detail = L10n.tr(.updateNotWritable)
        case UpdateError.invalidResponse, UpdateError.missingAsset, UpdateError.invalidPackage:
            detail = "\(error)"
        default:
            detail = error.localizedDescription
        }
        showAlert(L10n.tr(.updateFailed), detail: detail)
    }

    private func showAlert(_ message: String, detail: String? = nil) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = message
        if let detail = detail { alert.informativeText = detail }
        alert.runModal()
    }

    @objc func quitApp() {
        NSApp.terminate(nil)
    }

    @objc func importQR() {
        popover.performClose(nil)
        NSApp.activate(ignoringOtherApps: true)

        let panel = NSOpenPanel()
        panel.title = L10n.tr(.selectQRTitle)
        panel.allowedContentTypes = [.image]
        // Várias imagens: o Google Authenticator divide exportações grandes em vários QR codes (até 10 contas cada)
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, !panel.urls.isEmpty else { return }

        let codes = panel.urls.flatMap { QRImport.readQRCodes(from: $0) }
        let parsed = codes.flatMap { QRImport.parseAll(uri: $0) }
        var seenSecrets = Set((vault.active + vault.removed).map { $0.secret })
        let newEntries = parsed.filter { seenSecrets.insert($0.secret).inserted }

        guard !newEntries.isEmpty else {
            let alert = NSAlert()
            if codes.isEmpty {
                alert.messageText = L10n.tr(.noQRDetected)
            } else if parsed.isEmpty {
                alert.messageText = L10n.tr(.unsupportedQR)
            } else {
                alert.messageText = L10n.tr(.alreadyRegistered)
            }
            alert.runModal()
            return
        }

        var updatedVault = vault
        updatedVault.active.append(contentsOf: newEntries)
        guard Store.save(updatedVault) else {
            let alert = NSAlert()
            alert.messageText = L10n.tr(.keychainSaveError)
            alert.runModal()
            return
        }

        vault = updatedVault
        showingRemoved = false
        rebuildContent()
        showPopover()

        // Avisa se faltam QR codes de uma exportação em lotes do Google Authenticator
        let batches = codes.compactMap { QRImport.migrationBatch(uri: $0) }
        if let total = batches.map({ $0.size }).max(), total > 1 {
            let imported = Set(batches.map { $0.index }).count
            if imported < total {
                let alert = NSAlert()
                alert.messageText = String(format: L10n.tr(.missingBatches), total, imported)
                alert.runModal()
            }
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()