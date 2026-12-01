import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("General")
        icon: "preferences-desktop-color"
        source: "config/ConfigGeneral.qml"
    }
    ConfigCategory {
        name: i18n("Backup")
        icon: "document-save-symbolic"
        source: "config/ConfigBackup.qml"
    }
}
