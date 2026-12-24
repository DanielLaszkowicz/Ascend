import Foundation
import ImageIO

@main struct Check {
 static func main() throws {
    let dir=URL(fileURLWithPath:"App/Editorial2A")
    let decoder=JSONDecoder()
    let items=try decoder.decode([Drawing].self,from:Data(contentsOf:dir.appendingPathComponent("manifest.json")))
    let r=IllustrationResolver(items)
    precondition(r.items.count==items.count,"Duplicate id or invalid metadata")
    let files=Set(items.map{$0.file})
    let disk=Set((FileManager.default.subpaths(atPath:dir.path) ?? []).filter{["png","jpg","jpeg"].contains(URL(fileURLWithPath:$0).pathExtension.lowercased())})
    precondition(files==disk,"Missing or orphaned files: \(files.symmetricDifference(disk))")
    for f in files {
        let path=dir.appendingPathComponent(f)
        guard let src=CGImageSourceCreateWithURL(path as CFURL,nil),let img=CGImageSourceCreateImageAtIndex(src,0,nil) else {fatalError(f)}
        let group=items.filter{$0.file==f}
        if f.hasSuffix(".jpg"){
            precondition(img.width==1664 && img.height==1664 && group.count==64 && Set(group.compactMap{$0.cell})==Set(0..<64))
            for n in 0..<64 {
                let tile=img.cropping(to:CGRect(x:n%8*208,y:n/8*208,width:208,height:208))!
                let buf=CGContext(data:nil,width:64,height:64,bitsPerComponent:8,bytesPerRow:64,space:CGColorSpaceCreateDeviceGray(),bitmapInfo:0)!
                buf.draw(tile,in:CGRect(x:0,y:0,width:64,height:64))
                let pixels=UnsafeBufferPointer(start:buf.data!.assumingMemoryBound(to:UInt8.self),count:4096)
                precondition(pixels.filter{$0>60}.count>100,"Empty tile \(n)")
            }
        }else{
            precondition(group.count==1 && img.width==320 && img.height==320 && [.first,.last,.premultipliedFirst,.premultipliedLast].contains(img.alphaInfo),"Invalid PNG \(f)")
        }
    }
    let cards=try decoder.decode(Atlas.self,from:Data(contentsOf:URL(fileURLWithPath:"Shared/base.json"))).cards
    let start=Date()
    let plan=r.assign(cards)
    print("seconds",Date().timeIntervalSince(start),"items",items.count,"cards",cards.count,"assigned",plan.count)
    precondition(cards.count>=30 && r.assign(cards.reversed(),saved:plan)==plan)
    for (i,c) in cards.enumerated(){print(i,plan[c.id] ?? "-")}
    print("Unused",Set(r.byID.keys).subtracting(plan.values).sorted())
    func card(_ name:String,_ forced:String?=nil)throws->Resource{
        var raw=["id":"test","title":name]
        raw["illustrationId"]=forced
        return try decoder.decode(Resource.self,from:JSONSerialization.data(withJSONObject:raw))
    }
    for (title,want) in [("Jak skutecznie negocjować wynagrodzenie?","kariera-negocjacje"),("Jak prowadzić rozmowę sprzedażową?","kariera-headset"),("Jak mówić pewniejszym głosem?","kariera-mikrofon"),("Jak planować swój dzień?","kariera-notatnik"),("Jak poprawić jakość snu?","forma-sen"),("Jak zwiększyć kaloryczność posiłków?","forma-ryz"),("Jak rozpocząć trening siłowy?","forma-hantel"),("Jak układać włosy za pomocą pomady?","wyglad-pomada"),("Jak dobrać okulary do kształtu twarzy?","wyglad-okulary"),("Jak nosić mokasyny?","styl-mokasyn")]{
        let got=r.assign([try card(title,"bad")])["test"]
        precondition(got==want,title)
    }
    precondition(IllustrationResolver(items+[items[0]]).byID[items[0].id]==nil)
    let equal=try (0..<10).map{i in
        try decoder.decode(Drawing.self,from:JSONSerialization.data(withJSONObject:["id":"demo-\(i)","category":"demo","file":"a.png","tags":["test"]]))
    }
    let feed=try (0..<30).map{i in
        try decoder.decode(Resource.self,from:JSONSerialization.data(withJSONObject:["id":"test-\(i)","title":"Test"]))
    }
    let order=IllustrationResolver(equal).assign(feed)
    let ids=feed.compactMap{order[$0.id]}
    precondition(ids.count==30 && (0...21).allSatisfy{Set(ids[$0...($0+8)]).count==9})
    let sample=try card("Niepowiązany temat","forma-sen")
    precondition(r.assign([sample])["test"]=="forma-sen")
    precondition(IllustrationResolver(items.filter{$0.id != "forma-sen"}).assign([sample]).isEmpty)
 }
}
