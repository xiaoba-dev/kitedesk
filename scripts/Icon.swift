import AppKit
import Foundation

// Original geometric mark. Rasterize at every macOS icon size.
let root = URL(fileURLWithPath:".build/KiteDesk.iconset",isDirectory:true)
try FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
for pt in [16,32,128,256,512] {
    for scale in [1,2] {
        let n = pt * scale
        let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:n,pixelsHigh:n,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
        let cg = NSGraphicsContext(bitmapImageRep:bitmap)!.cgContext
        cg.scaleBy(x:CGFloat(n)/1024,y:CGFloat(n)/1024)
        let base = CGPath(roundedRect:CGRect(x:88,y:88,width:848,height:848),cornerWidth:200,cornerHeight:200,transform:nil)
        cg.addPath(base)
        cg.clip()
        cg.drawLinearGradient(CGGradient(colorsSpace:CGColorSpaceCreateDeviceRGB(),colors:[
            CGColor(red:0.015,green:0.24,blue:0.28,alpha:1),CGColor(red:0.05,green:0.64,blue:0.51,alpha:1)] as CFArray,locations:[0,1])!,
            start:CGPoint(x:200,y:50),end:CGPoint(x:780,y:940),options:[.drawsAfterEndLocation,.drawsBeforeStartLocation])
        func shape(_ points:[CGPoint],_ color:CGColor) {
            cg.addLines(between:points)
            cg.closePath()
            cg.setFillColor(color)
            cg.fillPath()
        }
        let tip = CGPoint(x:788,y:797)
        shape([CGPoint(x:200,y:524),tip,CGPoint(x:423,y:446)],CGColor(gray:1,alpha:1))
        shape([CGPoint(x:495,y:400),tip,CGPoint(x:544,y:216)],CGColor(red:0.62,green:0.99,blue:0.87,alpha:1))
        shape([CGPoint(x:411,y:372),CGPoint(x:457,y:329),CGPoint(x:330,y:262)],CGColor(gray:1,alpha:1))
        let suffix = scale == 2 ? "@2x" : ""
        try bitmap.representation(using:.png,properties:[:])!.write(to:root.appendingPathComponent("icon_\(pt)x\(pt)\(suffix).png"))
    }
}
