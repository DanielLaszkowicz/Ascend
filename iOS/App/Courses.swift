import SwiftUI

extension Track {
    var ink: Color {
        switch id {
        case "hair": Color(red:0.83,green:0.72,blue:0.93)
        case "style": Color(red:0.57,green:0.82,blue:0.72)
        case "talk": Color(red:0.96,green:0.7,blue:0.65)
        case "lift": Color(red:0.6,green:0.8,blue:0.94)
        default: Color(red:0.98,green:0.76,blue:0.45)
        }
    }
}
struct Plate:View {
    let name:String
    var size:CGFloat
    var body:some View {
        if let image = UIImage(named:"Academy/"+name) ?? EditorialStore.shared.image(name) {
            EditorialIllustration(image:image,size:min(size,image.size.width*image.scale/3))
        }
    }
}
struct SaveLesson:View {
    @EnvironmentObject var school:Academy
    let course:Course
    var body:some View {
        let saved=school.journal.saved.contains(course.id)
        Button {
            if saved {school.journal.saved.remove(course.id)}
            else {school.journal.saved.insert(course.id)}
        } label:{
            Image(systemName:saved ? "bookmark.fill":"bookmark").font(.title3)
                .foregroundStyle(saved ? Color.orange:.white).headerIcon()
        }.accessibilityLabel(saved ? "Usuń z zapisanych":"Zapisz kurs").sensoryFeedback(.selection,trigger:saved)
    }
}
private struct PressStyle:ButtonStyle {
    @Environment(\.accessibilityReduceMotion) var reduced
    func makeBody(configuration:Configuration)->some View {
        configuration.label.foregroundStyle(Color.white)
            .opacity(configuration.isPressed ? 0.8:1)
            .scaleEffect(configuration.isPressed && !reduced ? 0.986:1)
            .animation(reduced ? nil:.easeOut(duration:0.16),value:configuration.isPressed)
    }
}
struct CourseTile:View {
    @EnvironmentObject var school:Academy
    @Environment(\.dynamicTypeSize) var type
    @ScaledMetric var title:CGFloat=23
    let c:Course
    var feature=false
    var resume=false
    var body:some View {
        let path=school.catalog.path(c)
        let ink=path?.ink ?? .orange
        let record=school.journal.records[c.id]
        let vertical=type >= .xxLarge
        let row=vertical ? AnyLayout(VStackLayout(alignment:.leading,spacing:10)):AnyLayout(HStackLayout(spacing:4))
        NavigationLink {
            CourseReader(c:c)
        } label:{
            VStack(alignment:.leading,spacing:10){
                Text((path?.category.uppercased() ?? "")+"  ·  \(c.minutes) min  ·  \(c.count) rozdz.")
                    .font(.caption.weight(.semibold)).tracking(0.7).foregroundStyle(ink).padding(.trailing,34)
                row {
                    VStack(alignment:.leading,spacing:9) {
                        Text(c.title).font(.system(size:title*(feature ? 1.16:1),weight:.semibold)).tracking(-0.45)
                        if resume,let r=record {
                            Text(path?.title ?? "").font(.subheadline)
                            let n=Int(r.location.chapter.split(separator:"-").last ?? "1") ?? 1
                            if c.headings.indices.contains(n-1) {
                                Text("\(n). "+c.headings[n-1]).font(.subheadline).foregroundStyle(Color(white:0.77))
                            }
                            Label(r.location.progress>=0.99 ? "Podsumowanie":"Kontynuuj · ok. \(max(1,Int(ceil(Double(c.minutes)*(1-r.location.progress))))) min",systemImage:"arrow.right").font(.caption.bold()).foregroundStyle(ink)
                        } else {
                            Text(c.goal).font(.callout).foregroundStyle(Color(white:0.76))
                            if c.deep {Text("Pogłębienie").font(.caption.bold()).foregroundStyle(ink)}
                        }
                    }.frame(maxWidth:.infinity,alignment:.leading).fixedSize(horizontal:false,vertical:true)
                    Plate(name:c.art,size:resume ? 110:feature ? 178:149).padding(.trailing,vertical ? 0:-10)
                }
                if let record {
                    HStack {
                        ProgressView(value:record.location.progress).tint(ink)
                        Text(record.finished == nil && !record.read ? record.location.progress.formatted(.percent.precision(.fractionLength(0))):record.status).font(.caption)
                    }
                }
            }.multilineTextAlignment(.leading).padding(19)
                .frame(maxWidth:.infinity,minHeight:resume ? 185:feature ? 266:221,alignment:.leading)
                .background(LinearGradient(colors:[Color(white:0.061),ink.opacity(0.09)],startPoint:.leading,endPoint:.bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius:22))
                .overlay(RoundedRectangle(cornerRadius:22).stroke(.white.opacity(0.18),lineWidth:0.8))
        }.buttonStyle(PressStyle()).accessibilityIdentifier("course-"+c.id)
        .contextMenu {
            Button("Więcej takich materiałów"){school.journal.votes[c.id]=1;school.journal.interests.insert(c.track)}
            Button("Mniej takich materiałów"){school.journal.votes[c.id] = -1;school.journal.interests.remove(c.track)}
            Button("Już to wiem"){school.journal.votes[c.id] = -2}
            Button("Nie interesuje mnie ten temat"){school.journal.votes[c.id] = -3}
        }.overlay(alignment:.topTrailing){SaveLesson(course:c).padding(6)}
    }
}
struct TrackLink:View {
    @EnvironmentObject var school:Academy
    let t:Track
    var body:some View {
        let list=school.catalog.list(t.id)
        NavigationLink {
            Curriculum(t:t)
        } label:{
            VStack(alignment:.leading,spacing:12){
                HStack{
                    VStack(alignment:.leading,spacing:7){
                        Text(t.category.uppercased()).font(.caption.bold()).tracking(1).foregroundStyle(t.ink)
                        Text(t.title).font(.title3.bold()).fixedSize(horizontal:false,vertical:true)
                        Text("Od podstaw · \(list.map(\.minutes).reduce(0,+)) min").font(.subheadline).foregroundStyle(.secondary)
                    }.frame(maxWidth:.infinity,alignment:.leading)
                    Plate(name:t.art,size:94)
                }
                ProgressView(value:Double(school.done(t)),total:Double(max(1,list.count))).tint(t.ink)
                Text("Ukończone kursy  \(school.done(t)) / \(list.count)").font(.caption)
            }.multilineTextAlignment(.leading).ascendPanel()
        }.buttonStyle(.plain).accessibilityIdentifier("path-"+t.id)
    }
}
struct Curriculum:View {
    @EnvironmentObject var school:Academy
    let t:Track
    var body:some View {
        let list=school.catalog.list(t.id)
        let current=school.journal.latest(list) ?? list.first{!school.journal.complete($0)}
        ScrollView{
            VStack(alignment:.leading,spacing:18){
                Plate(name:t.art,size:134)
                Text(t.title).font(.largeTitle.bold())
                Text(t.goal).font(.title3)
                Text(t.skills.joined(separator:" • ")).foregroundStyle(t.ink)
                Text("Od podstaw · \(list.map(\.minutes).reduce(0,+)) min czytania").foregroundStyle(.secondary)
                ProgressView(value:Double(school.done(t)),total:Double(max(1,list.count))){Text("Ukończone kursy  \(school.done(t)) / \(list.count)")}
                if let current {
                    NavigationLink(school.journal.records[current.id] == nil ? "Rozpocznij kurs":"Kontynuuj naukę"){CourseReader(c:current)}
                        .buttonStyle(.borderedProminent).foregroundStyle(.black).accessibilityIdentifier("start")
                }
                Text("Kolejność jest dowolna. Pierwsze lekcje wprowadzają pojęcia używane w dalszych ćwiczeniach.").font(.subheadline).foregroundStyle(.secondary)
                ForEach(Array(list.enumerated()),id:\.element.id){i,c in
                    Divider()
                    NavigationLink {
                        CourseReader(c:c)
                    } label:{
                        HStack(spacing:14){
                            Image(systemName:school.journal.complete(c) ? "checkmark.circle.fill":"\(i+1).circle").font(.title2)
                            VStack(alignment:.leading,spacing:5){
                                Text(c.title).font(.headline)
                                Text("\(c.minutes) min · "+(school.journal.records[c.id]?.status ?? c.level)).font(.caption)
                            }
                            Spacer()
                            Image(systemName:"chevron.right")
                        }.foregroundStyle(current==c ? t.ink:.white).multilineTextAlignment(.leading)
                    }
                }
            }.padding(22)
        }.navigationTitle(t.category).navigationBarTitleDisplayMode(.inline)
    }
}
struct Discover:View {
    @EnvironmentObject var school:Academy
    @State private var group=0
    @Environment(\.accessibilityReduceMotion) var reduced
    @State private var seed=0
    @State private var ranked=[Course]()
    var body:some View {
        let tracks=school.catalog.tracks
        let selected=tracks.indices.contains(group-1) ? tracks[group-1]:nil
        let list=selected.map{school.catalog.list($0.id)} ?? school.catalog.courses
        let current=school.journal.latest(list)
        let rankedIDs=Set(ranked.map(\.id))
        let picks=Array(ranked.filter{(selected == nil || selected?.id==$0.track) && $0 != current && !school.journal.complete($0) && (school.journal.votes[$0.id] ?? 0) > -2}.prefix(3))
        let ordered = selected == nil ? ranked + list.filter{!rankedIDs.contains($0.id)} : list
        let more=ordered.filter{$0 != current && !picks.contains($0) && (school.journal.votes[$0.id] ?? 0) > -2}
        VStack(spacing:10){
            PageHeader(title:"Odkrywaj",magazine:true){
                NavigationLink{CourseLibrary()}label:{Image(systemName:"magnifyingglass").headerIcon()}.accessibilityLabel("Szukaj")
                NavigationLink{CourseLibrary(saved:true)}label:{Image(systemName:"bookmark").headerIcon()}.accessibilityLabel("Zakładki")
            }
            ScrollViewReader{proxy in
                CategoryBar(names:["Dla Ciebie"]+tracks.map(\.category),group:$group)
                    .onChange(of:group){_,n in proxy.scrollTo(n,anchor:.center)}
            }
            ScrollView{
                LazyVStack(alignment:.leading,spacing:16){
                    if list.isEmpty {ContentUnavailableView("Brak dostępnych kursów",systemImage:"books.vertical")}
                    if let current {
                        Text("Kontynuuj naukę").font(.title2.bold())
                        CourseTile(c:current,resume:true)
                    }
                    if let selected {TrackLink(t:selected)}
                    if !picks.isEmpty {
                        Text("Polecane dla Ciebie").font(.title2.bold())
                        ForEach(picks){c in CourseTile(c:c,feature:current==nil && selected==nil && picks.first==c)}
                    }
                    if selected==nil && !tracks.isEmpty {
                        Text("Ścieżki rozwoju").font(.title2.bold())
                        ScrollView(.horizontal,showsIndicators:false){
                            LazyHStack{ForEach(tracks){t in TrackLink(t:t).containerRelativeFrame(.horizontal){w,_ in w*0.9}}}.scrollTargetLayout()
                        }.scrollTargetBehavior(.viewAligned)
                    }
                    if !more.isEmpty {
                        Text("Odkrywaj więcej").font(.title2.bold())
                        ForEach(more){c in CourseTile(c:c)}
                    }
                    NavigationLink("Biblioteka artykułów"){Shelf()}
                }.padding(.horizontal,17).padding(.vertical,12)
            }.id(group).transition(.opacity).refreshable{seed+=1;ranked=school.journal.rank(school.catalog,seed:seed)}
        }.background(Color.black.ignoresSafeArea()).toolbar(.hidden,for:.navigationBar)
        .onAppear{if ranked.isEmpty {ranked=school.journal.rank(school.catalog,seed:seed)}}
        .animation(reduced ? nil:.easeOut(duration:0.18),value:group)
        .sensoryFeedback(.selection,trigger:group)
    }
}
struct CourseLibrary:View {
    @EnvironmentObject var school:Academy
    var saved=false
    @State var query=""
    var body:some View {
        let list=school.catalog.courses.filter{c in
            let t=school.catalog.path(c)
            let fields=[c.title,c.goal,t?.title ?? "",t?.category ?? ""]+c.headings+(t?.skills ?? [])
            return (!saved || school.journal.saved.contains(c.id)) && (query.isEmpty || fields.joined(separator:" ").localizedStandardContains(query))
        }
        ScrollView{
            LazyVStack(spacing:16){
                NavigationLink(saved ? "Zapisane artykuły":"Przeszukaj artykuły"){Shelf(query:query,filter:saved ? 1:0)}
                if list.isEmpty{ContentUnavailableView(saved ? "Brak zapisanych kursów":"Brak wyników",systemImage:"books.vertical")}
                ForEach(list){c in CourseTile(c:c)}
            }.padding(17)
        }.navigationTitle(saved ? "Zakładki":"Kursy").searchable(text:$query,prompt:"Szukaj kursu lub ścieżki")
    }
}

struct StudyToday:View {
    @EnvironmentObject var school:Academy
    @Binding var article:Resource?
    var body:some View {
        let catalog=school.catalog
        let insights=Atlas.live.cards.filter{catalog.insights.contains($0.id)}
        VStack(alignment:.leading,spacing:14){
            ForEach(catalog.courses.filter{school.journal.records[$0.id]?.assigned==true && school.journal.records[$0.id]?.practiced==false}){c in
                if let lesson:Lesson=Catalog.load(c.id) {PracticePanel(c:c,task:lesson.task)}
            }
            if let current=school.journal.latest(catalog.courses){
                Text("Kontynuuj naukę").font(.title2.bold())
                CourseTile(c:current,resume:true)
            }
            if !insights.isEmpty {
                let index=Calendar.current.ordinality(of:.day,in:.year,for:Date()) ?? 1
                let card=insights[(index-1)%insights.count]
                Text("Krótka lekcja").font(.title2.bold())
                EditorialBlock(c:card){article=card}
                NavigationLink("Wszystkie krótkie lekcje"){ShortReads(cards:insights)}
            }
        }
    }
}
private struct ShortReads:View{
    let cards:[Resource]
    @State var selected:Resource?
    var body:some View{
        ScrollView{
            LazyVStack(spacing:16){
                ForEach(cards){card in EditorialBlock(c:card){selected=card}}
            }.padding(17)
        }.navigationTitle("Krótkie lekcje").sheet(item:$selected){Reader(card:$0)}
    }
}
struct StudyHistory:View {
    @EnvironmentObject var school:Academy
    var preferences=false
    var body:some View {
        let j=school.journal
        let tracks=school.catalog.tracks
        let history=school.catalog.courses.filter{j.records[$0.id] != nil}.sorted{j.records[$0.id]!.opened > j.records[$1.id]!.opened}
        List {
            Section("Twoja nauka"){
                LabeledContent("Ukończone kursy",value:String(history.filter(j.complete).count))
                LabeledContent("Wykonane ćwiczenia",value:String(j.records.values.filter(\.practiced).count))
                LabeledContent("Rozwiązane quizy",value:String(j.records.values.filter{!$0.attempts.isEmpty}.count))
                NavigationLink("Zapisane materiały"){CourseLibrary(saved:true)}
            }
            if preferences {
                Section("Cele nauki"){
                    ForEach(tracks){t in toggle(t.title,t.id,$school.journal.goals)}
                }
                Section("Zainteresowania"){
                    ForEach(tracks){t in toggle(t.category,t.id,$school.journal.interests)}
                    Picker("Poziom",selection:$school.journal.level){ForEach(["Dowolny","Podstawowy","Rozszerzony"],id:\.self){Text($0)}}
                    Stepper("Do \(j.maxMinutes) min czytania",value:$school.journal.maxMinutes,in:5...20)
                    if !j.votes.isEmpty {Button("Wyczyść oceny i odkryj ukryte kursy"){school.journal.votes=[:]}}
                }
            }
            Section("Rozwijane kompetencje"){
                ForEach(tracks){t in
                    NavigationLink{Curriculum(t:t)}label:{
                        VStack(alignment:.leading,spacing:7){
                            Text(t.title).font(.headline)
                            Text(t.skills.joined(separator:" · ")).font(.caption).foregroundStyle(t.ink)
                            let n=school.catalog.list(t.id).count
                            ProgressView(value:Double(school.done(t)),total:Double(max(1,n))){Text("\(school.done(t)) z \(n) kursów").font(.caption)}
                        }.padding(.vertical,6)
                    }
                }
            }
            Section("Historia"){
                if history.isEmpty {Text("Tutaj pojawią się otwarte kursy.").foregroundStyle(.secondary)}
                ForEach(history){c in
                    if let r=j.records[c.id] {
                        NavigationLink{CourseReader(c:c)}label:{
                            VStack(alignment:.leading,spacing:6){
                                Text(c.title).bold()
                                Text(r.status+" · "+r.opened.formatted(date:.abbreviated,time:.shortened)).font(.caption)
                                if let score=r.attempts.max(){Text("Najlepszy wynik quizu · \(score) pkt").font(.caption)}
                            }
                        }
                    }
                }
            }
        }.navigationTitle("Nauka").navigationBarTitleDisplayMode(.inline)
    }
    private func toggle(_ name:String,_ id:String,_ ids:Binding<Set<String>>)->some View {
        Toggle(name,isOn:Binding(get:{ids.wrappedValue.contains(id)},set:{yes in
            if yes {ids.wrappedValue.insert(id)}else{ids.wrappedValue.remove(id)}
        }))
    }
}
