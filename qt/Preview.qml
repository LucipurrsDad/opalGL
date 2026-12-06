pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtCore
import "Presets.js" as Presets

Window {
    id: demo
    width: 920
    height: 680
    minimumWidth: 520
    minimumHeight: 565
    visible: true
    title: "OpalGL"
    color: "#151c2c"
    property bool moving: true

    Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/opalGL-preview.ini"
        property string custom: ""
    }

    function applyPreset(index) {
        const values = index < Presets.entries.length ? Presets.entries[index].values : JSON.parse(saved.custom);
        const normalized = Object.assign({}, Presets.milky, values);
        for (const key in Presets.milky)
            if (typeof normalized[key] === "number")
                pane[key] = normalized[key];
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10

        RowLayout {
            ComboBox {
                id: presets
                model: Presets.entries.map(entry => entry.name).concat(saved.custom ? ["My preset"] : [])
                Accessible.name: "Preset"
                onActivated: index => demo.applyPreset(index)
            }
            Button {
                text: "Save as My preset"
                onClicked: {
                    const values = {};
                    for (const key in Presets.milky)
                        values[key] = pane[key];
                    saved.custom = JSON.stringify(values);
                    presets.currentIndex = Presets.entries.length;
                }
            }
            Item { Layout.fillWidth: true }
            Button {
                text: demo.moving ? "Pause lines" : "Resume lines"
                onClicked: demo.moving = !demo.moving
            }
        }

        Item {
            id: stage
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 180
            clip: true

            Item {
                id: backdrop
                anchors.fill: parent
                clip: true
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#142b45" }
                        GradientStop { position: .52; color: "#494157" }
                        GradientStop { position: 1; color: "#1a3040" }
                    }
                }
                Item {
                    id: lines
                    width: parent.width
                    NumberAnimation on y {
                        from: 0; to: 160; duration: 4800
                        loops: Animation.Infinite
                        paused: !demo.moving
                    }
                    Repeater {
                        model: Math.ceil(stage.height / 40) + 12
                        delegate: Rectangle {
                            required property int index
                            x: -24
                            y: index * 40 - 300
                            width: lines.width + 48
                            height: index % 4 === 0 ? 4 : 2
                            color: ["#d5f1ff", "#7f9be3", "#eeb88a", "#8bbeb3"][index % 4]
                            rotation: -7
                        }
                    }
                }
            }
            ShaderEffectSource {
                id: texture
                anchors.fill: backdrop
                sourceItem: backdrop
                visible: false
            }
            OpalMaterial {
                id: pane
                x: (stage.width - width) * .5
                y: (stage.height - height) * .5
                width: stage.width * .72
                height: stage.height * .72
                radius: 26
                backdrop: texture
                mode: OpalMaterial.Day
                Label {
                    x: 24; y: 24
                    text: pane.available ? "OpalGL" : "GPU-backed Qt Quick required"
                    color: pane.foreground
                    font.pixelSize: 21
                }
            }
        }

        RowLayout {
            Label { text: "Appearance"; color: "#e8effa" }
            ComboBox {
                model: ["Automatic", "Milky Opal", "Black Opal"]
                Accessible.name: "Appearance"
                currentIndex: pane.mode
                onActivated: index => { pane.mode = index; presets.currentIndex = -1; }
            }
        }
        GridLayout {
            columns: width > 680 ? 2 : 1
            Layout.fillWidth: true
            Repeater {
                model: [
                    ["Refraction", "refractionStrength", 0, 1.5],
                    ["Density", "substrateDensity", .25, 1.8],
                    ["Scattering", "internalScattering", 0, 1],
                    ["Spectral intensity", "spectralIntensity", 0, 1.5],
                    ["Mineral scale", "mineralScale", 16, 160],
                    ["Optical depth", "opticalDepth", .15, 2],
                    ["Grain Size", "grainSize", .5, 1.5],
                    ["Grain Size Randomness", "grainSizeRandomness", 0, 1],
                    ["Iridescence", "iridescence", 0, 1],
                    ["Inclusions", "inclusions", 0, 1]
                ]
                delegate: RowLayout {
                    id: control
                    required property var modelData
                    Layout.fillWidth: true
                    Label { text: control.modelData[0]; color: "#e8effa"; Layout.preferredWidth: 155 }
                    Slider {
                        Layout.fillWidth: true
                        Accessible.name: control.modelData[0]
                        from: control.modelData[2]
                        to: control.modelData[3]
                        value: pane[control.modelData[1]]
                        onMoved: {
                            pane[control.modelData[1]] = value;
                            presets.currentIndex = -1;
                        }
                    }
                }
            }
        }
    }
    Shortcut { sequence: "Space"; onActivated: demo.moving = !demo.moving }
}
