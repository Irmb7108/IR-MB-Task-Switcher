import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.kwin as KWin

KWin.TabBoxSwitcher {
    id: tabBox

    readonly property color bgColor: "#B3060F16"
    readonly property color surfaceColor: "#990B1920"
    readonly property color activeColor: "#123039"
    readonly property color borderColor: "#55193A43"
    readonly property color accent: "#25D8DF"
    readonly property color crimson: "#FF3344"
    readonly property color green: "#39E6A1"
    readonly property color textColor: "#DCE6EA"
    readonly property color mutedColor: "#829BA6"

    currentIndex: windowList.currentIndex

    onVisibleChanged: {
        if (visible) {
            windowList.positionViewAtIndex(tabBox.currentIndex, ListView.Contain)
        }
    }

    onCurrentIndexChanged: {
        if (windowList.currentIndex !== currentIndex) {
            windowList.currentIndex = currentIndex
        }
    }

    PlasmaCore.Dialog {
        id: dialog

        location: PlasmaCore.Types.Floating
        backgroundHints: PlasmaCore.Types.NoBackground
        visible: tabBox.visible
        flags: Qt.X11BypassWindowManagerHint
        x: tabBox.screenGeometry.x + (tabBox.screenGeometry.width - mainItem.width) / 2
        y: tabBox.screenGeometry.y + (tabBox.screenGeometry.height - mainItem.height) / 2

        mainItem: Rectangle {
            id: root

            readonly property int maxW: Math.min(820, tabBox.screenGeometry.width - 48)
            readonly property int maxH: Math.min(430, tabBox.screenGeometry.height - 64)

            width: maxW
            height: Math.min(
                maxH,
                Math.max(250, 96 + Math.min(windowList.count, 6) * 48)
            )

            color: tabBox.bgColor
            radius: 14
            border.width: 1
            border.color: tabBox.borderColor

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                // Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        Layout.preferredWidth: 7
                        Layout.preferredHeight: 7
                        radius: 4
                        color: tabBox.crimson
                    }

                    Text {
                        text: "WINDOW SWITCHER"
                        color: tabBox.textColor
                        font.family: "Google Sans"
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        font.letterSpacing: 1.1
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: "IR-MB // RED PROTOCOL"
                        color: tabBox.accent
                        font.family: "Monospace"
                        font.pixelSize: 10
                        font.letterSpacing: 0.5
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: tabBox.borderColor
                }

                // Body
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 12

                    // Left: Window list
                    ListView {
                        id: windowList

                        Layout.preferredWidth: Math.round(root.width * 0.48)
                        Layout.fillHeight: true
                        clip: true
                        spacing: 5
                        model: tabBox.model
                        currentIndex: tabBox.currentIndex
                        keyNavigationWraps: true
                        highlightMoveDuration: 90

                        delegate: Rectangle {
                            id: itemRect

                            required property int index
                            required property var model

                            readonly property bool isCurrent: ListView.isCurrentItem

                            width: windowList.width
                            height: 43
                            radius: 8
                            color: isCurrent ? tabBox.activeColor : tabBox.surfaceColor
                            border.width: 1
                            border.color: isCurrent ? "#285461" : "transparent"

                            Rectangle {
                                anchors.left: parent.left
                                anchors.leftMargin: 1
                                anchors.verticalCenter: parent.verticalCenter
                                width: 3
                                height: itemRect.isCurrent ? 26 : 10
                                radius: 2
                                color: itemRect.isCurrent ? tabBox.crimson : tabBox.borderColor

                                Behavior on height {
                                    NumberAnimation {
                                        duration: 110
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                Kirigami.Icon {
                                    Layout.preferredWidth: 22
                                    Layout.preferredHeight: 22
                                    source: itemRect.model.icon
                                    fallback: "preferences-system-windows"
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: itemRect.model.caption
                                    elide: Text.ElideRight
                                    color: itemRect.isCurrent ? tabBox.accent : tabBox.textColor
                                    font.family: "Google Sans"
                                    font.pixelSize: 13
                                    font.weight: itemRect.isCurrent ? Font.DemiBold : Font.Normal
                                }

                                Text {
                                    text: String(itemRect.index + 1).padStart(2, "0")
                                    color: itemRect.isCurrent ? tabBox.crimson : tabBox.mutedColor
                                    font.family: "Monospace"
                                    font.pixelSize: 10
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    windowList.currentIndex = itemRect.index
                                    tabBox.model.activate(itemRect.index)
                                }
                            }
                        }
                    }

                    // Right: Live preview of active window
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 10
                        color: tabBox.surfaceColor
                        border.width: 1
                        border.color: tabBox.borderColor
                        clip: true

                        KWin.WindowThumbnail {
                            id: thumb
                            anchors.fill: parent
                            anchors.margins: 10
                            wId: windowList.currentItem ? windowList.currentItem.model.windowId : ""
                            visible: tabBox.compositing && windowList.currentItem !== null
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !thumb.visible
                            text: "NO PREVIEW"
                            color: tabBox.mutedColor
                            font.family: "Monospace"
                            font.pixelSize: 11
                            font.letterSpacing: 1
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 28
                            color: "#F2060F16"
                            visible: windowList.currentItem !== null

                            Text {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                                text: windowList.currentItem ? windowList.currentItem.model.caption : ""
                                color: tabBox.textColor
                                font.family: "Monospace"
                                font.pixelSize: 10
                            }
                        }
                    }
                }

                // Footer
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: tabBox.borderColor
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 7

                    Rectangle {
                        Layout.preferredWidth: 6
                        Layout.preferredHeight: 6
                        radius: 3
                        color: tabBox.green
                    }

                    Text {
                        text: windowList.count + " WINDOWS"
                        color: tabBox.mutedColor
                        font.family: "Monospace"
                        font.pixelSize: 10
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: "ALT+TAB"
                        color: tabBox.mutedColor
                        font.family: "Monospace"
                        font.pixelSize: 10
                    }
                }
            }
        }
    }
}
