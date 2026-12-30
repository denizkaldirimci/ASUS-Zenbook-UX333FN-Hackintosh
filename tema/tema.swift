// Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
import AppKit
let S = CGColorSpace(name: CGColorSpace.sRGB)!
func canvas(_ w:Int,_ h:Int,_ draw:(CGContext)->Void)->CGImage{
  let c=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:0,space:S,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
  c.interpolationQuality = .high; draw(c); return c.makeImage()! }
func save(_ i:CGImage,_ p:String){ let r=NSBitmapImageRep(cgImage:i); try! r.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:p)) }
func col(_ h:Int,_ a:CGFloat=1)->CGColor{ CGColor(srgbRed:CGFloat((h>>16)&255)/255,green:CGFloat((h>>8)&255)/255,blue:CGFloat(h&255)/255,alpha:a) }
func grad(_ c:[CGColor],_ l:[CGFloat])->CGGradient{ CGGradient(colorsSpace:S,colors:c as CFArray,locations:l)! }
func symbol(_ n:String,_ pt:CGFloat,_ w:NSFont.Weight,_ color:NSColor)->(CGImage,CGSize)?{
  guard let b=NSImage(systemSymbolName:n,accessibilityDescription:nil)?.withSymbolConfiguration(.init(pointSize:pt,weight:w).applying(.init(paletteColors:[color]))) else {return nil}
  let sz=b.size; let i=canvas(Int(ceil(sz.width)),Int(ceil(sz.height))){c in
    NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current=NSGraphicsContext(cgContext:c,flipped:false); b.draw(in:CGRect(origin:.zero,size:sz)); NSGraphicsContext.restoreGraphicsState() }
  return (i,sz) }
// 128x128'lik karo: 112 px yuvarlatilmis kare, hafif golge
func tile(_ k:CGFloat,_ top:Int,_ bot:Int,_ inner:@escaping (CGContext,CGRect)->Void)->CGImage{
  canvas(Int(128*k),Int(128*k)){c in c.scaleBy(x:k,y:k)
    let r=CGRect(x:10,y:11,width:108,height:108); let p=CGPath(roundedRect:r,cornerWidth:25,cornerHeight:25,transform:nil)
    c.saveGState(); c.setShadow(offset:CGSize(width:0,height:-2*k),blur:6*k,color:col(0,0.45)); c.addPath(p); c.setFillColor(col(bot)); c.fillPath(); c.restoreGState()
    c.saveGState(); c.addPath(p); c.clip(); c.drawLinearGradient(grad([col(top),col(bot)],[0,1]),start:CGPoint(x:64,y:119),end:CGPoint(x:64,y:11),options:[])
    c.restoreGState()
    let e=CGPath(roundedRect:r.insetBy(dx:0.5,dy:0.5),cornerWidth:24.5,cornerHeight:24.5,transform:nil)
    c.addPath(e); c.setStrokeColor(col(0xFFFFFF,0.16)); c.setLineWidth(1); c.strokePath()
    inner(c,r) } }
func glyph(_ n:String,_ size:CGFloat,_ dy:CGFloat=0,_ color:NSColor = .white)->(CGContext,CGRect)->Void{ {c,r in
    guard let (i,s)=symbol(n,size*4,.regular,color) else {print("simge yok",n);return}
    let m=size/max(s.width,s.height); let w=s.width*m,h=s.height*m; c.draw(i,in:CGRect(x:r.midX-w/2,y:r.midY-h/2+dy,width:w,height:h)) } }
let win:(CGContext,CGRect)->Void={c,r in c.setFillColor(col(0xFFFFFF)); let s:CGFloat=25,g:CGFloat=3.5
  for x in 0..<2 { for y in 0..<2 { c.addPath(CGPath(roundedRect:CGRect(x:r.midX+(x==0 ? -s-g/2 : g/2),y:r.midY+(y==0 ? -s-g/2 : g/2),width:s,height:s),cornerWidth:2,cornerHeight:2,transform:nil)) } }; c.fillPath() }
let gray=(0x5A6072,0x343847)
let icons:[(String,Int,Int,(CGContext,CGRect)->Void)]=[
 ("Apple",0xFFFFFF,0xC4CAD8,glyph("apple.logo",60,2,NSColor(srgbRed:0.11,green:0.12,blue:0.17,alpha:1))),("Windows",0x3CB0FA,0x0B62C8,win),
 ("AppleRecv",gray.0,gray.1,glyph("arrow.counterclockwise",54)),("ExtAppleRecv",gray.0,gray.1,glyph("square.and.arrow.down",56,2)),
 ("HardDrive",gray.0,gray.1,glyph("internaldrive.fill",60)),("ExtHardDrive",gray.0,gray.1,glyph("externaldrive.fill",60)),
 ("Shell",gray.0,gray.1,glyph("terminal.fill",58)),("Tool",gray.0,gray.1,glyph("wrench.and.screwdriver.fill",56)),("ResetNVRAM",gray.0,gray.1,glyph("memorychip",60))]
for (n,a,b,f) in icons { for k in [1,2] { save(tile(CGFloat(k),a,b,f),"png/\(n)@\(k).png") } }
for k in [1,2] { let q=CGFloat(k)
  save(canvas(144*k,144*k){c in c.scaleBy(x:q,y:q); let r=CGRect(x:4,y:5,width:136,height:136).insetBy(dx:1,dy:1)
    let p=CGPath(roundedRect:r,cornerWidth:34,cornerHeight:34,transform:nil); c.addPath(p); c.setFillColor(col(0xFFFFFF,0.13)); c.fillPath(); c.addPath(p); c.setStrokeColor(col(0xFFFFFF,0.55)); c.setLineWidth(1.5); c.strokePath() },"png/Selected@\(k).png") }
// arka plan: kenarlari siyaha inen koyu lacivert, iki yumusak isik; bantlasmaya karsi hafif gren
func background(_ W:Int,_ H:Int)->CGImage{
  let c=CGContext(data:nil,width:W,height:H,bitsPerComponent:8,bytesPerRow:W*4,space:S,bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue)!
  let d=c.data!.bindMemory(to:UInt8.self,capacity:W*H*4); var g=SystemRandomNumberGenerator(); _=g
  var seed:UInt64=333; func rnd()->Double{ seed ^= seed<<13; seed ^= seed>>7; seed ^= seed<<17; return Double(seed%1000)/1000 }
  func blob(_ x:Double,_ y:Double,_ cx:Double,_ cy:Double,_ rx:Double,_ ry:Double)->Double{ let a=(x-cx)/rx,b=(y-cy)/ry; return exp(-(a*a+b*b)) }
  for y in 0..<H { for x in 0..<W { let u=Double(x)/Double(W),v=Double(y)/Double(H)
    let b1=blob(u,v,0.34,0.36,0.36,0.50),b2=blob(u,v,0.70,0.62,0.34,0.48)
    var R=6.0+30*b1+6*b2,G=8.0+22*b1+30*b2,B=16.0+58*b1+58*b2
    let dx=(u-0.5)/0.78,dy=(v-0.5)/0.78; let f=1.0-0.75*min(1.0,(dx*dx+dy*dy)*(dx*dx+dy*dy)*1.6+(dx*dx+dy*dy)*0.35); let n=rnd()
    R=R*f+n;G=G*f+n;B=B*f+n; let o=(y*W+x)*4; d[o]=UInt8(min(255,R)); d[o+1]=UInt8(min(255,G)); d[o+2]=UInt8(min(255,B)); d[o+3]=255 } }
  return c.makeImage()! }
let bg=background(1920,1080); save(bg,"png/Background@1.png")
func img(_ p:String)->CGImage{ NSBitmapImageRep(data:try! Data(contentsOf:URL(fileURLWithPath:p)))!.cgImage! }
// OpenCanopy yerlesimiyle onizleme
let labels=["MACOS","Windows","Recovery 14.8.10","OPENCORE","UEFI Shell","Reset NVRAM"]
func preview(_ out:String,_ k:Int,_ dir:(String)->String,_ names:[String],_ back:CGImage?){
  let W=1920,H=1080,s=CGFloat(k)
  save(canvas(W,H){c in c.setFillColor(col(0)); c.fill(CGRect(x:0,y:0,width:W,height:H)); if let b=back { c.draw(b,in:CGRect(x:0,y:0,width:W,height:H)) }
    func put(_ i:CGImage,_ x:CGFloat,_ y:CGFloat){ c.draw(i,in:CGRect(x:x,y:CGFloat(H)-y-CGFloat(i.height),width:CGFloat(i.width),height:CGFloat(i.height))) }
    let top=(CGFloat(H)-168*s)/2, x0=(CGFloat(W)-(152*CGFloat(names.count)-8)*s)/2
    put(img(dir("Selected")),x0,top); let sel=img("off/Selector@\(k).png"); put(sel,x0+(144*s-CGFloat(sel.width))/2,top+163*s)
    for (n,ic) in names.enumerated() { let x=x0+CGFloat(n)*152*s; put(img(dir(ic)),x+8*s,top+8*s)
      let a=NSAttributedString(string:labels[n],attributes:[.font:NSFont(name:"Helvetica",size:12*s)!,.foregroundColor:NSColor.white]); let z=a.size()
      NSGraphicsContext.current=NSGraphicsContext(cgContext:c,flipped:false); a.draw(at:CGPoint(x:x+72*s-z.width/2,y:CGFloat(H)-top-(148+12)*s)) }
    let r=img("off/Restart@\(k).png"),d=img("off/ShutDown@\(k).png"),f=img("off/BtnFocus@\(k).png")
    let fw=CGFloat(max(f.width,r.width)),fh=CGFloat(max(f.height,r.height)),x1=(CGFloat(W)-(2*fw+36*s))/2,y1=CGFloat(H)-fh-36*s
    put(d,x1+(fw-CGFloat(d.width))/2,y1+(fh-CGFloat(d.height))/2); put(r,x1+fw+36*s+(fw-CGFloat(r.width))/2,y1+(fh-CGFloat(r.height))/2)
  },out) }
preview("onizleme-resmi.png",1,{"off/\($0)@1.png"},["HardDrive","Windows"],nil)
preview("onizleme-ozel-1x.png",1,{"png/\($0)@1.png"},["Apple","Windows"],bg)
preview("onizleme-ozel-2x.png",2,{"png/\($0)@2.png"},["Apple","Windows"],bg)

preview("onizleme-bosluk.png",2,{"png/\($0)@2.png"},["Apple","Windows","AppleRecv","ExtAppleRecv","Shell","ResetNVRAM"],bg)
