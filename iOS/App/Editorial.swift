import SwiftUI
import ImageIO

final class EditorialStore {
    static let shared=EditorialStore()
    let root:URL
    let resolver:IllustrationResolver
    let assignments:[String:String]
    private let cache=NSCache<NSString,UIImage>()
    init(){
        root=Bundle.main.bundleURL.appendingPathComponent("Editorial2A")
        let folder=root
        let data=try? Data(contentsOf:folder.appendingPathComponent("manifest.json"))
        let raw=data.flatMap{try? JSONDecoder().decode([Drawing].self,from:$0)} ?? []
        resolver=IllustrationResolver(raw.filter{$0.valid && FileManager.default.fileExists(atPath:folder.appendingPathComponent($0.file).path)})
        let key="ascend.editorial.2a"
        let old=UserDefaults.standard.dictionary(forKey:key) as? [String:String] ?? [:]
        assignments=resolver.assign(Atlas.live.cards,saved:old)
        if assignments != old {UserDefaults.standard.set(assignments,forKey:key)}
        cache.totalCostLimit=12*1024*1024
    }
    func image(_ id:String,scale:CGFloat=3)->UIImage?{
        guard let item=resolver.byID[id] else{return nil}
        let small=scale<=2 && item.retina2 != nil
        let file=small ? (item.retina2 ?? item.file) : item.file
        if let hit=cache.object(forKey:file as NSString){return hit}
        guard let src=CGImageSourceCreateWithURL(root.appendingPathComponent(file) as CFURL,nil),
              let cg=CGImageSourceCreateImageAtIndex(src,0,[kCGImageSourceShouldCacheImmediately:true] as CFDictionary) else{return nil}
        let image=UIImage(cgImage:cg,scale:small ? 2:3,orientation:.up)
        cache.setObject(image,forKey:file as NSString,cost:cg.bytesPerRow*cg.height)
        return image
    }
}
struct EditorialIllustration:View{
    let image:UIImage
    var size:CGFloat=104
    var body:some View {
        Image(uiImage:image).renderingMode(.original).resizable().interpolation(.high).scaledToFit()
            .frame(width:size,height:size).accessibilityHidden(true)
    }
}
#if DEBUG
struct IllustrationGallery:View {
    @State private var group=0
    @State private var query=""
    @State private var sample:Drawing?
    private let store=EditorialStore.shared
    var body:some View {
        let categories=["Wszystkie"]+Set(store.resolver.items.map{$0.category}).sorted()
        let visible=store.resolver.items.filter{item in
            (group==0 || item.category==categories[group]) && (query.isEmpty || ([item.id]+item.tags+(item.synonyms ?? [])).joined(separator:" ").localizedStandardContains(query))
        }
        VStack {
            CategoryBar(names:categories,group:$group)
            SearchLine(text:$query,hint:"Identyfikator lub tag")
            ScrollView {
                LazyVGrid(columns:[GridItem(.adaptive(minimum:150))]){
                    ForEach(visible){item in
                        Button{sample=item}label:{
                            VStack{
                                if let img=store.image(item.id){EditorialIllustration(image:img)}
                                Text(item.id).font(.caption).textSelection(.enabled)
                            }.frame(maxWidth:.infinity).padding(.vertical,8).background(Color(white:16/255))
                        }.buttonStyle(.plain)
                    }
                }
            }
        }.navigationTitle("Illustration Gallery").navigationBarTitleDisplayMode(.inline)
        .sheet(item:$sample){item in
            VStack{
                Text(item.id).textSelection(.enabled)
                ScrollView(.horizontal){
                    HStack(alignment:.bottom){
                        if let img=store.image(item.id){
                            ForEach([80,104,128],id:\.self){n in
                                VStack{EditorialIllustration(image:img,size:CGFloat(n));Text("\(n) pt")}
                            }
                        }
                    }
                }.background(Color(white:16/255))
                if let c=Atlas.live.cards.first(where:{store.assignments[$0.id]==item.id}) ?? Atlas.live.cards.first {
                    EditorialBlock(c:c,preview:item.id){sample=nil}
                }
            }.padding()
        }
    }
}
#endif
