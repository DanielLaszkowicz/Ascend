import Foundation
import ImageIO

@main struct Check {
 static func main() throws {
    let dir=URL(fileURLWithPath:"App/Editorial2A")
    let decoder=JSONDecoder()
    let items=try decoder.decode([Drawing].self,from:Data(contentsOf:dir.appendingPathComponent("manifest.json")))
    let r=IllustrationResolver(items)
    precondition(r.items.count==items.count,"Duplicate id or invalid metadata")
    let files=Set(items.flatMap{[$0.file,$0.retina2 ?? ""]})
    let disk=Set((FileManager.default.subpaths(atPath:dir.path) ?? []).filter{["png","jpg","jpeg"].contains(URL(fileURLWithPath:$0).pathExtension.lowercased())})
    precondition(files.count==items.count*2 && files==disk,"Missing or orphaned files: \(files.symmetricDifference(disk))")
    for f in files {
        let path=dir.appendingPathComponent(f)
        guard let src=CGImageSourceCreateWithURL(path as CFURL,nil),let img=CGImageSourceCreateImageAtIndex(src,0,nil) else {fatalError(f)}
        let expected=f.hasSuffix("@2x.png") ? 320:480
        precondition(img.width==expected && img.height==expected && [.first,.last,.premultipliedFirst,.premultipliedLast].contains(img.alphaInfo),"Invalid PNG \(f)")
        let ctx=CGContext(data:nil,width:64,height:64,bitsPerComponent:8,bytesPerRow:256,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.draw(img,in:CGRect(x:0,y:0,width:64,height:64))
        let px=ctx.data!.assumingMemoryBound(to:UInt8.self)
        let visible=(0..<4096).filter{px[$0*4+3]>64}
        precondition(visible.count>120 && visible.count<3600,"Bad transparency \(f)")
        if visible.contains(where:{min($0%64,63-$0%64,$0/64,63-$0/64)<2}){print("Inspect edges",f)}
    }
    let cards=try decoder.decode(Atlas.self,from:Data(contentsOf:URL(fileURLWithPath:"Shared/base.json"))).cards
    let start=Date()
    let plan=r.assign(cards)
    print("seconds",Date().timeIntervalSince(start),"items",items.count,"cards",cards.count,"assigned",plan.count)
    precondition(cards.count>=30 && r.assign(cards.reversed(),saved:plan)==plan)
    for c in cards {
        precondition((plan[c.id]==nil)==(c.layout=="text"),c.id)
        if let id=plan[c.id],let zone=c.area,["dating","social"].contains(zone){precondition(id.hasPrefix("relacje-"))}
    }
    precondition(zip(cards,cards.dropFirst()).allSatisfy{!($0.layout=="featured" && $1.layout=="featured")})
    for group in [["face","hard"],["style"],["sales"],["social","dating"],["body"]] {
        let filtered=cards.filter{group.contains($0.area ?? "")}
        precondition(zip(filtered,filtered.dropFirst()).allSatisfy{!($0.layout=="featured" && $1.layout=="featured")})
    }
    let oldSelection=Dictionary(uniqueKeysWithValues:cards.map{($0.id,"kariera-dialog")})
    for card in cards where ["dating","social"].contains(card.area ?? "") {
        let resolved=r.assign([card],saved:oldSelection)
        precondition(resolved[card.id] != "kariera-dialog")
    }
    print(Dictionary(grouping:cards,by:{$0.layout ?? "unknown"}).mapValues{$0.count})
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
