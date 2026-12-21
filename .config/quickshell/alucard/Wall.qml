import QtQuick

Canvas {
    id: scene
    required property var stateModel
    readonly property var swatch: stateModel.colors
    onSwatchChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    // Один кадр при смене палитры или размера. Рисунок детерминирован.
    onPaint: {
        if (!swatch || width < 1 || height < 1) return
        const c = getContext("2d")
        c.reset()
        c.translate(width/2, height*0.43)
        const k = Math.max(width/1800, height/1000)
        c.scale(k,k)
        let seed = 148
        function rand() { seed = seed*16807%2147483647; return seed/2147483647 }
        function disk(x,y,r,color) {
            c.beginPath(); c.arc(x,y,r,0,Math.PI*2); c.fillStyle=color; c.fill()
        }
        function triangle(x,y,w,h,color) {
            c.beginPath(); c.moveTo(x-w,y); c.lineTo(x,y-h); c.lineTo(x+w,y)
            c.closePath(); c.fillStyle=color; c.fill()
        }
        const sky = c.createLinearGradient(0,-420,0,350)
        sky.addColorStop(0,swatch[0]); sky.addColorStop(0.56,swatch[4]); sky.addColorStop(1,swatch[3])
        c.fillStyle=sky; c.fillRect(-950,-490,1900,1100)
        for(let i=0;i<310;i++) disk(rand()*1800-900,rand()*580-430,rand()*1.1,swatch[5])
        disk(0,-10,212,swatch[2]); disk(0,-10,210,swatch[3])
        disk(0,-10,192,swatch[2]); disk(13,-20,181,swatch[0])
        for(let i=0;i<80;i++){
            let a=i*Math.PI/40, d=i%10===0 ? 248 : 218
            c.beginPath(); c.moveTo(Math.cos(a)*213,Math.sin(a)*213-10)
            c.lineTo(Math.cos(a)*d,Math.sin(a)*d-10);c.strokeStyle=swatch[2];c.stroke()
        }
        for(let layer=0;layer<3;layer++){
            let col=[swatch[4],swatch[1],swatch[0]][layer]
            c.beginPath(); c.moveTo(-960,620)
            for(let x=-960;x<=960;x+=8)
                c.lineTo(x,267+layer*98-Math.abs(x)*0.27+Math.sin(x/61+layer*4)*47-rand()*26)
            c.lineTo(960,620);c.closePath();c.fillStyle=col;c.fill()
        }
        // Шпили и узкие окна из красного стекла.
        for(let i=-7;i<=7;i++){
            let x=i*40, y=98+Math.abs(i)*22+rand()*33
            c.fillStyle=swatch[0];c.fillRect(x-21,y,42,510)
            triangle(x,y,25,60+rand()*112,swatch[0])
            c.fillStyle=swatch[3]
            for(let j=0;j<3;j++) c.fillRect(x-10+j*9,y+14,3,28+rand()*33)
        }
        c.fillStyle=swatch[0]; c.fillRect(-34,6,68,510);triangle(0,7,36,116,swatch[0])
        c.fillRect(-2,-151,4,72);c.fillRect(-17,-136,34,3)
        c.fillStyle=swatch[2];c.fillRect(-1,6,2,124);c.fillRect(-17,42,34,2)
        for(let i=0;i<65;i++) disk(rand()*1800-900,rand()*250+275,rand()*1.9,swatch[3])
    }
}
