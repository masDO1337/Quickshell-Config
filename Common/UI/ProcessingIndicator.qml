import QtQuick

Item {
    id: root

    property bool running: true

    property int size: 32
    property real thickness: 3
    property int duration: 900
    property real arcLength: 240

    property color color: "#f3a6a6"
    property color trackColor: "#484848"

    implicitWidth: size
    implicitHeight: size

    Canvas {
        id: canvas

        anchors.fill: parent

        antialiasing: true

        onPaint: {
            const ctx = getContext("2d")

            ctx.clearRect(0, 0, width, height)

            const x = width / 2
            const y = height / 2

            const radius = Math.max(
                0,
                Math.min(width, height) / 2
                    - root.thickness / 2 - 1
            )

            ctx.lineWidth = root.thickness
            ctx.lineCap = "round"

            // Background track
            ctx.beginPath()
            ctx.strokeStyle = root.trackColor
            ctx.arc(x, y, radius, 0, Math.PI * 2)
            ctx.stroke()

            // Rotating arc
            ctx.beginPath()
            ctx.strokeStyle = root.color

            ctx.arc(
                x,
                y,
                radius,
                0,
                root.arcLength * Math.PI / 180
            )

            ctx.stroke()
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        RotationAnimator {
            target: canvas

            from: 0
            to: 360

            duration: root.duration
            loops: Animation.Infinite

            running: root.running && root.visible
        }
    }

    onColorChanged: canvas.requestPaint()
    onTrackColorChanged: canvas.requestPaint()
    onThicknessChanged: canvas.requestPaint()
    onArcLengthChanged: canvas.requestPaint()
}
