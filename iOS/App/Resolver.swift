import Foundation
struct Drawing:Codable,Identifiable {
    let id,category,file:String
    let cell:Int?
    let retina2:String?
    let tags:[String]
    let synonyms:[String]?
    let general:Bool?
    var valid:Bool {
        !category.isEmpty && id.hasPrefix(category+"-") && id.count>category.count+1 &&
        !tags.isEmpty && tags.allSatisfy{!words($0).isEmpty} &&
        [file,retina2].compactMap{$0}.allSatisfy{!$0.hasPrefix("/") && !$0.contains("..") && !$0.contains("\\")} &&
        (retina2?.hasSuffix("@2x.png") ?? true) &&
        (cell.map{(0..<64).contains($0) && file.hasSuffix(".jpg")} ?? file.hasSuffix(".png"))
    }
}
private func words(_ s:String)->Set<String>{
    Set(s.lowercased().folding(options:.diacriticInsensitive,locale:Locale(identifier:"pl_PL")).replacingOccurrences(of:"ł",with:"l").split{!$0.isLetter && !$0.isNumber}.map(String.init))
}
struct IllustrationResolver {
    let items:[Drawing]
    let byID:[String:Drawing]
    private let terms:[(Drawing,Set<String>,Set<String>)]
    init(_ input:[Drawing]){
        let counts=Dictionary(grouping:input,by:{$0.id})
        items=input.filter{$0.valid && counts[$0.id]?.count==1}
        byID=Dictionary(uniqueKeysWithValues:items.map{($0.id,$0)})
        terms=items.map{($0,words($0.tags.joined(separator:" ")),words(($0.synonyms ?? []).joined(separator:" ")))}
    }
    func choices(category:String)->[Drawing]{items.filter{$0.category==category}}
    func assign(_ cards:[Resource],saved:[String:String]=[:])->[String:String]{
        var output=[String:String](),history=[String](),uses=[String:Int]()
        let areas=["face":"wyglad","style":"styl","sales":"kariera","body":"forma","hard":"wyglad","social":"relacje","dating":"relacje"]
        for card in cards {
            let category=card.category ?? areas[card.area ?? ""] ?? card.area
            if card.layout=="text" {continue}
            func matches(_ id:String)->Bool {
                guard let item=byID[id] else{return false}
                return category==nil || category==item.category
            }
            let primary=words(([card.label,card.subcategory ?? ""]+(card.tags ?? [])).joined(separator:" "))
            let secondary=words(card.summary ?? "")
            let body=words(card.body ?? "")
            var best=0,candidates=[String]()
            if let id=card.illustrationId,matches(id) {candidates=[id]}
            else if let id=saved[card.id],matches(id) {candidates=[id]}
            else if card.area != "hard" || card.category != nil {
                for (item,direct,related) in terms {
                    let same=category==item.category
                    guard same || category==nil else{continue}
                    let a=direct.intersection(primary).count
                    let b=related.intersection(primary).count
                    let c=direct.intersection(secondary).count
                    let d=direct.intersection(body).count
                    var score=0
                    if a>0 {score=500+min(10,a)*10}
                    else if b>0 {score=400+b}
                    else if same && c>0 && d>0 {score=300+c}
                    else if same && d>=2 {score=200+d}
                    else if same && item.general==true {score=100}
                    guard score>0 else{continue}
                    if same {score+=2}
                    if score>best {best=score;candidates=[]}
                    if score==best {candidates.append(item.id)}
                }
            }
            let recent=history.suffix(8)
            func rank(_ id:String)->(Int,Int,String){
                (history.last==id ? 2 : recent.contains(id) ? 1:0,uses[id,default:0],id)
            }
            if let id=candidates.min(by:{rank($0)<rank($1)}) {
                history.append(id);uses[id,default:0]+=1;output[card.id]=id
            }
        }
        return output
    }
}
