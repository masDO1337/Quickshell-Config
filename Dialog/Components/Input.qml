import QtQuick

//input
QtObject {
    id: root

    property string name: ""
    property string prompt: "Input"
    property string value: ""
    property string defaultValue: ""

    property bool isPassword: false
    property bool focus: false
    property bool required: false

    readonly property bool valid: !required || value.length > 0

    function reset() {
        value = defaultValue
    }
}