import SwiftUI
import ImageIO

final class EditorialStore {
    static let shared=EditorialStore()
    let root:URL
    let resolver:IllustrationResolver
    let assignments:[String:String]
    private let cache=NSCache<NSString,UIImage>()
    private lazy var context=CIContext(options:[.cacheIntermediates:false])
    private var sheet:CGImage?
    private var sheetName=""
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
    func image(_ id:String)->UIImage?{
        if let hit=cache.object(forKey:id as NSString){return hit}
        guard let item=resolver.byID[id] else{return nil}
        let url=root.appendingPathComponent(item.file)
        let bitmap:CGImage?
        if let cell=item.cell {
            if sheetName != item.file {
                sheet=UIImage(contentsOfFile:url.path)?.cgImage
                sheetName=item.file
            }
            guard let sheet,sheet.width==1664,sheet.height==1664 else{return nil}
            bitmap=sheet.cropping(to:CGRect(x:cell%8*208,y:cell/8*208,width:208,height:208))
        }else{bitmap=UIImage(contentsOfFile:url.path)?.cgImage}
        guard let bitmap else{return nil}
        let scaled:CGImage
        if bitmap.width==208 {
            let input=CIImage(cgImage:bitmap).clampedToExtent()
            let output=input.applyingFilter("CILanczosScaleTransform",parameters:[kCIInputScaleKey:320.0/208.0,kCIInputAspectRatioKey:1.0])
            scaled=context.createCGImage(output,from:CGRect(x:0,y:0,width:320,height:320)) ?? bitmap
        } else {scaled=bitmap}
        let result=UIImage(cgImage:scaled)
        cache.setObject(result,forKey:id as NSString,cost:scaled.bytesPerRow*scaled.height)
        return result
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
                    Paper(c:c,color:c.shade,preview:item.id){sample=nil}
                }
            }.padding()
        }
    }
}
#endif
