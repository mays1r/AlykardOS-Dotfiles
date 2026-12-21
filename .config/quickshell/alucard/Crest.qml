import QtQuick

Canvas {
    id: crest
    required property var ui
    property string kind: "seal"
    property color tint: ui.accent
    property string styleKey: ui.theme
    onStyleKeyChanged: requestPaint()
    onTintChanged: requestPaint()
    onKindChanged: requestPaint()
    onPaint: {
        const c=getContext("2d")
        c.reset()
        c.scale(width/24,height/24)
        c.lineWidth=1.65
        c.strokeStyle=tint
        c.fillStyle=tint
        function line(p,solid=false) {
            c.beginPath()
            c.moveTo(p[0],p[1])
            for (let i=2;i<p.length;i+=2) c.lineTo(p[i],p[i+1])
            if (solid) c.fill()
            else c.stroke()
        }
        function ring(r) {
            c.beginPath()
            c.arc(12,12,r,0,Math.PI*2)
            c.stroke()
        }
        if (kind==="term") {
            if (styleKey==="blood") line([2,20,2,5,8,5,12,2,16,5,22,5,22,20,2,20])
            else if (styleKey==="steel") line([2,9,7,4,22,4,22,15,17,20,2,20,2,9])
            else ring(10)
            line([7,9,10,12,7,15])
            line([12,15,17,15])
        } else if (styleKey==="steel") {
            for (let side=0;side<2;side++) {
                line([2,2,7,4,18,16,16,18,4,7],true)
                line([14,20,20,14])
                line([17,17,22,22])
                c.translate(24,0)
                c.scale(-1,1)
            }
        } else if (styleKey==="blood") {
            ring(8)
            line([12,0,15,5,13,5,13,8,18,8,21,7,21,12,18,11,13,11,13,19,12,24,11,19,11,11,6,11,3,12,3,7,6,8,11,8,11,5,9,5],true)
        } else {
            ring(7)
            c.beginPath()
            c.arc(12,12,5,Math.PI*1.2,Math.PI*2.15)
            c.stroke()
            for (let i=0;i<8;i++) {
                line([12,0,12,3])
                c.translate(12,12)
                c.rotate(Math.PI/4)
                c.translate(-12,-12)
            }
        }
    }
}
