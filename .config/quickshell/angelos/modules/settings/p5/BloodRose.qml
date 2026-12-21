pragma ComponentBehavior: Bound
import QtQuick

// One rose window, redrawn only on resize or palette change. The chapter hand
// rotates independently so navigation never repaints the tracery.
Item {
    id: rose
    required property color accent
    required property color ink
    required property color ground
    required property int chapter
    required property int count
    required property bool still
    Rectangle {
        anchors.fill: parent
        color: rose.ground
    }
    Canvas {
        id: glass
        x: parent.width * 0.19 - width / 2
        y: parent.height * 0.51 - height / 2
        width: Math.min(1100, Math.max(240, Math.round(Math.min(parent.width * 0.68, parent.height * 1.1))))
        height: width
        property color stroke: rose.accent
        property color silver: rose.ink
        onStrokeChanged: requestPaint()
        onSilverChanged: requestPaint()
        onWidthChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.reset();
            c.translate(width/2, height/2);
            c.scale(width/800, height/800);
            c.lineWidth = 1.5;
            c.strokeStyle = stroke;
            c.globalAlpha = 0.38;
            function ring(r) {
                c.beginPath();
                c.arc(0, 0, r, 0, 2*Math.PI);
                c.stroke();
            }
            for (const r of [45, 51, 172, 181, 311, 316, 350, 375]) ring(r);
            for (let i=0; i<16; ++i) {
                c.beginPath();
                c.moveTo(0,-52);
                c.bezierCurveTo(-42,-94,-38,-130,0,-170);
                c.bezierCurveTo(38,-130,42,-94,0,-52);
                c.moveTo(0,-182);
                c.bezierCurveTo(-74,-221,-28,-285,0,-310);
                c.bezierCurveTo(28,-285,74,-221,0,-182);
                c.moveTo(0,-323);
                c.lineTo(6,-334);
                c.lineTo(0,-345);
                c.lineTo(-6,-334);
                c.closePath();
                c.stroke();
                c.rotate(Math.PI/8);
            }
            c.strokeStyle = silver;
            c.globalAlpha = 0.22;
            for (let k=0;k<128;++k) {
                c.beginPath();
                c.moveTo(0,-352);
                c.lineTo(0,k%8===0?-390:k%4===0?-374:-359);
                c.stroke();
                c.rotate(Math.PI/64);
            }
        }
        Item {
            anchors.fill: parent
            rotation: 360 * rose.chapter / Math.max(1, rose.count)
            Behavior on rotation {
                enabled: !rose.still
                RotationAnimation { duration: 330; direction: RotationAnimation.Shortest; easing.type: Easing.OutCubic }
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.075
                width: parent.width * 0.016
                height: width
                rotation: 45
                color: rose.accent
            }
        }
    }
    // Diagonal ribs behind the paper. No timers, blur or screen capture.
    Repeater {
        model: 3
        Rectangle {
            required property int index
            x: rose.width * 0.42 + index * 7
            y: -rose.height * 0.2
            width: index===0 ? 3 : 1
            height: rose.height * 1.4
            rotation: 13
            color: rose.accent
            opacity: index===0 ? 0.58 : 0.24
        }
    }
}
