import QtQuick
import QtQuick.Window
import HighlighterUI

/// Every HighlighterUI control, in its ordinary and awkward states, for judging
/// the look and feel. Run with run-gallery.bat.
Window {
    id: win
    width: 1440
    height: 940
    visible: true
    color: Theme.page
    title: "HighlighterUI gallery"

    //! Calls fn on every item under item.
    function walk(item, fn) {
        fn(item)
        for (let i = 0; i < item.children.length; ++i) walk(item.children[i], fn)
    }
    //! What an app's "Save as defaults" does: every slider's value becomes its default.
    function saveDefaults() { walk(win.contentItem, o => { if (typeof o.saveDefault === "function") o.saveDefault() }) }
    //! And "Reset": every slider back to its default.
    function resetAll() { walk(win.contentItem, o => { if (typeof o.saveDefault === "function") o.reset() }) }

    // "-- --scale=<n>": start at that scale.
    Component.onCompleted: {
        const sca = Qt.application.arguments.find(a => a.startsWith("--scale="))
        if (sca) Theme.scale = Number(sca.substring(8))
        if (Qt.application.arguments.indexOf("--flat") >= 0) Theme.skin = "flat"
        const sk = Qt.application.arguments.find(a => a.startsWith("--skin="))
        if (sk) Theme.skin = sk.substring(7)
        const lk = Qt.application.arguments.find(a => a.startsWith("--look="))
        if (lk) Theme.applyLook(Number(lk.substring(7)))
        const bg = Qt.application.arguments.find(a => a.startsWith("--background="))
        if (bg) Theme.background = bg.substring(13)
        const md = Qt.application.arguments.find(a => a.startsWith("--mode="))
        if (md) Theme.mode = md.substring(7)
        if (Qt.application.arguments.indexOf("--glow") >= 0) Theme.glow = true
        if (Qt.application.arguments.indexOf("--save-dialog") >= 0) saveDialog.open()   // shoot it open
        if (Qt.application.arguments.indexOf("--compact") >= 0) Theme.compact = true   // every slider starts minimised
        const acc = Qt.application.arguments.find(a => a.startsWith("--accent="))
        if (acc) Theme.accent = acc.substring(9)
    }

    // "-- --shot=<file.png>": save a picture of the gallery and quit.
    Timer {
        interval: 1500
        running: Qt.application.arguments.some(a => a.startsWith("--shot="))
        onTriggered: {
            const file = Qt.application.arguments.find(a => a.startsWith("--shot=")).substring(7)
            // "--scroll=<px>": scroll every column down first
            const sc = Qt.application.arguments.find(a => a.startsWith("--scroll="))
            if (sc) for (const p of [page1, page2, inUse]) p.contentY = Math.min(Number(sc.substring(9)), Math.max(0, p.contentHeight - p.height))
            if (Qt.application.arguments.indexOf("--second") >= 0) {
                second.visible = true
                second.contentItem.grabToImage(r2 => {
                    r2.saveToFile(file.replace(/\.png$/, "-second.png"))
                    win.contentItem.grabToImage(r => { r.saveToFile(file); Qt.quit() })
                })
                return
            }
            win.contentItem.grabToImage(r => { r.saveToFile(file); Qt.quit() })
        }
    }

    // --- the top bar ---------------------------------------------------------
    // Wraps onto a second line when the window (or the scale) runs out of room.
    ParamPlate {
        id: bar
        width: parent.width
        height: topFlow.implicitHeight + 2 * Theme.s(10)
        color: Theme.sunken
        Flow {
            id: topFlow
            x: Theme.s(24); y: Theme.s(10)
            width: parent.width - 2 * Theme.s(24)
            spacing: Theme.s(28)

            // the name, its capitals centred on the row (the font's own line box sits high)
            Item {
                width: titleText.implicitWidth
                height: Theme.s(28)
                Text {
                    id: titleText
                    text: "Highlighter UI"
                    color: Theme.onPanel(Theme.accent)
                    font.family: Theme.displayFamily
                    font.pixelSize: Theme.s(28)
                    font.letterSpacing: Theme.s(1)
                    y: Math.round((parent.height - caps.tightBoundingRect.height) / 2 - baselineOffset - caps.tightBoundingRect.y)
                    TextMetrics { id: caps; font: titleText.font; text: "HUI" }
                }
            }
            Row {
                spacing: Theme.s(10)
                height: Theme.s(28)
                ParamColor {
                    anchors.verticalCenter: parent.verticalCenter
                    label: "accent"
                    color: Theme.accent
                    presets: Theme.accents
                    resettable: !Qt.colorEqual(Theme.accent, "#def243")
                    onPicked: c => Theme.accent = c
                    onReset: Theme.accent = "#def243"
                }
                ParamColor {
                    anchors.verticalCenter: parent.verticalCenter
                    label: "background"
                    color: Theme.tinted ? Theme.background : Theme.skinPage
                    resettable: Theme.tinted
                    onPicked: c => Theme.background = c
                    onReset: Theme.background = "transparent"
                }
                ParamCombo {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.s(170)
                    model: Theme.looks.map(l => l.name)
                    currentIndex: Theme.lookIndex
                    displayText: Theme.lookIndex < 0 ? "your own" : currentText
                    onActivated: i => Theme.applyLook(i)
                }
            }
            Row {
                spacing: Theme.s(10)
                height: Theme.s(28)
                Text { text: "scale"; color: Theme.textDim; font.family: Theme.family; font.pixelSize: Theme.smallSize; anchors.verticalCenter: parent.verticalCenter }
                ParamChoice {
                    width: Theme.s(170)
                    anchors.verticalCenter: parent.verticalCenter
                    model: ["1", "1.25", "1.5", "2"]
                    currentIndex: [1, 1.25, 1.5, 2].indexOf(Theme.scale)
                    onActivated: i => Theme.scale = [1, 1.25, 1.5, 2][i]
                }
            }
            ParamChoice {
                width: Theme.s(300)
                model: ["flat", "old FL studio", "hardware"]
                currentIndex: ["flat", "classic", "hardware"].indexOf(Theme.skin)
                onActivated: i => Theme.skin = ["flat", "classic", "hardware"][i]
            }
            // the hardware skin's two modes
            ParamChoice {
                visible: Theme.hardware
                width: Theme.s(110)
                model: ["dark", "light"]
                currentIndex: Theme.lightMode ? 1 : 0
                onActivated: i => Theme.mode = ["dark", "light"][i]
            }
            ParamToggle {
                height: Theme.s(28)
                text: "glow"
                checked: Theme.glow
                onToggled: on => Theme.glow = on
            }
            ParamToggle {
                id: allOff
                height: Theme.s(28)
                text: "disable everything"
            }
            ParamButton {
                height: Theme.s(28)
                text: "second panel"
                checkable: true
                checked: second.visible
                onClicked: second.visible = !second.visible
            }
        }
    }

    Row {
        y: bar.height
        width: parent.width
        height: parent.height - bar.height
        enabled: !allOff.checked

        // --- column 1: sliders ---------------------------------------------------
        ParamPage {
            id: page1
            width: parent.width / 3
            height: parent.height

            ParamSection {
                width: parent.width; title: "The mockup"; note: "0..46, no lower than 0, may go past 46"
                ParamSlider { width: parent.width; key: "mockup.textSize1"; label: "Text size"; unit: "px"; from: 0; to: 46; limitFrom: 0; value: 0; defaultValue: 16 }
                ParamSlider { width: parent.width; label: "Text size (1: the down arrow hangs past the start)"; unit: "px"; from: 0; to: 46; limitFrom: 0; value: 1; defaultValue: 16 }
                ParamSlider { width: parent.width; key: "mockup.textSize2"; label: "Text size"; unit: "px"; from: 0; to: 46; limitFrom: 0; value: 23; defaultValue: 16 }
                ParamSlider { width: parent.width; label: "Text size (45: the up arrow hangs past the end)"; unit: "px"; from: 0; to: 46; limitFrom: 0; limitTo: 46; value: 45; defaultValue: 16 }
                ParamSlider { width: parent.width; key: "mockup.textSize3"; label: "Text size"; unit: "px"; from: 0; to: 46; limitFrom: 0; value: 46; defaultValue: 16 }
                ParamSlider { width: parent.width; label: "Text size (past the end)"; unit: "px"; from: 0; to: 46; limitFrom: 0; value: 47; defaultValue: 16 }

            }
            ParamSection {
                width: parent.width; title: "Illustrated"; note: "a display above the bar when maximised (see run-segments.bat)"
                // a dot matrix: a bar of dots growing; at the ends of the range
                ParamSlider {
                    width: parent.width; key: "illus.dots"; label: "Dot matrix"; unit: "%"; from: 0; to: 100; value: 40; defaultValue: 50
                    pattern: (c, r, t) => r >= 4 && r <= 7 && c < 2 + Math.round(t * 17)
                }
                ParamSlider {
                    width: parent.width; key: "illus.dotsEnd"; label: "Dot matrix (at its end, a long unit)"; unit: "px/s"; from: 0; to: 800; value: 800; defaultValue: 220
                    pattern: (c, r, t) => r >= 4 && r <= 7 && c < 2 + Math.round(t * 17)
                }
                // custom segments: an arrow turning
                ParamSlider {
                    width: parent.width; key: "illus.custom"; label: "Custom segments"; unit: "°"; from: 0; to: 360; value: 90; defaultValue: 0
                    illustration: Component {
                        ParamFrame {
                            id: f
                            ParamSegment {
                                width: Math.min(f.width, f.height) * 0.8; height: width * 0.5
                                x: (f.width - width) / 2; y: (f.height - height) / 2
                                rotation: f.t * 360; on: true
                                path: "M0 36 L56 36 L56 6 L100 50 L56 94 L56 64 L0 64 Z"
                            }
                        }
                    }
                }
            }
            ParamSection {
                width: parent.width; title: "Animation"; note: "the moving ball by a slider's label"
                ParamSlider { width: parent.width; key: "gallery.anim.max"; compact: false; animOpen: true; label: "text size, animated (the pencil opens its graph)"; unit: "px"; from: 0; to: 100; value: 46; defaultValue: 16 }
                ParamSlider { width: parent.width; key: "gallery.anim.min"; compact: true; animOpen: true; label: "speed, animated, minimised"; from: 0; to: 1; stepSize: 0.01; value: 0.3 }
                ParamSlider { width: parent.width; key: "gallery.anim.closed"; label: "hover me: the ball opens the animator"; from: 0; to: 10; value: 4 }
            }
            ParamSection {
                width: parent.width; title: "Ranges"
                ParamSlider { width: parent.width; label: "top edge from centre (fills from 0)"; unit: " mm"; from: -400; to: 400; origin: 0; value: -300; defaultValue: 0 }
                ParamSlider { width: parent.width; label: "left edge from centre"; unit: " mm"; from: -400; to: 400; origin: 0; value: 201; defaultValue: 0 }
                ParamSlider { width: parent.width; label: "preview reach"; from: 0; to: 1; stepSize: 0.01; value: 0.5; defaultValue: 0.5 }
                ParamSlider { width: parent.width; label: "mirror blooms over (step 50)"; unit: " ms"; from: 0; to: 10000; stepSize: 50; value: 4500; defaultValue: 4500 }
                ParamSlider { width: parent.width; label: "fine: 0.001 steps"; from: 0; to: 0.1; stepSize: 0.001; value: 0.053 }
                ParamSlider { width: parent.width; label: "all below zero"; from: -10; to: -2; value: -6 }

            }
            ParamSection {
                width: parent.width; title: "Limits"
                ParamSlider { width: parent.width; label: "hard 0..10: at the top, the up arrow greys out"; from: 0; to: 10; limitFrom: 0; limitTo: 10; value: 10 }
                ParamSlider { width: parent.width; label: "may go under 0"; from: 0; to: 20; value: -3 }
                ParamSlider { width: parent.width; label: "1 of 0..1000: fill thinner than an arrow"; from: 0; to: 1000; limitFrom: 0; value: 1 }
                ParamSlider { width: parent.width; label: "from = to (a range of nothing)"; from: 5; to: 5; value: 5 }

            }
            ParamSection {
                width: parent.width; title: "Awkward"
                ParamSlider { width: parent.width; label: "background dimming under every visual (0 none, 1 black), a label far too long for its row"; from: 0; to: 1; stepSize: 0.01; value: 1 }
                ParamSlider { width: parent.width; label: "disabled"; from: 0; to: 100; value: 40; enabled: false }
                ParamSlider { width: Theme.s(150); label: "narrow"; unit: " mm"; from: 0; to: 900; value: 690 }
                ParamSlider { width: parent.width; label: "a big unit"; unit: " frames per second"; from: 0; to: 240; value: 60 }
                ParamSlider { width: parent.width; label: ""; from: 0; to: 100; value: 30 }
                Text { width: parent.width; wrapMode: Text.Wrap; color: Theme.textFaint; font.family: Theme.family; font.pixelSize: Theme.smallSize
                       text: "Arrows: click to step 1 (Shift 10), hold to repeat, drag to slide (Shift while dragging: fine). Bar: click to jump, double-click to reset. Box: click to type, sums allowed (40+6), Up/Down step, Esc cancels. Keyboard: Tab in, arrows / PgUp / PgDn / Home / End, Enter types, Delete resets." }
            }
        }

        // --- column 2: knobs, buttons, toggles, choices, meters --------------------
        ParamPage {
            id: page2
            width: parent.width / 3
            height: parent.height

            ParamSection {
                width: parent.width; title: "Knobs"; note: "in a grid: as many columns as fit"
                ParamGrid {
                    width: parent.width
                    minColumnWidth: Theme.s(120)
                    ParamKnob { label: "slices"; from: 3; to: 24; value: 15; defaultValue: 12 }
                    ParamKnob { label: "twist"; from: -1; to: 1; stepSize: 0.001; origin: 0; value: -0.297; defaultValue: 0 }
                    ParamKnob { label: "ring lights up"; unit: " ms"; from: 0; to: 4500; stepSize: 50; value: 2500; ticks: 0 }
                    ParamKnob { label: "past the end"; from: 0; to: 10; limitFrom: 0; value: 12 }
                    ParamKnob { label: "disabled"; from: 0; to: 10; value: 4; enabled: false }
                }

            }
            ParamSection {
                width: parent.width; title: "Preset slots"; note: "faint: empty slots, still pickable"
                ParamChoice { width: parent.width; label: "a filled slot picked"; model: ["1", "2", "3", "4", "5", "6", "7", "8"]; currentIndex: 1; faint: [3, 5, 6, 7] }
                ParamChoice { width: parent.width; label: "an empty slot picked: outlined, not filled"; model: ["1", "2", "3", "4", "5", "6", "7", "8"]; currentIndex: 3; faint: [3, 5, 6, 7] }
            }
            ParamSection {
                width: parent.width; title: "Icons"; note: "every ParamIcon, by the name a button takes"
                ParamIcon { id: iconList; visible: false }
                Flow {
                    width: parent.width
                    spacing: Theme.s(6)
                    Repeater {
                        model: iconList.names
                        Column {
                            required property string modelData
                            spacing: Theme.s(3)
                            width: Theme.s(70)
                            ParamButton { anchors.horizontalCenter: parent.horizontalCenter; icon: modelData; tip: modelData }
                            ParamText { width: parent.width; small: true; tone: "faint"; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: modelData }
                        }
                    }
                }
            }
            ParamSection {
                width: parent.width; title: "Buttons"
                Flow {
                    width: parent.width
                    spacing: Theme.s(6)
                    ParamButton { text: "Save as defaults"; accent: true; onClicked: win.saveDefaults() }
                    ParamButton { text: "Reset to installed defaults"; onClicked: win.resetAll() }
                    ParamButton { icon: "copy"; tip: "Copy" }
                    ParamButton { icon: "fullscreen"; tip: "Preview full screen"; checkable: true }
                    ParamButton { icon: "delete"; tip: "Delete preset"; danger: true }
                    ParamButton { icon: "volume"; tip: "Mute" }
                    ParamButton { icon: "mute"; tip: "Unmute"; checkable: true; checked: true }
                    ParamButton { text: "Disabled"; enabled: false }
                    ParamButton { text: "Disabled accent"; accent: true; enabled: false }
                }
                Flow {
                    width: parent.width
                    spacing: 1
                    ParamButton { icon: "prev"; implicitWidth: Theme.s(34) }
                    ParamButton { icon: "rewind"; implicitWidth: Theme.s(34) }
                    ParamButton { icon: "play"; implicitWidth: Theme.s(34); checkable: true; checked: true }
                    ParamButton { icon: "pause"; implicitWidth: Theme.s(34) }
                    ParamButton { icon: "stop"; implicitWidth: Theme.s(34) }
                    ParamButton { icon: "forward"; implicitWidth: Theme.s(34) }
                    ParamButton { icon: "next"; implicitWidth: Theme.s(34) }
                    ParamButton { icon: "record"; implicitWidth: Theme.s(34) }
                }
                ParamButton { width: parent.width; text: "A full-width button with a label long enough to need the room" }

            }
            ParamSection {
                width: parent.width; title: "Save dialog"; note: "where a Save goes; click a chip for its values"
                ParamButton {
                    icon: "save"; tip: "Save to..."; accent: true
                    onClicked: saveDialog.open()
                }
                ParamText { id: savedTo; width: parent.width; text: "" ; visible: text.length > 0 }
                ParamSaveDialog {
                    id: saveDialog
                    currentIndex: 2
                    onAccepted: i => savedTo.text = "Saved to " + targets[i].name
                    resetText: "Delete"
                    fromLabel: "in the file"
                    toLabel: "on screen"
                    resetTip: "Delete this file: back to the values under it"
                    onResetClicked: i => savedTo.text = "Deleted " + targets[i].name
                    loadText: "Load"
                    loadTip: "This file's values onto the panel, unsaved"
                    onLoadClicked: i => savedTo.text = "Loaded " + targets[i].name
                    targets: [
                        { name: "Application", path: "C:/Program Files/Studio/MyApp/settings/app_settings.toml",
                          status: "existing", unusable: "Read-Only", detail: "You cannot write to the folder C:/Program Files/Studio/MyApp/settings." },
                        { name: "Application Platform", path: "%APP%/settings/%CFG_FOLDER%/app_settings.toml",
                          status: "new", unusable: "Not Set", detail: "%CFG_FOLDER% is not set, so this folder is not used." },
                        { name: "Local", path: "C:/Users/user/Documents/studio/settings/MyApp/app_settings.toml",
                          status: "existing", badge: "Loaded", active: true, updates: ["interactive.layout.titleYMm = 34"],
                          overrides: ["touch.yMm = 400 (Application)", "interactive.guess.answerHoldMs = 1500 (Application)"],
                          overridden: ["title.xMm = 120 (Local Platform)"],
                          changes: [
                              { key: "interactive.layout.titleYMm", from: "30", to: "34", kind: "updates", note: "" },
                              { key: "touch.yMm", from: "380", to: "400", kind: "overrides", note: "" },
                              { key: "interactive.guess.answerHoldMs", from: "1200", to: "1500", kind: "overrides", note: "" },
                              { key: "title.xMm", from: "100", to: "110", kind: "overridden", note: "No effect: Local Platform sets it to 120" },
                              { key: "interactive.layout.equipmentTitleSizeMm", from: "", to: "64", kind: "adds", note: "" }
                          ] },
                        { name: "Local Platform", path: "C:/Users/user/Documents/studio/settings/MyApp/a-platform-folder-with-a-long-name/app_settings.toml",
                          status: "new", overrides: ["touch.yMm = 400 (Application)"] },
                        { name: "Nothing changed here", path: "D:/somewhere/else.toml", status: "new" }
                    ]
                }
            }
            ParamSection {
                width: parent.width; title: "On / off"; note: "in a grid"
                ParamGrid {
                    width: parent.width
                    minColumnWidth: Theme.s(170)
                    ParamCheck { text: "Tiles" }
                    ParamCheck { text: "Outline LED tiles"; checked: true }
                    ParamCheck { text: "Disabled"; enabled: false; checked: true }
                    ParamToggle { text: "Preview full screen" }
                    ParamToggle { text: "Sound"; checked: true }
                    ParamToggle { text: "Disabled"; enabled: false }
                    ParamCheck { text: "a check with a label far too long to fit in its cell" }
                }

            }
            ParamSection {
                // Any item can declare its own accent: everything inside draws in it.
                property color accent: "#b794ff"
                width: parent.width; title: "Own accent"; note: "property color accent on the section"
                ParamSlider { width: parent.width; key: "gallery.ownAccent"; label: "deck B volume"; unit: " %"; from: 0; to: 100; value: 70; compact: false }
                Flow {
                    width: parent.width
                    spacing: Theme.s(6)
                    ParamButton { icon: "play"; tip: "Play"; accent: true }
                    ParamButton { text: "Sync"; checkable: true; checked: true }
                    ParamToggle { text: "Loop"; checked: true }
                }
            }
            ParamSection {
                width: parent.width; title: "XY pad"; note: "drag the dot; Shift fine, Ctrl snaps"
                ParamXY {
                    width: parent.width
                    label: "plain, −100..100"
                    xValue: 30; yValue: -40; defaultX: 0; defaultY: 0
                }
                ParamGrid {
                    width: parent.width
                    minColumnWidth: Theme.s(180)
                    ParamXY { label: "graph (y up), 0..1"; xFrom: 0; xTo: 1; yFrom: 0; yTo: 1; stepSize: 0.01; yDown: false; xValue: 0.7; yValue: 0.25 }
                    ParamXY { label: "disabled"; xValue: -20; yValue: 50; enabled: false }
                    ParamXY { label: "pad only"; showValues: false; aspect: 0.5; xFrom: -1; xTo: 1; yFrom: -1; yTo: 1; stepSize: 0.01; xValue: 0; yValue: -0.4 }
                }

            }
            ParamSection {
                width: parent.width; title: "Text and lights"
                ParamText { width: parent.width; text: "A note under some controls, dim, wrapping when it runs longer than the column is wide." }
                ParamText { width: parent.width; tone: "normal"; text: "Saved." }
                ParamText { width: parent.width; tone: "faint"; small: true; mono: true; elide: Text.ElideMiddle; wrapMode: Text.NoWrap; text: "C:/Users/someone/Documents/studio/settings/a/very/long/path/app_settings.toml" }
                Row {
                    spacing: Theme.s(10)
                    ParamText { caps: true; text: "sound" }
                    ParamText { caps: true; text: "plays" }
                    ParamText { caps: true; text: "level" }
                }
                Row {
                    spacing: Theme.s(10)
                    ParamLight { on: true; anchors.verticalCenter: parent.verticalCenter }
                    ParamText { tone: "normal"; text: "playing" }
                    ParamLight { on: false; anchors.verticalCenter: parent.verticalCenter }
                    ParamText { text: "silent" }
                    ParamLight { on: true; enabled: false; anchors.verticalCenter: parent.verticalCenter }
                    ParamText { text: "disabled" }
                }

            }
            ParamSection {
                width: parent.width; title: "Choices"
                ParamChoice { width: parent.width; label: "overall preset"; model: ["1", "2"]; currentIndex: 0; cellHeight: Theme.s(44); cellMinWidth: Theme.s(44) }
                ParamChoice { width: parent.width; label: "shader"; model: ["ring", "mirror", "wave", "burst"]; currentIndex: 1 }
                ParamChoice { width: parent.width; label: "many (wraps)"; model: ["1","2","3","4","5","6","7","8","9","10","11","12","13","14","15","16","17","18","19","20"]; currentIndex: 6 }
                ParamCombo { width: parent.width; label: "blend mode"; model: ["normal", "add", "screen", "multiply", "overlay", "difference"]; currentIndex: 1 }
                ParamCombo { width: parent.width; label: "a long list (scrolls)"; model: 40; currentIndex: 12 }
                ParamCombo { width: parent.width; label: "disabled"; model: ["one", "two"]; enabled: false }

            }
            ParamSection {
                width: parent.width; title: "Text"
                ParamField { width: parent.width; label: "settings file"; mono: true; text: "C:/Users/someone/settings/MyApp/app_settings.toml" }
                ParamField { width: parent.width; label: "preset name"; placeholder: "untitled preset" }

            }
            ParamSection {
                width: parent.width; title: "Tables"; note: "read-only rows; click or Up / Down to pick"
                ParamTable {
                    width: parent.width
                    label: "presets (a picked row, numbers right-aligned)"
                    columns: ["name", { title: "reach", width: 70, align: "right" }, { title: "speed", width: 70, align: "right" }, { title: "saved", width: 0.28 }]
                    rows: [["calm", "0.20", "0.10", "today 09:12"], ["default", "0.68", "0.30", "installed"], ["festival", "0.92", "0.85", "2 days ago"],
                           ["night", "0.45", "0.22", "last week"], ["a preset whose name runs past its column", "1.00", "1.00", "last month"]]
                    currentRow: 1
                    visibleRows: 5
                }
                ParamTable {
                    width: parent.width
                    label: "a long log (scrolls under the header), mono"
                    mono: true
                    columns: [{ title: "time", width: 80 }, { title: "level", width: 60 }, "message"]
                    rows: Array.from({ length: 40 }, (_, i) => ["15:" + String(10 + Math.floor(i / 2)).padStart(2, "0") + ":" + String((i * 7) % 60).padStart(2, "0"), i % 9 === 4 ? "warn" : "info", "frame " + (1200 + i * 30) + " rendered in " + (11 + (i * 3) % 7) + " ms"])
                }
                ParamTable {
                    width: parent.width
                    label: "a rated listing (cells with a tone), not pickable"
                    selectable: false
                    columns: ["metric", { title: "now", width: 70, align: "right" }, { title: "ideal", width: 0.3 }, { title: "rating", width: 70 }]
                    rows: [["frame rate", "60 fps", "60 fps", { text: "good", tone: "good" }],
                           ["slow frames", "8 a min", "3 a min or fewer", { text: "OK", tone: "ok" }],
                           ["GPU memory", "19 GB", "under 60%", { text: "poor", tone: "bad" }],
                           ["sensor", "-", "connected", { text: "n/a", tone: "dim" }]]
                    visibleRows: 4
                }
                ParamTable { width: parent.width; label: "no rows yet"; columns: ["device", "port", "status"]; visibleRows: 3; placeholder: "no devices found" }
                ParamTable { width: parent.width; label: "disabled"; columns: ["a", "b"]; rows: [["one", "1"], ["two", "2"]]; visibleRows: 2; currentRow: 0; enabled: false }
            }
            ParamSection {
                width: parent.width; title: "Meters"; note: "read-only, for live values only"
                ParamMeter { width: parent.width; label: "meter: a live 0..1"; value: live.a }
                ParamGrid {
                    width: parent.width
                    minColumnWidth: Theme.s(130)
                    ParamGauge { label: "gauge, warns at 85%"; value: live.load; unit: "%"; decimals: 0; to: 100; warnAt: 85 }
                    ParamGauge { label: "gauge, no warning"; value: live.a }
                }
                Row {
                    spacing: Theme.s(10)
                    ParamLevel { label: "L"; value: live.l; warnAt: 0.8 }
                    ParamLevel { label: "R"; value: live.r; warnAt: 0.8 }
                    ParamLevel { label: "no warn"; value: live.a; segments: 10 }
                }
                // a curve the user shapes: here a roll-up screen's run, the dot where it is now
                ParamCurve {
                    id: rollCurve
                    width: parent.width
                    label: "curve: a screen rolling up, slowing near the top"
                    valueText: "6.9 s"
                    duration: 6.9
                    fromLabel: "down"; toLabel: "up"; startLabel: "0 s"; endLabel: "6.9 s"
                    points: [{ t: 0, v: 0 }, { t: 0.15, v: 0.12 }, { t: 0.75, v: 0.88 }, { t: 1, v: 1 }]
                    defaultPoints: [{ t: 0, v: 0 }, { t: 1, v: 1 }]
                    position: live.a
                }
                ParamCurve {
                    width: parent.width
                    label: "curve, straight lines between the points (smooth off)"
                    smooth: false
                    points: [{ t: 0, v: 0 }, { t: 0.15, v: 0.12 }, { t: 0.75, v: 0.88 }, { t: 1, v: 1 }]
                    plotHeight: Theme.s(60)
                }
                ParamGraph {
                    id: loadGraph
                    width: parent.width
                    label: "graph: the load, a reading every 0.25 s"
                    unit: "%"; decimals: 0; to: 100
                    mark: 85; warnAt: 85
                    interval: 0.25
                }
                // narrow, in a grid: a smaller readout, only the ends of the scale and the time
                ParamGrid {
                    width: parent.width
                    minColumnWidth: Theme.s(150); maxColumns: 3
                    columnSpacing: Theme.s(8)
                    ParamGraph { id: smallA; label: "narrow: load"; unit: "%"; decimals: 0; to: 100; plotHeight: Theme.s(40); interval: 0.25 }
                    ParamGraph { id: smallB; label: "narrow: a 0..1, highlighted"; highlighted: true; to: 1; plotHeight: Theme.s(40); interval: 0.25 }
                    ParamGraph { label: "narrow, empty"; unit: " fps"; decimals: 0; to: 120; mark: 60; plotHeight: Theme.s(40) }
                }
                ParamGraph { width: parent.width; label: "graph, no readings yet"; unit: " fps"; decimals: 0; to: 120; mark: 60 }
                ParamGraph {
                    id: overGraph
                    width: parent.width
                    label: "graph, readings past its top (they stay at the top)"
                    valueText: "past the scale"
                    to: 0.5; decimals: 2; plotHeight: Theme.s(50); interval: 0.25
                }
                ParamGraph {
                    id: stepGraph
                    width: parent.width
                    label: "graph, a jump flashes it: up red, down blue (lower is better)"
                    unit: " ms"; decimals: 0; to: 40; mark: 16.7; interval: 0.25; better: -1
                }
                ParamGraph {
                    id: gapGraph
                    width: parent.width
                    label: "graph with gaps: add(NaN) when there is nothing to read"
                    unit: "%"; decimals: 0; to: 100; mark: 90; interval: 0.25; better: 1
                }
                Timer {
                    interval: 250; running: true; repeat: true
                    property int n: 0
                    onTriggered: {
                        loadGraph.add(live.load); overGraph.add(live.a); smallA.add(live.load); smallB.add(live.a)
                        n++
                        stepGraph.add((Math.floor(n / 16) % 2 ? 28 : 8) + Math.random() * 2)
                        // readings for 5 s, then none for 3 s; a lone one now and then
                        gapGraph.add(n % 32 < 20 ? 92 + Math.random() * 8 : n % 32 === 26 ? 70 : NaN)
                    }
                }
            }
        }

        // --- column 3: a panel in use -----------------------------------------------
        // Sections for what's always wanted, folding groups where there are
        // many and one at a time will do, grids only for runs of alike short
        // controls, meters only for values the app reports.
        ParamPage {
            id: inUse
            width: parent.width / 3
            height: parent.height

            QtObject {
                id: particles
                property int overall: 0
                property real reachMin: 0.05
                property real reachMax: 0.7
                property real speed: 0.3
                property real distortion: 0.5
                property int slices: 12
                property real twist: -0.25
            }
            property string openGroup: "particles"

            ParamSection {
                width: parent.width; title: "Info card"
                ParamXY {
                    width: parent.width
                    key: "card.position"
                    label: "card position on the screen, from centre"
                    unit: " mm"
                    xFrom: -960; xTo: 960; yFrom: -540; yTo: 540; gridStep: 120
                    xValue: 240; yValue: -240; defaultX: 240; defaultY: -240
                    footprintWidth: 400; footprintHeight: 150; footprintFromCorner: true
                    ghosts: [{ x: 0, y: 360, label: "button" }, { x: 0, y: 120, label: "start" }]
                }
                // Sliders only pair up when each still gets a full-width row's worth.
                ParamGrid {
                    width: parent.width
                    minColumnWidth: Theme.s(300)
                    ParamSlider { label: "width"; unit: " mm"; from: 100; to: 800; value: 400; defaultValue: 400 }
                    ParamSlider { label: "title size"; unit: " mm"; from: 10; to: 150; value: 60; defaultValue: 60 }
                }
            }

            ParamSection {
                width: parent.width; title: "Running"; note: "live, read-only"
                ParamGrid {
                    width: parent.width
                    minColumnWidth: Theme.s(130)
                    ParamGauge { id: gpu; label: "GPU load"; value: live.load; unit: "%"; decimals: 0; to: 100; warnAt: 85 }
                    Item {
                        height: gpu.height
                        Row {
                            id: mix
                            anchors.centerIn: parent
                            spacing: Theme.s(8)
                            ParamLevel { label: "music"; value: live.l; warnAt: 0.8; barHeight: Theme.s(80) }
                            ParamLevel { label: "sparks"; value: live.r; warnAt: 0.8; barHeight: Theme.s(80) }
                        }
                    }
                }
                ParamMeter { width: parent.width; label: "the guess the visuals follow"; value: live.a }
                // a reflective LCD (any skin; it's at home in hardware)
                Row {
                    spacing: Theme.s(8)
                    ParamLCD {
                        label: "load"
                        ParamSevenSeg { text: Math.round(live.load) + ""; digits: 3; digitHeight: Theme.s(26); ink: Theme.lcdInk; ghost: Theme.lcdGhost }
                    }
                    ParamLCD {
                        label: "time"
                        ParamSevenSeg { text: "10.36"; digits: 4; digitHeight: Theme.s(26); ink: Theme.lcdInk; ghost: Theme.lcdGhost }
                    }
                }
            }

            ParamHeading { width: parent.width; text: "Effects"; note: "one open at a time" }
            ParamGroup {
                width: parent.width; title: "Motion"
                open: inUse.openGroup === "motion"
                onToggled: o => inUse.openGroup = o ? "motion" : ""
                ParamSlider { width: parent.width; label: "fades over"; unit: " ms"; from: 0; to: 5000; stepSize: 50; value: 900 }
                ParamSlider { width: parent.width; label: "shake"; from: 0; to: 1; stepSize: 0.01; value: 0.4 }
            }
            ParamGroup {
                width: parent.width; title: "Particles"; note: "preset 2"
                open: inUse.openGroup === "particles"
                onToggled: o => inUse.openGroup = o ? "particles" : ""
                ParamChoice { width: parent.width; label: "overall preset"; model: ["1", "2"]; currentIndex: particles.overall; onActivated: i => particles.overall = i; cellHeight: Theme.s(40); cellMinWidth: Theme.s(40) }
                ParamSlider { width: parent.width; label: "reach min"; from: 0; to: 1; stepSize: 0.001; value: particles.reachMin; onMoved: v => particles.reachMin = v; defaultValue: 0.05 }
                ParamSlider { width: parent.width; label: "reach max"; from: 0; to: 1; stepSize: 0.001; value: particles.reachMax; onMoved: v => particles.reachMax = v; defaultValue: 0.7 }
                ParamSlider { width: parent.width; label: "speed"; from: 0; to: 2; stepSize: 0.01; value: particles.speed; onMoved: v => particles.speed = v; defaultValue: 0.3 }
                ParamSlider { width: parent.width; label: "distortion"; from: 0; to: 1; stepSize: 0.001; value: particles.distortion; onMoved: v => particles.distortion = v }
                ParamGroup {
                    width: parent.width; title: "Mirror"; open: true
                    ParamGrid {
                        width: parent.width
                        minColumnWidth: Theme.s(110)
                        ParamKnob { label: "slices"; from: 3; to: 24; value: particles.slices; onMoved: v => particles.slices = v; defaultValue: 12 }
                        ParamKnob { label: "twist"; from: -1; to: 1; stepSize: 0.001; origin: 0; value: particles.twist; onMoved: v => particles.twist = v; defaultValue: 0 }
                        ParamKnob { label: "strength"; from: 0; to: 1; stepSize: 0.01; value: 0.9 }
                    }
                }
            }
            ParamGroup {
                width: parent.width; title: "Wave"
                open: inUse.openGroup === "wave"
                onToggled: o => inUse.openGroup = o ? "wave" : ""
                ParamSlider { width: parent.width; label: "water line"; unit: " mm"; from: -400; to: 400; origin: 0; value: -120 }
            }
            ParamGroup {
                width: parent.width; title: "Burst (empty)"
                open: inUse.openGroup === "burst"
                onToggled: o => inUse.openGroup = o ? "burst" : ""
            }

            ParamCode {
                width: parent.width
                open: true
                title: "Particle values (paste into settings/app_settings.toml)"
                text: "[particles]\noverall = " + (particles.overall + 1)
                    + "\n\n[particles.preset2]\nreachMin = " + particles.reachMin
                    + "\nreachMax = " + particles.reachMax
                    + "\nspeed = " + particles.speed
                    + "\ndistortion = " + particles.distortion
                    + "\n\n[particles.mirror.preset2]\nslices = " + particles.slices
                    + "\ntwist = " + particles.twist
            }
            ParamCode { width: parent.width; title: "Layout values (folded, the default)"; text: "[card]\nxMm = 120\nyMm = -80\n\n[touch]\nyMm = 60" }

            ParamSection {
                width: parent.width; title: "Defaults on this machine"
                Text { width: parent.width; wrapMode: Text.Wrap; color: Theme.textDim; font.family: Theme.family; font.pixelSize: Theme.labelSize
                       text: "Changes here last until the app restarts. Save them to make them this machine's defaults." }
                Flow {
                    width: parent.width
                    spacing: Theme.s(6)
                    ParamButton { text: "Save as defaults"; accent: true; onClicked: win.saveDefaults() }
                    ParamButton { text: "Reset to installed defaults"; onClicked: win.resetAll() }
                }
            }
        }
    }

    // A second panel that declares its own accent: its controls draw in pink
    // whatever the swatches set, so two panels in one app look apart.
    Window {
        id: second
        property color accent: "#ff79c6"
        objectName: "secondPanel"
        title: "HighlighterUI second panel (own accent)"
        width: Theme.s(380); height: Theme.s(460)
        color: Theme.page
        ParamPage {
            anchors.fill: parent
            ParamHeading { width: parent.width; text: "Sound panel"; note: "property color accent: pink" }
            ParamSlider { width: parent.width; key: "second.music"; label: "music volume"; unit: " %"; from: 0; to: 100; value: 70; defaultValue: 80; compact: false }
            ParamSlider { width: parent.width; key: "second.effects"; label: "effects volume"; unit: " %"; from: 0; to: 100; value: 45 }
            ParamGrid {
                width: parent.width
                minColumnWidth: Theme.s(110)
                ParamKnob { label: "pan"; from: -1; to: 1; stepSize: 0.01; origin: 0; value: -0.3 }
                ParamKnob { label: "reverb"; from: 0; to: 1; stepSize: 0.01; value: 0.6 }
            }
            ParamCheck { text: "mute while idle"; checked: true }
            ParamToggle { text: "sparks"; checked: true }
            ParamChoice { width: parent.width; label: "mix"; model: ["quiet", "normal", "loud"]; currentIndex: 1 }
            Row {
                spacing: Theme.s(10)
                ParamLight { on: true; anchors.verticalCenter: parent.verticalCenter }
                ParamText { tone: "normal"; text: "music playing" }
            }
            ParamMeter { width: parent.width; label: "level"; value: live.l }
            ParamButton { text: "Save as defaults"; accent: true }
        }
    }

    // Stand-ins for live values from an app.
    QtObject {
        id: live
        property real a: 0
        property real load: 40
        property real l: 0.3
        property real r: 0.3
        readonly property Timer tick: Timer {
            interval: 70; running: true; repeat: true
            onTriggered: {
                const n = Date.now() / 1000
                live.a = 0.5 + 0.45 * Math.sin(n * 0.9)
                live.load = Math.max(0, Math.min(100, live.load + (Math.random() - 0.48) * 9))
                live.l = Math.max(0, Math.min(1, 0.55 + 0.35 * Math.sin(n * 3.1) + (Math.random() - 0.5) * 0.25))
                live.r = Math.max(0, Math.min(1, 0.5 + 0.35 * Math.sin(n * 2.7 + 1) + (Math.random() - 0.5) * 0.25))
            }
        }
    }
}
