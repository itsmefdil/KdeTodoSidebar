import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_sidebarWidth: widthSlider.value
    property alias cfg_animations: animationsBox.checked
    property alias cfg_showArrow: arrowBox.checked
    property alias cfg_showBadge: badgeBox.checked

    Kirigami.FormLayout {
        RowLayout {
            Kirigami.FormData.label: i18n("Sidebar width:")
            QQC2.Slider {
                id: widthSlider
                from: 280
                to: 640
                stepSize: 10
                snapMode: QQC2.Slider.SnapAlways
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
            }
            QQC2.Label { text: i18n("%1 px", widthSlider.value) }
        }
        QQC2.CheckBox {
            id: animationsBox
            Kirigami.FormData.label: i18n("Motion:")
            text: i18n("Slide the sidebar in and out")
        }
        QQC2.CheckBox {
            id: arrowBox
            Kirigami.FormData.label: i18n("Panel icon:")
            text: i18n("Show the arrow next to the icon")
        }
        QQC2.CheckBox {
            id: badgeBox
            text: i18n("Show how many reminders are due today")
        }
    }
}
