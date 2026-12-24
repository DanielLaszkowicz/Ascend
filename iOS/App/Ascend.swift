import SwiftUI
import WidgetKit
import UniformTypeIdentifiers

@main
struct AscendApp: App {
    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-IllustrationGallery") {
                NavigationStack{IllustrationGallery()}.preferredColorScheme(.dark).tint(.orange)
            } else {Root().preferredColorScheme(.dark).tint(.orange)}
            #else
            Root().preferredColorScheme(.dark).tint(.orange)
            #endif
        }
    }
}
@MainActor final class Player:ObservableObject {
    @Published var data=ProgressData()
    @Published var issue:String?
    #if DEBUG
    @Published var tab=ProcessInfo.processInfo.arguments.contains("-DiscoverPreview") ? 3:0
    #else
    @Published var tab=0
    #endif
    @Published var path=[Int]()
    func change(_ work:(inout ProgressData)throws->Void = {_ in}, notify:Bool=true){
        do {
            data=try Disk.run(work)
            if Atlas.live.topics.isEmpty {issue="Brakuje bazy tematów."}
            if notify {WidgetCenter.shared.reloadAllTimelines()}
        }catch{issue="Nie udało się odczytać danych. Odblokuj telefon i sprawdź format importu."}
    }
    func show(_ id:Int){
        tab=1
        path=[id]
    }
}
let sections=[("face","Facecard"),("body","Sylwetka"),("style","Styl"),("hard","Hardmaxxing"),("social","Social media"),("dating","Dating"),("sales","Sales")]
struct Root:View {
    @StateObject private var player=Player()
    @Environment(\.scenePhase) var phase
    var body:some View {
        TabView(selection:$player.tab){
            NavigationStack{TodayScreen()}.tag(0).tabItem{Label("Dzisiaj",systemImage:"house")}
            NavigationStack{Discover()}.tag(3).tabItem{Label("Odkrywaj",systemImage:"safari")}
            NavigationStack(path:$player.path){
                Summit().navigationDestination(for:Int.self){ id in
                    if let topic=Atlas.live.topic(id){TopicScreen(topic:topic)}
                }
            }.tag(1).tabItem{Label("Ascend",systemImage:"mountain.2")}
            NavigationStack{HealthHub()}.tag(4).tabItem{Label("Zdrowie",systemImage:"heart.text.square")}
            NavigationStack{Options()}.tag(2).tabItem{Label("Profil",systemImage:"person.circle")}
        }.environmentObject(player)
        .onAppear{player.change(notify:false)}
        .onChange(of:phase){_,new in if new == .active {player.change(notify:false)}}
        .onReceive(NotificationCenter.default.publisher(for:.NSCalendarDayChanged)){_ in player.change()}
        .onOpenURL{url in
            guard url.scheme=="ascend" else{return}
            player.change(notify:false)
            if url.host=="topic",let id=Int(url.lastPathComponent),Atlas.live.topic(id) != nil {player.show(id)}
            else{player.tab=0}
        }
        .alert("Danny Ascending",isPresented:Binding(get:{player.issue != nil},set:{if !$0{player.issue=nil}})){
            Button("OK"){player.issue=nil}
        }message:{Text(player.issue ?? "")}
    }
}
private let shades:[Color] = [Color(red:1,green:0.66,blue:0.38),Color(red:0.55,green:0.84,blue:0.78),Color(red:0.75,green:0.7,blue:1),Color(red:1,green:0.63,blue:0.65)]
extension Resource {
    var kind:String { id.hasPrefix("essay-") ? "Warsztat" : id.hasPrefix("field-") ? "Z forum" : id.hasPrefix("clinic-") ? "Zdrowie" : "Praktyka" }
    var number:Int { Atlas.live.cards.firstIndex{$0.id==id} ?? 0 }
    var shade:Color { shades[number%4] }
}
struct Artwork:View {
    let index:Int
    var body:some View {
        let rects:[CGRect]=[.init(x:490,y:1,width:480,height:225),.init(x:490,y:230,width:480,height:418),.init(x:8,y:14,width:187,height:186),.init(x:199,y:14,width:188,height:186),.init(x:7,y:206,width:188,height:175),.init(x:199,y:206,width:189,height:155),.init(x:756,y:18,width:150,height:150)]
        let r=rects[index]
        let big=index<2 || index==6
        GeometryReader { g in
            let scale=max(g.size.width/r.width,g.size.height/r.height)
            Image(big ? "Art":"GridArt").resizable()
                .frame(width:(big ? 972:398)*scale,height:(big ? 660:387)*scale)
                .offset(x:g.size.width/2-r.midX*scale,y:g.size.height/2-r.midY*scale)
        }.clipped().accessibilityHidden(true)
    }
}
extension Resource {
    var art:Int {
        if id.contains("photo") || id.contains("distance"){return 1}
        switch area {
        case "sales":return 3
        case "dating","social":return 4
        case "body":return 5
        case "style":return 2
        default:return number%2+1
        }
    }
}
struct Cover:View {
    let card:Resource
    var body:some View {Artwork(index:card.art)}
}
private let heading=Font.system(.largeTitle,design:.rounded,weight:.heavy)

struct PageHeader<Actions:View>:View {
    let title:String
    var subtitle:String?=nil
    var magazine=false
    @ViewBuilder var actions:()->Actions
    var body:some View {
        HStack(spacing:8) {
            VStack(alignment:.leading,spacing:4){
                if let subtitle {Text(subtitle).font(.subheadline).foregroundStyle(.secondary)}
                Text(title).font(magazine ? .system(.largeTitle,weight:.bold):heading).lineLimit(2).minimumScaleFactor(0.8).accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength:0)
            actions().font(.title2).foregroundStyle(.white)
        }.frame(minHeight:48).padding(.horizontal,20).padding(.top,12)
    }
}
struct CategoryBar:View {
    let names:[String]
    @Binding var group:Int
    var body:some View {
        ScrollView(.horizontal,showsIndicators:false){
            HStack(spacing:24){
                ForEach(names.indices,id:\.self){i in
                    Button{group=i}label:{
                        Text(names[i]).font(.headline).foregroundStyle(group==i ? .white : Color.secondary)
                            .frame(minHeight:44).contentShape(Rectangle())
                            .overlay(alignment:.bottom){Capsule().fill(group==i ? Color.orange : .clear).frame(height:3)}
                    }.id(i).accessibilityAddTraits(group==i ? .isSelected : [])
                }
            }.padding(.horizontal,20)
        }.fixedSize(horizontal:false,vertical:true)
    }
}
extension View {
    func ascendPanel()->some View {
        padding(18).frame(maxWidth:.infinity,alignment:.leading)
            .background(Color(white:0.105),in:RoundedRectangle(cornerRadius:22))
    }
    func headerIcon()->some View {frame(width:44,height:44).contentShape(Rectangle())}
}

private func dailyCards(_ data:ProgressData)->[Resource] {
    let topics=data.tasks(.live,Date()).compactMap{Atlas.live.parent($0.id)}
    let ids=topics.compactMap{$0.cards.first}+topics.flatMap{$0.cards.dropFirst()}
    let all=Atlas.live.cards
    let list=ids.enumerated().filter{ids.firstIndex(of:$0.element)==$0.offset}.compactMap{pair in all.first{$0.id==pair.element}}
    return list+all.filter{!ids.contains($0.id)}
}
struct TodayScreen:View {
    @EnvironmentObject var player:Player
    @State var selection:Resource?
    var body:some View {
        let d=player.data
        let now=Date()
        let rows=d.tasks(.live,now)
        let done=rows.filter{d.done[$0.id] != nil}.count
        ScrollView {
            VStack(alignment:.leading,spacing:15) {
                PageHeader(title:"Cześć, Daniel",subtitle:now.formatted(Date.FormatStyle().weekday(.wide).day().month(.wide).locale(Locale(identifier:"pl_PL"))).capitalizedFirst) {
                    Button{player.tab=2}label:{
                        Artwork(index:6).frame(width:60,height:60).clipShape(Circle()).saturation(0)
                        .padding(3).overlay(Circle().stroke(.white.opacity(0.2),lineWidth:3))
                        .overlay(Circle().trim(from:0,to:CGFloat(d.xp%100)/100).stroke(.orange,lineWidth:3).rotationEffect(.degrees(-90)))
                    }.accessibilityLabel("Profil")
                }.padding(.horizontal,-20)
                HStack(spacing:12) {
                    Text("Poziom \(d.xp/100+1)").bold()
                    ProgressView(value:Double(d.xp%100)/100).tint(.orange)
                    Text("\(d.xp) XP").monospacedDigit()
                    Label("\(Activity(d,at:now).streak)",systemImage:"flame.fill").foregroundStyle(.orange).bold()
                }.font(.subheadline)
                Button{player.tab=1;player.path=[]}label:{
                    ZStack(alignment:.leading){
                        Artwork(index:0)
                        LinearGradient(colors:[.black.opacity(0.45),.clear],startPoint:.leading,endPoint:.trailing)
                        VStack(alignment:.leading,spacing:8){
                            Text("Misja dnia").bold().foregroundStyle(.orange)
                            Text(d.week(now)==1 ? "Pierwsze\nwrażenie" : "Tydzień \(d.week(now))").font(.system(size:38,weight:.bold,design:.serif)).minimumScaleFactor(0.75)
                            Text("\(done) z \(rows.count) wykonano").font(.subheadline)
                        }.padding(.leading,19)
                    }.aspectRatio(2.06,contentMode:.fit).overlay(alignment:.topTrailing){Image(systemName:"arrow.up.right").font(.title2).padding(14)}.clipShape(RoundedRectangle(cornerRadius:23))
                }.buttonStyle(.plain)
                VStack(spacing:0){
                    ForEach(rows){item in
                        let checked=d.done[item.id] != nil
                        HStack(spacing:8){
                            Button{player.change{$0.mark(item.id,!checked,.live,Date())}}label:{
                                Image(systemName:checked ? "checkmark.circle.fill":"circle").font(.title2).foregroundStyle(checked ? Color.orange : Color.white).frame(width:40,height:56)
                            }.accessibilityLabel(checked ? "Cofnij wykonanie":"Zalicz krok").accessibilityIdentifier("mission-\(item.id)")
                            if let t=Atlas.live.parent(item.id){
                                Button{player.show(t.id)}label:{
                                    HStack{
                                        VStack(alignment:.leading,spacing:4){
                                            Text(item.title).font(.headline).strikethrough(checked)
                                            Text("\(t.title) · \(t.mins) min").font(.subheadline).foregroundStyle(.secondary)
                                        }.frame(maxWidth:.infinity,alignment:.leading)
                                        Image(systemName:"chevron.right").foregroundStyle(.secondary)
                                    }.contentShape(Rectangle())
                                }.buttonStyle(.plain)
                            }
                        }.padding(.vertical,4)
                        Divider().padding(.leading,48)
                    }
                }
                Button{player.tab=3}label:{HStack{Text("Dla Ciebie").font(.title2.bold());Spacer();Image(systemName:"arrow.right").font(.title2)}}.buttonStyle(.plain)
                ScrollView(.horizontal,showsIndicators:false){
                    HStack(alignment:.top,spacing:12){
                        ForEach(dailyCards(d).prefix(6)){c in
                            Button{selection=c}label:{
                                VStack(alignment:.leading,spacing:8){
                                    Cover(card:c).frame(height:113).clipShape(RoundedRectangle(cornerRadius:15))
                                    Text(c.label).font(.subheadline.bold()).multilineTextAlignment(.leading).lineLimit(2)
                                }.frame(width:185)
                            }.buttonStyle(.plain)
                        }
                    }
                }
                ActivityStrip(activity:Activity(d,at:now))
                ShareLink(item:"Ascend · \(d.xp) XP · Dziś \(done)/\(rows.count) kroków"){Label("Udostępnij wynik",systemImage:"square.and.arrow.up")}
            }.padding(.horizontal,20).padding(.bottom,65)
        }.toolbar(.hidden,for:.navigationBar).sheet(item:$selection){Reader(card:$0)}.sensoryFeedback(.success,trigger:d.xp){old,new in new>old}
    }
}
extension String {var capitalizedFirst:String {prefix(1).uppercased()+dropFirst()}}
extension Resource {
    var minutes:Int { max(1,Int(ceil(Double([summary,body,action,caution].compactMap{$0}.joined(separator:" ").split(whereSeparator:{$0.isWhitespace}).count)/185))) }
    var section:String {sections.first{$0.0==area}?.1 ?? kind}
}
struct EditorialBlock:View {
    let c:Resource
    var preview:String?=nil
    let read:()->Void
    @Environment(\.dynamicTypeSize) private var type
    @Environment(\.displayScale) private var scale
    @ScaledMetric(relativeTo:.headline) private var titleSize:CGFloat=20
    private var category:String {
        ["face":"Wygląd","hard":"Wygląd","style":"Styl","sales":"Kariera","dating":"Relacje","social":"Relacje","body":"Forma"][c.area ?? ""] ?? c.section
    }
    private var tint:Color {
        ["Wygląd":Color(red:0.76,green:0.68,blue:0.84),"Styl":Color(red:0.52,green:0.77,blue:0.69),"Kariera":Color(red:0.88,green:0.71,blue:0.44),"Forma":Color(red:0.58,green:0.75,blue:0.88),"Relacje":Color(red:0.89,green:0.63,blue:0.53)][category] ?? .secondary
    }
    var body:some View {
        let store=EditorialStore.shared
        let image=(preview ?? store.assignments[c.id]).flatMap{store.image($0,scale:scale)}
        let shape=RoundedRectangle(cornerRadius:18,style:.continuous)
        let feature=image != nil && c.layout=="featured"
        let vertical=type >= .xxLarge
        let size:CGFloat=feature ? 146:112
        let row=vertical ? AnyLayout(VStackLayout(alignment:.leading,spacing:12)):AnyLayout(HStackLayout(alignment:.center,spacing:12))
        Button(action:read){
            row {
                VStack(alignment:.leading,spacing:7){
                    Text(category.uppercased()+"  ·  "+String(c.minutes)+" min")
                        .font(.caption.weight(.medium)).tracking(1).foregroundStyle(tint)
                        .padding(.trailing,image==nil || vertical ? 32:0)
                    Text(c.blockTitle ?? c.label)
                        .font(.system(size:titleSize*(feature ? 1.2:1),weight:.semibold)).tracking(-0.35)
                    Text(c.teaser ?? c.summary ?? "").font(.subheadline).lineSpacing(2).foregroundStyle(Color(white:0.74))
                }.fixedSize(horizontal:false,vertical:true).frame(maxWidth:.infinity,alignment:.leading).layoutPriority(1)
                if let image {
                    EditorialIllustration(image:image,size:size)
                        .frame(width:size,height:size)
                }
            }.padding(.horizontal,16).padding(.vertical,17)
            .frame(maxWidth:.infinity,minHeight:image==nil ? 0:(feature ? 200:152),alignment:.leading)
            .background(Color(red:16/255,green:16/255,blue:18/255),in:shape).contentShape(shape)
        }.buttonStyle(.plain).multilineTextAlignment(.leading).foregroundStyle(.white)
        .overlay{shape.strokeBorder(.white.opacity(0.06),lineWidth:0.7).allowsHitTesting(false)}
        .accessibilityIdentifier("article-"+c.id)
        .overlay(alignment:.topTrailing){SaveCard(card:c).font(.body).tint(.white.opacity(0.76))}
    }
}
struct Discover:View {
    @EnvironmentObject var player:Player
    @State var group=0

    @State var selection:Resource?
    @State var library:Int?
    private var feed:[Resource] {
        let cards=Atlas.live.cards
        #if DEBUG
        if let n=ProcessInfo.processInfo.environment["ASCEND_PREVIEW"].flatMap(Int.init),cards.indices.contains(n) {
            return Array(cards[n...])+Array(cards[..<n])
        }
        #endif
        return cards
    }
    let names=["Dla Ciebie","Wygląd","Styl","Kariera","Relacje","Forma"]
    let buckets=[[],["face","hard"],["style"],["sales"],["dating","social"],["body"]]
    var body:some View {
        let cards=feed.filter{group==0 || buckets[group].contains($0.area ?? "")}
        VStack(spacing:10) {
            PageHeader(title:"Odkrywaj",magazine:true){
                Button{library=0}label:{Image(systemName:"magnifyingglass").headerIcon()}.accessibilityLabel("Szukaj")
                Button{library=1}label:{Image(systemName:"bookmark").headerIcon()}.accessibilityLabel("Zakładki")
            }
            ScrollViewReader { proxy in
                CategoryBar(names:names,group:$group)
                    .onChange(of:group){_,next in
                        proxy.scrollTo(next,anchor:.center)
                    }
            }
            if cards.isEmpty {ContentUnavailableView("Brak artykułów",systemImage:"rectangle.stack")}
            else {
                ScrollView {
                    LazyVStack(spacing:11){
                        ForEach(cards){card in
                            EditorialBlock(c:card){selection=card}
                        }
                    }.padding(.horizontal,17).padding(.top,3).padding(.bottom,44)
                }.id(group).scrollIndicators(.hidden)
                .mask(alignment:.bottom){
                    VStack(spacing:0){
                        Color.white
                        LinearGradient(colors:[.white,.clear],startPoint:.top,endPoint:.bottom).frame(height:18)
                    }
                }
            }
        }.background(Color.black.ignoresSafeArea()).toolbarBackground(.visible,for:.tabBar).toolbar(.hidden,for:.navigationBar)
        .sheet(item:$selection){Reader(card:$0)}
        .sheet(isPresented:Binding(get:{library != nil},set:{if !$0{library=nil}})){
            NavigationStack{Shelf(filter:library==1 ? 1:0).toolbar{ToolbarItem(placement:.cancellationAction){Button("Zamknij"){library=nil}}}}
        }
    }
}
struct Summit:View {
    @EnvironmentObject var player:Player
    @State var chosen:Int?
    @State var full=false
    var body:some View {
        let data=player.data
        let topics=data.tasks(.live,Date()).compactMap{Atlas.live.parent($0.id)}
        let active=topics.first{$0.id==chosen} ?? topics.first{!data.completed($0)} ?? topics.first
        VStack(alignment:.leading,spacing:8) {
            PageHeader(title:"Mapa rozwoju"){
                Button{full=true}label:{Image(systemName:"square.3.layers.3d").headerIcon()}.accessibilityLabel("Wszystkie tematy")
            }
            Button{full=true}label:{HStack{Text(data.week(Date())==1 ? "Pierwsze wrażenie" : "Tydzień \(data.week(Date()))");Image(systemName:"chevron.down")}.font(.headline).foregroundStyle(.white)}.padding(.horizontal,20)
            GeometryReader{g in
                let w=g.size.width,h=g.size.height
                ZStack {
                    Image("Peaks").resizable().scaledToFill().frame(width:w,height:h).clipped().mask(LinearGradient(stops:[.init(color:.clear,location:0),.init(color:.black,location:0.09),.init(color:.black,location:0.85),.init(color:.clear,location:1)],startPoint:.top,endPoint:.bottom))
                    ForEach(Array(topics.enumerated()),id:\.element.id){i,t in
                        let x=w*CGFloat(i+1)/CGFloat(topics.count+1)+(topics.count==3 ? CGFloat(i-1)*w*0.066:0)
                        Path{p in
                            p.move(to:CGPoint(x:w/2,y:h*0.30))
                            p.addCurve(to:CGPoint(x:x,y:h*0.56),control1:CGPoint(x:w/2,y:h*0.44),control2:CGPoint(x:x,y:h*0.40))
                            p.addCurve(to:CGPoint(x:w/2,y:h*0.84),control1:CGPoint(x:x,y:h*0.73),control2:CGPoint(x:w/2,y:h*0.68))
                        }.stroke(Color(red:1,green:0.79,blue:0.4),lineWidth:1.6)
                        Button{chosen=t.id}label:{
                            node(t.area=="sales" ? "mic" : t.area=="style" ? "hanger" : t.area=="face" ? "camera" : "diamond",sections.first{$0.0==t.area}?.1 ?? t.area,active?.id==t.id)
                        }.position(x:x,y:h*0.56).accessibilityIdentifier("focus-\(t.id)")
                    }
                    Button{full=true}label:{node("square.3.layers.3d","Drzewo",false)}.position(x:w/2,y:h*0.30)
                    Button{player.tab=0}label:{node("checkmark","\(topics.filter{data.completed($0)}.count)/\(topics.count) tematów",false)}.position(x:w/2,y:h*0.84)
                }.frame(width:w,height:h)
            }
            if let t=active {
                Button{player.show(t.id)}label:{
                    HStack {
                        VStack(alignment:.leading,spacing:5){
                            Text(t.title).font(.system(.title,design:.serif,weight:.bold))
                            Text(t.steps.first{data.done[$0.id]==nil}?.title ?? "Ukończono").font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName:"arrow.right").font(.title2).foregroundStyle(.black).frame(width:46,height:46).background(.orange,in:Circle())
                    }.ascendPanel()
                }.buttonStyle(.plain).padding(.horizontal,20).accessibilityIdentifier("star-\(t.id)")
            }
        }.padding(.bottom,12).toolbar(.hidden,for:.navigationBar)
        .navigationDestination(isPresented:$full){World().toolbar(.visible,for:.navigationBar)}
    }
    func node(_ icon:String,_ title:String,_ lit:Bool)->some View {
        VStack(spacing:6){Image(systemName:icon).font(.title2).foregroundStyle(lit ? Color.orange : .white);Text(title).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.65)}
            .foregroundStyle(.white).frame(width:88,height:88).background(Color(white:0.045),in:Circle())
            .overlay(Circle().stroke(lit ? Color.orange : .gray,lineWidth:2)).shadow(color:lit ? .orange:.black,radius:lit ? 13:4)
    }
}
struct SaveCard:View {
    let card:Resource
    @AppStorage("bookmarks") var saved=""
    var body:some View {
        let on=saved.split(separator:"|").contains(Substring(card.id))
        Button {
            var ids=saved.split(separator:"|").map(String.init)
            if on {ids.removeAll{$0==card.id}} else {ids.insert(card.id,at:0)}
            saved=ids.joined(separator:"|")
        } label:{Image(systemName:on ? "bookmark.fill":"bookmark").frame(width:44,height:44)}
        .accessibilityLabel(on ? "Usuń z zapisanych":"Zapisz")
        .sensoryFeedback(.selection,trigger:on)
    }
}
struct Reader:View {
    let card:Resource
    @Environment(\.dismiss) var dismiss
    var body:some View {
        NavigationStack {
            ScrollView {
                VStack(alignment:.leading,spacing:20) {
                    Text(card.label).font(.system(.largeTitle,design:.serif,weight:.bold))
                    Text("\(card.section) · \(card.minutes) min czytania").font(.subheadline).foregroundStyle(.secondary)
                    if let s=card.summary {Text(s).font(.title3.weight(.medium)).foregroundStyle(card.shade)}
                    ForEach(Array((card.body ?? "").components(separatedBy:"\n\n").enumerated()),id:\.offset){_,s in
                        if s.hasPrefix("## "){Text(String(s.dropFirst(3))).font(.title2.bold())}
                        else {Text(s).font(.title3).lineSpacing(6).textSelection(.enabled)}
                    }
                    ForEach([card.why,card.test,card.action,card.caution].compactMap{$0},id:\.self){s in
                        Text(s).font(.body).lineSpacing(5).ascendPanel()
                    }
                    Divider()
                    DisclosureGroup("Źródła i kontekst"){
                        ForEach(Atlas.live.sources.filter{card.sources?.contains($0.id)==true}) { src in
                            if let url=src.url.flatMap({URL(string:$0)}) {Link(src.label,destination:url).padding(.vertical,8)}
                        }
                    }
                }.padding(20)
            }.background(.black).navigationTitle(card.kind).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement:.cancellationAction){Button("Zamknij",systemImage:"xmark"){dismiss()}}
                ToolbarItem(placement:.primaryAction){SaveCard(card:card)}
            }
        }.presentationDragIndicator(.visible)
    }
}
struct SearchLine:View {
    @Binding var text:String
    let hint:String
    var body:some View {
        HStack {
            Image(systemName:"magnifyingglass").foregroundStyle(.secondary)
            TextField(hint,text:$text).submitLabel(.search)
            if !text.isEmpty {
                Button{text=""}label:{Image(systemName:"xmark.circle.fill").headerIcon()}.accessibilityLabel("Wyczyść")
            }
        }.padding(.horizontal,16).frame(minHeight:46).background(Color(white:0.105),in:Capsule()).padding(.horizontal,20)
    }
}
struct ReadingRow:View {
    let card:Resource
    var body:some View {
        VStack(alignment:.leading,spacing:7){
            Text("\(card.section)  ·  \(card.minutes) min").font(.caption.bold()).foregroundStyle(card.shade)
            Text(card.label).font(.system(.title3,design:.serif,weight:.bold)).multilineTextAlignment(.leading)
        }.frame(maxWidth:.infinity,alignment:.leading).contentShape(Rectangle())
    }
}
struct Shelf:View {
    @State var query=""
    @State var filter=0
    @AppStorage("bookmarks") var saved=""
    @State var selection:Resource?
    var body:some View {
        let ids=saved.split(separator:"|").map(String.init)
        let cards=Atlas.live.cards.filter{(filter==0 || ids.contains($0.id)) && (query.isEmpty || ($0.label+" "+($0.blockTitle ?? "")+" "+($0.body ?? "")).localizedCaseInsensitiveContains(query))}
        VStack(spacing:12) {
            CategoryBar(names:["Wszystkie","Zapisane · \(ids.count)"],group:$filter)
            SearchLine(text:$query,hint:"Szukaj w bibliotece")
            if cards.isEmpty {
                ContentUnavailableView("Brak artykułów",systemImage:"bookmark",description:Text(query.isEmpty ? "Stuknij zakładkę przy tekście, do którego chcesz wrócić." : "Spróbuj innego hasła."))
            } else {
                ScrollView {
                    LazyVStack(spacing:12) {
                        ForEach(cards){c in
                            EditorialBlock(c:c){selection=c}
                        }
                    }.padding(.horizontal,17).padding(.bottom,32)
                }.id(filter).scrollDismissesKeyboard(.immediately)
            }
        }.background(.black).navigationTitle("Biblioteka").navigationBarTitleDisplayMode(.inline)
        .sheet(item:$selection){Reader(card:$0)}
    }
}
private struct StarPositions: PreferenceKey {
    static var defaultValue: [Int:Anchor<CGRect>] { [:] }
    static func reduce(value: inout [Int:Anchor<CGRect>], nextValue: () -> [Int:Anchor<CGRect>]) {
        value.merge(nextValue(),uniquingKeysWith: { _,new in new })
    }
}
private struct Star: View {
    let topic: Topic
    let data: ProgressData
    var body: some View {
        let complete = data.completed(topic)
        let ready = data.ready(topic,.live)
        let tracked = data.target == topic.id
        let color:Color = complete || ready ? .orange : .gray
        let count = topic.steps.filter{data.done[$0.id] != nil}.count
        let status = complete ? "Ukończono" : ready ? "Dostępne" : "Zablokowane"
        NavigationLink(value:topic.id) {
            VStack(spacing:7) {
                ZStack {
                    Circle().fill(Color(white:0.065))
                    Circle().stroke(color.opacity(0.45),lineWidth:1)
                    Circle().trim(from:0,to:CGFloat(count)/3)
                        .stroke(color,style:StrokeStyle(lineWidth:3,lineCap:.round)).rotationEffect(.degrees(-90))
                    RoundedRectangle(cornerRadius:5).stroke(color.opacity(0.7)).frame(width:36,height:36).rotationEffect(.degrees(45))
                    Image(systemName:complete ? "checkmark" : ready ? "diamond.fill" : "lock.fill")
                        .foregroundStyle(color)
                }.frame(width:62,height:62)
                    .shadow(color:color.opacity(ready ? 0.4 : 0),radius:10)
                    .overlay(alignment:.topTrailing) {
                        if tracked {Image(systemName:"flag.fill").foregroundStyle(.orange).background(.black,in:Circle())}
                    }

                Text(topic.title).font(.subheadline.bold()).multilineTextAlignment(.center)
                    .fixedSize(horizontal:false,vertical:true)
                    .foregroundStyle(ready ? Color.white : Color(white:0.75))
                    .padding(3).background(.black.opacity(0.82),in:RoundedRectangle(cornerRadius:6))
                Text("T\(topic.week)  ·  \(count)/3").font(.caption2.monospacedDigit()).foregroundStyle(color)
            }.frame(maxWidth:.infinity)
            .anchorPreference(key:StarPositions.self,value:.bounds){[topic.id:$0]}
        }.buttonStyle(.plain)
        .accessibilityIdentifier("star-\(topic.id)")
        .accessibilityLabel(topic.title + (tracked ? ", śledzony cel" : ""))
        .accessibilityValue("\(status), \(count) z 3, tydzień \(topic.week)")
    }
}
private struct StarMap: View {
    let tiers:[[Topic]]
    let data:ProgressData
    @Environment(\.dynamicTypeSize) var size
    var body:some View {
        VStack(spacing:42) {
            ForEach(tiers.indices,id:\.self) { i in
                let layout = size.isAccessibilitySize ? AnyLayout(VStackLayout(spacing:24)) : AnyLayout(HStackLayout(alignment:.top,spacing:8))
                layout {
                    ForEach(tiers[i]) { topic in Star(topic:topic,data:data) }
                }
            }
        }
        .backgroundPreferenceValue(StarPositions.self) { points in
            GeometryReader { geo in
                Canvas { context,_ in
                    for topic in tiers.joined() {
                        guard let dest = points[topic.id] else {continue}
                        let end = CGPoint(x:geo[dest].midX,y:geo[dest].minY)
                        for id in topic.requires {
                            guard let src = points[id],let previous=Atlas.live.topic(id) else {continue}
                            let start=CGPoint(x:geo[src].midX,y:geo[src].maxY+4)
                            let mid=(start.y+end.y)/2
                            var line=Path()
                            line.move(to:start)
                            if end.y-start.y > 175 {
                                let side:CGFloat = start.x < geo.size.width/2 ? 0 : geo.size.width
                                line.addCurve(to:CGPoint(x:side,y:mid),control1:CGPoint(x:start.x,y:start.y+20),control2:CGPoint(x:side,y:start.y+10))
                                line.addCurve(to:end,control1:CGPoint(x:side,y:end.y-10),control2:CGPoint(x:end.x,y:end.y-20))
                            } else {
                                line.addCurve(to:end,control1:CGPoint(x:start.x,y:mid),control2:CGPoint(x:end.x,y:mid))
                            }
                            let lit=data.completed(previous)
                            context.stroke(line,with:.color(lit ? .orange : .white.opacity(0.27)),style:StrokeStyle(lineWidth:lit ? 2 : 1,dash:lit ? [] : [4,5]))
                        }
                    }
                }.accessibilityHidden(true)
            }
        }
    }
}
struct World:View {
    @EnvironmentObject var player:Player
    @State private var index=0
    private var key:String {sections[index].0}
    @State private var search=""
    var body:some View {
        let data=player.data
        let tiers=Atlas.live.tiers(in:key)
        let results=Atlas.live.topics.filter{$0.title.localizedCaseInsensitiveContains(search)}
        VStack(spacing:12) {
            if search.isEmpty {CategoryBar(names:sections.map{$0.1},group:$index)}
            SearchLine(text:$search,hint:"Szukaj we wszystkich tematach")
            if search.isEmpty {
                ScrollView {
                    VStack(spacing:26) {
                        if let next=data.focus(.live,Date()) {
                            NavigationLink(value:next.id) {
                                HStack {
                                    Image(systemName:"scope")
                                    VStack(alignment:.leading,spacing:4) {
                                        Text("NASTĘPNY KROK").font(.caption2.bold()).tracking(1)
                                        Text(next.title).font(.headline).foregroundStyle(.white)
                                    }
                                    Spacer()
                                    Image(systemName:"chevron.right")
                                }.ascendPanel()
                            }
                        }
                        StarMap(tiers:tiers,data:data)
                    }.padding(.horizontal,20).padding(.vertical,8)
                }.id(key)
                .background {
                    GeometryReader { g in
                        Image("Peaks").resizable().scaledToFill().frame(width:g.size.width,height:g.size.height)
                            .clipped().opacity(0.23).accessibilityHidden(true)
                    }
                }
            } else if results.isEmpty {
                ContentUnavailableView.search(text:search)
            } else {
                ScrollView {
                    LazyVStack(spacing:12){
                        ForEach(results){topic in TopicLink(topic:topic)}
                    }.padding(.horizontal,20)
                }.scrollDismissesKeyboard(.immediately)
            }
        }.background(.black).navigationTitle("Drzewo rozwoju").navigationBarTitleDisplayMode(.inline)
    }
}
struct TopicLink:View {
    let topic:Topic
    var body:some View{
        NavigationLink(value:topic.id){
            HStack{
                Text(topic.title).font(.headline).multilineTextAlignment(.leading).foregroundStyle(.white)
                Spacer()
                Image(systemName:"arrow.right")
            }.ascendPanel()
        }
    }
}
struct TopicScreen:View{
    let topic:Topic
    @EnvironmentObject var player:Player
    @State private var selection:Resource?
    var body:some View{
        let d=player.data
        let count=topic.steps.filter{d.done[$0.id] != nil}.count
        let children=Atlas.live.topics.filter{$0.requires.contains(topic.id)}
        ScrollView{
            VStack(alignment:.leading,spacing:16){
                VStack(alignment:.leading,spacing:12){
                    Text(sections.first{$0.0==topic.area}?.1 ?? topic.area).font(.headline).foregroundStyle(.orange)
                    Text(topic.title).font(.system(.largeTitle,design:.serif,weight:.bold))
                    ProgressView(value:Double(count),total:Double(max(1,topic.steps.count)))
                    Text("Ukończono \(count) z \(topic.steps.count)  ·  \(topic.mins) min").font(.subheadline).foregroundStyle(.secondary)
                    if !d.completed(topic){
                        Button(d.target==topic.id ? "Przestań śledzić":"Śledź misję"){
                            player.change{$0.target = d.target==topic.id ? nil : topic.id}
                        }.buttonStyle(.bordered).buttonBorderShape(.capsule)
                    }
                }.ascendPanel()
                if !d.ready(topic,.live){
                    Text("Wymagania").font(.title2.bold())
                    ForEach(topic.requires,id:\.self){id in
                        if let previous=Atlas.live.topic(id), !d.completed(previous){TopicLink(topic:previous)}
                    }
                }
                Text("Zadania").font(.title2.bold())
                ForEach(topic.steps){item in
                    let done=d.done[item.id] != nil
                    let available=d.ready(topic,.live) && topic.steps.first(where:{d.done[$0.id]==nil})?.id==item.id
                    VStack(alignment:.leading,spacing:10){
                        Label(item.title,systemImage:done ? "checkmark.circle.fill":available ? "circle":"lock")
                            .font(.headline).foregroundStyle(done || available ? Color.orange : .secondary)
                        Text(item.body).lineSpacing(3)
                        if done || available {
                            Button(done ? "Cofnij wykonanie":"Zalicz  +10 XP"){
                                player.change{$0.mark(item.id,!done,.live,Date())}
                            }.buttonStyle(.bordered).buttonBorderShape(.capsule)
                        }
                    }.ascendPanel()
                }
                if !topic.cards.isEmpty || !topic.products.isEmpty {
                    Text("Wiedza i produkty").font(.title2.bold())
                    ForEach(Atlas.live.cards.filter{topic.cards.contains($0.id)}){card in
                        Button{selection=card}label:{
                            HStack{ReadingRow(card:card);Image(systemName:"arrow.up.right").foregroundStyle(.orange)}.ascendPanel()
                        }.buttonStyle(.plain)
                    }
                    ForEach(Atlas.live.products.filter{topic.products.contains($0.id)}){r in
                        DisclosureGroup(r.label){
                            VStack(alignment:.leading,spacing:12){
                                Text([r.summary,r.body,r.action,r.caution,r.why,r.test].compactMap{$0}.joined(separator:"\n\n")).lineSpacing(4)
                                if let url=r.url.flatMap({URL(string:$0)}){Link("Zobacz produkt",destination:url)}
                                ForEach(Atlas.live.sources.filter{r.sources?.contains($0.id)==true}){source in
                                    if let url=source.url.flatMap({URL(string:$0)}){Link(source.label,destination:url)}
                                }
                            }.padding(.top,12)
                        }.ascendPanel()
                    }
                }
                if !children.isEmpty {
                    Text("Kolejne tematy").font(.title2.bold())
                    ForEach(children){child in TopicLink(topic:child)}
                }
            }.padding(.horizontal,20).padding(.bottom,50)
        }.sheet(item:$selection){Reader(card:$0)}.toolbar(.visible,for:.navigationBar).navigationTitle("Tydzień \(topic.week)").navigationBarTitleDisplayMode(.inline)
    }
}
struct Options:View{
    @EnvironmentObject var player:Player
    @State private var importing=false
    var body:some View{
        let data=player.data
        ScrollView {
            VStack(alignment:.leading,spacing:20){
                PageHeader(title:"Profil"){
                    ShareLink(item:"Ascend · \(data.xp) XP"){Image(systemName:"square.and.arrow.up").headerIcon()}.accessibilityLabel("Udostępnij wynik")
                }.padding(.horizontal,-20)
                VStack(alignment:.leading,spacing:18){
                    HStack(spacing:16){
                        Artwork(index:6).frame(width:72,height:72).clipShape(Circle()).saturation(0)
                            .overlay(Circle().stroke(.orange,lineWidth:2)).accessibilityHidden(true)
                        VStack(alignment:.leading,spacing:5){
                            Text("Daniel").font(.system(.largeTitle,design:.serif,weight:.bold))
                            Text("Poziom \(data.xp/100+1)  ·  \(data.xp) XP").font(.headline).foregroundStyle(.orange)
                        }
                    }
                    ProgressView(value:Double(data.xp%100)/100).accessibilityLabel("Postęp poziomu")
                    ActivityStrip(activity:Activity(data,at:Date()))
                }.ascendPanel()
                Text("Widżety").font(.title2.bold())
                VStack(alignment:.leading,spacing:12){
                    NavigationLink { WidgetGallery().toolbar(.visible,for:.navigationBar) } label:{
                        Label("Podgląd widżetów",systemImage:"rectangle.grid.2x2").font(.headline).foregroundStyle(.orange)
                    }
                    Divider()
                    Text("Przytrzymaj ekran początkowy i wybierz Edytuj → Dodaj widżet → Ascend. Na ekranie blokady wybierz Dostosuj.")
                    Text("Duży plan pokazuje ostatnie 7 dni. Pierwszy krok dnia przedłuża serię. Na blokadzie możesz pokazać sam poziom.")
                }.font(.subheadline).foregroundStyle(.secondary).ascendPanel()
                Text("Przeniesienie postępu").font(.title2.bold())
                VStack(alignment:.leading,spacing:14){
                    Text("W profilu w wersji internetowej wybierz Eksport JSON. Import dopisze ukończone kroki planu. Zdjęcia, notatki i pozostałe dane zostaną w wersji internetowej.").font(.subheadline).foregroundStyle(.secondary)
                    Button{importing=true}label:{Label("Importuj postęp z JSON",systemImage:"square.and.arrow.down")}
                    Divider()
                    Link(destination:URL(string:"https://danny-ascend.vercel.app/")!){Label("Otwórz wersję internetową",systemImage:"arrow.up.right.square")}
                }.font(.headline).ascendPanel()
            }.padding(.horizontal,20).padding(.bottom,48)
        }.toolbar(.hidden,for:.navigationBar)
        .fileImporter(isPresented:$importing,allowedContentTypes:[.json]){ result in
            do{
                let url=try result.get()
                let granted=url.startAccessingSecurityScopedResource()
                defer{if granted{url.stopAccessingSecurityScopedResource()}}
                let bytes=try Data(contentsOf:url)
                player.change{try $0.loadWeb(bytes,.live)}
                if player.issue==nil{player.issue="Zaimportowano postęp."}
            }catch{player.issue="Nie udało się otworzyć pliku."}
        }
    }
}

struct WidgetGallery:View {
    @EnvironmentObject var player:Player
    private func sample(_ mode:Panel,_ family:WidgetFamily) -> some View {
        Dashboard(snap:Snapshot(date:Date(),progress:player.data),panel:mode,previewSize:family)
            .content.padding(16)
            .frame(maxWidth:.infinity,minHeight:family == .systemLarge ? 354 : 174)
            .background(LinearGradient(colors:[Color(white:0.17),Color(white:0.055)],startPoint:.topTrailing,endPoint:.bottomLeading),in:RoundedRectangle(cornerRadius:24))
            
            .allowsHitTesting(false)
    }
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16) {
                Text("Poziom i cel").font(.title2.bold())
                Text("Podgląd z Twoim postępem. Dodaj Ascend na ekranie początkowym, aby odhaczać zadania.").foregroundStyle(.secondary)
                HStack(spacing:14) {
                    sample(.rank,.systemSmall)
                    sample(.goal,.systemSmall)
                }
                Text("Plan dnia").font(.title2.bold())
                sample(.daily,.systemMedium)
                sample(.daily,.systemLarge)
            }.padding(.horizontal,20).padding(.bottom,60)
        }.navigationTitle("Widżety").navigationBarTitleDisplayMode(.inline)
    }
}
