import SwiftUI

enum DaySheet:String,Identifiable {
    case mode,time,review,settings,backlog,focus
    var id:String {rawValue}
}
struct WeekStrip:View {
    @EnvironmentObject var school:Academy
    @EnvironmentObject var player:Player
    @Binding var selected:String
    let today:String
    var body:some View {
        let start=LocalDay.add(-LocalDay.weekday(selected),selected)
        HStack(spacing:0){
            ForEach(0..<7,id:\.self){i in
                let d=LocalDay.add(i,start)
                let active=selected==d
                let rows=school.journal.rows(d,player.data,.live)
                let count=rows.filter(\.done).count
                Button{selected=d}label:{
                    VStack(spacing:5){
                        Text(LocalDay.names[i]).font(.caption.weight(.medium))
                        Text(String(Int(d.suffix(2)) ?? 1)).font(.headline)
                        ZStack {
                            if !rows.isEmpty {
                                Circle().stroke(active ? Color.black.opacity(0.35):DS.muted.opacity(0.56),lineWidth:1)
                                if count>0 {
                                    Circle().trim(from:0,to:CGFloat(count)/CGFloat(rows.count))
                                        .stroke(active ? Color.black:DS.accent,lineWidth:2).rotationEffect(.degrees(-90))
                                    if count==rows.count {Circle().fill(active ? Color.black:DS.accent)}
                                }
                            }
                        }.frame(width:5,height:5)
                    }.foregroundStyle(active ? Color.black:d==today ? DS.accent:DS.text)
                        .padding(.vertical,7).frame(maxWidth:.infinity)
                        .background(active ? DS.accent:Color.clear,in:RoundedRectangle(cornerRadius:15))
                        .contentShape(Rectangle())
                }.buttonStyle(.plain).accessibilityLabel(LocalDay.label(d)).accessibilityValue("Wykonano \(count) z \(rows.count)")
                .accessibilityAddTraits(active ? .isSelected:[]).accessibilityIdentifier("day-"+d)
            }
        }.dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .contentShape(Rectangle()).simultaneousGesture(DragGesture(minimumDistance:30).onEnded{g in
            if abs(g.translation.width)>abs(g.translation.height){selected=LocalDay.add(g.translation.width>0 ? -7:7,selected)}
        })
    }
}
struct DailyFocusCard:View {
    @Environment(\.dynamicTypeSize) var type
    @EnvironmentObject var school:Academy
    let t:DayItem
    let explanation:String
    @State private var why=false
    let open:()->Void
    let choose:()->Void
    let later:()->Void
    let hide:()->Void
    var body:some View {
        let c=school.catalog.courses.first{$0.id==t.course}
        let vertical=type >= .xxLarge
        let layout=vertical ? AnyLayout(VStackLayout(alignment:.leading,spacing:10)):AnyLayout(HStackLayout(spacing:4))
        let action=t.done ? "Ukończono":t.exercise ? "Ćwiczenie":(t.suggestion || t.courseStep != nil ? c:nil).flatMap{course in school.journal.records[course.id].map{course.resumeLabel($0)}} ?? (t.started ? "Kontynuuj":"Rozpocznij")
        VStack(alignment:.leading,spacing:4){
            HStack {
                Text((t.suggestion ? "PROPOZYCJA  ·  ":"PRIORYTET DNIA  ·  ")+t.category.uppercased()).font(DS.meta).tracking(0.7).foregroundStyle(DS.ink(t.category))
                Spacer(minLength:0)
                Menu {
                    Button("Zmień priorytet",systemImage:"arrow.triangle.2.circlepath",action:choose)
                    Button("Dlaczego ten wybór?",systemImage:"info.circle"){why=true}
                    if !t.done {Button("Przełóż na jutro",systemImage:"calendar",action:later)}
                    Button(t.suggestion ? "Ukryj dzisiejszą rekomendację":"Zrezygnuj z priorytetu",systemImage:"minus.circle",action:hide)
                }label:{Image(systemName:"ellipsis").headerIcon().foregroundStyle(DS.text)}.accessibilityLabel("Opcje priorytetu").padding(.trailing,-10)
            }
            Button(action:open){
                layout {
                    VStack(alignment:.leading,spacing:10){
                        Group {
                            if t.mission=="1-0" && t.displayName=="Przygotuj zdjęcia referencyjne" {
                                ViewThatFits(in:.horizontal){
                                    Text("Przygotuj zdjęcia\nreferencyjne").fixedSize()
                                    Text("Zdjęcia do porównań")
                                }
                            }else {Text(t.displayName)}
                        }.font(DS.feature).tracking(-0.45).fixedSize(horizontal:false,vertical:true)
                        if !t.notes.isEmpty {Text(t.mission=="1-0" ? "Stań przy oknie. Zrób zdjęcia bez filtra.":String(t.notes.prefix(while:{$0 != "."})).prefix(90).description+(t.notes.contains(".") ? ".":"")).font(.subheadline).foregroundStyle(DS.detail).lineLimit(3)}
                        if !t.done {Text(t.duration+(t.clock.map{" · "+LocalDay.time($0)} ?? "")).font(.subheadline).foregroundStyle(DS.muted)}
                        HStack(spacing:6){
                            Text(action).font(.headline)
                            Image(systemName:t.done ? "checkmark.circle.fill":"arrow.right")
                        }.foregroundStyle(t.done ? DS.success:DS.accent).padding(.top,3)
                    }.frame(maxWidth:.infinity,alignment:.leading)
                    Plate(name:c?.art ?? t.art,size:160).padding(.trailing,vertical ? 0:-10)
                }.contentShape(Rectangle())
            }.buttonStyle(PressStyle()).multilineTextAlignment(.leading).accessibilityIdentifier("focus-action")
            if t.suggestion,let c,!t.done {
                Button("Dodaj do planu",systemImage:"plus.circle"){
                    school.scheduleCourse(c,day:t.day,from:t.day)
                }.font(.subheadline.bold()).frame(minHeight:44)
            }
            if let c,t.suggestion || t.courseStep != nil,let r=school.journal.records[c.id],r.readingProgress>0 {
                ProgressView(value:r.readingProgress).tint(DS.ink(t.category)).padding(.top,6)
            }
        }.alert("Dlaczego ten wybór?",isPresented:$why){Button("OK"){}}message:{Text(explanation)}.padding(.horizontal,DS.padding).padding(.top,6).padding(.bottom,20).frame(minHeight:220).editorialSurface(DS.secondary,radius:DS.hero)
    }
}
struct PlannerRow:View {
    let t:DayItem
    let toggle:()->Void
    let edit:()->Void
    @Environment(\.accessibilityReduceMotion) var reduced
    var body:some View {
        HStack(spacing:0) {
            Button(action:toggle){
                if t.courseStep != nil && !t.done {
                    Image(systemName:"book").frame(width:44,height:54)
                }else{
                Image(systemName:t.done ? "checkmark.circle.fill":"circle").font(.title2)
                    .foregroundStyle(t.done ? DS.success:DS.detail).frame(width:44,height:54)
                    .contentTransition(.symbolEffect(.replace)).animation(reduced ? nil:DS.motion,value:t.done)
                }
            }.accessibilityLabel(t.courseStep != nil ? "Otwórz kurs":t.done ? "Cofnij wykonanie":"Zalicz krok")
            .accessibilityIdentifier(t.mission.map{"mission-"+$0} ?? "check-"+t.id)
            Button(action:edit){
                HStack{
                    VStack(alignment:.leading,spacing:5){
                        Text(t.displayName).font(DS.row).strikethrough(t.done).foregroundStyle(t.done ? DS.muted:DS.text)
                        Text([t.clock.map(LocalDay.time),t.category,t.done ? nil:t.duration,t.exercise || t.series != nil || t.courseStep != nil ? t.source:nil].compactMap{$0}.joined(separator:" · ")).font(.caption).foregroundStyle(DS.ink(t.category))
                    }
                    Spacer(minLength:4)
                    Image(systemName:"chevron.right").font(.caption.weight(.medium)).foregroundStyle(DS.muted)
                }.padding(.vertical,12).frame(minHeight:48).contentShape(Rectangle())
            }.buttonStyle(.plain).multilineTextAlignment(.leading).accessibilityIdentifier("edit-"+t.id)
        }.padding(.leading,-8).sensoryFeedback(.selection,trigger:t.done)
    }
}
struct TodayScreen:View {
    @EnvironmentObject var school:Academy
    @EnvironmentObject var player:Player
    @Environment(\.scenePhase) var phase
    @Environment(\.accessibilityReduceMotion) var reduced
    @ScaledMetric(relativeTo:.largeTitle) var greetingSize:CGFloat=32
    @State var date=Date()
    @State var selected=LocalDay.key(Date())
    @State var model:DaySnapshot?
    @State var editor:DayItem?
    @State var sheet:DaySheet?
    @State var article:Resource?
    @State var course:Course?
    @State var collapsed=Set<String>()
    @State var expanded=false
    @State var removed:DayItem?
    @State var active=false
    var today:String {LocalDay.key(date)}
    func refresh(){
        guard active else{return}
        school.prepare(selected,player.data,date)
        model=school.snapshot(selected,player.data,date)
    }
    func consumeDayRequest() {
        guard let request=player.dayRequest else {return}
        guard active else {course=nil;return}
        player.dayRequest=nil
        course=nil
        date=Date()
        selected=request.item?.day ?? today
        refresh()
        if let item=request.item { edit(item) }
    }
    func resetClock(){
        let wasToday=selected==today
        date=Date()
        #if DEBUG && targetEnvironment(simulator)
        if let key=ProcessInfo.processInfo.environment["ASCEND_DAY_PREVIEW"]{
            date=LocalDay.calendar.date(bySettingHour:key=="Morning" ? 8:key=="Evening" ? 20:14,minute:0,second:0,of:date) ?? date
        }
        #endif
        if wasToday {selected=today}
        refresh()
    }
    func toggle(_ t:DayItem){
        if t.courseStep != nil {launch(t);return}
        if let m=t.mission {player.change{$0.mark(m,!t.done,.live,Date())}}
        else if school.mutate({$0.toggle(t,now:Date())}) {school.rescheduleAlerts()}
        refresh()
    }
    func edit(_ t:DayItem){var item=t;item.title=t.displayName;editor=item}
    func launch(_ t:DayItem){
        if t.suggestion || t.courseStep != nil {
            course=school.catalog.courses.first{$0.id==t.course}
        } else {
            var item=t
            item.title=t.displayName
            if !item.done {
                item.started=true
                if !school.mutate({$0.book.put(item)}) {item.started=t.started}
            }
            editor=item
        }
    }
    func add(_ day:String){editor=DayItem(day:day)}
    private var content:some View {
        ScrollView{
            if let s=model {
                LazyVStack(alignment:.leading,spacing:DS.sectionGap){
                    header(s)
                    if let t=s.focus {
                        DailyFocusCard(t:t,explanation:s.explanation,open:{launch(t)},choose:{sheet = .focus},later:{
                            let next=LocalDay.add(1,s.day)
                            if t.suggestion,let c=school.catalog.courses.first(where:{$0.id==t.course}){
                                school.scheduleCourse(c,day:next,from:s.day)
                            } else {
                                var moved=school.journal.book.entries[t.id] ?? t
                                moved.day=next
                                school.journal.book.put(moved)
                            }
                            school.rescheduleAlerts()
                        },hide:{school.journal.book.dismiss(t.id,s.day)})
                    }
                    plan(s)
                    secondarySections(s)
                    if s.day<=today {
                        Button{add(LocalDay.add(1,selected))}label:{Label("Zaplanuj kolejny dzień",systemImage:"calendar.badge.plus").frame(minHeight:44)}
                    }
                }.padding(.horizontal,DS.inset).padding(.top,12).padding(.bottom,48)
            }
        }
    }
    @ViewBuilder private func secondarySections(_ s:DaySnapshot)->some View {
                    if s.now {
                        if s.state.mode == .light && !s.allDone {
                            Button{sheet = .time}label:{Label("Znajdź coś na 5 minut",systemImage:"timer").frame(minHeight:44)}
                        }
                        if s.part == .evening || s.allDone {review(s)}
                        if s.part == .morning {insights(s)}
                        if let current=s.continuation,s.state.mode != .light {
                            VStack(alignment:.leading,spacing:12){
                                Text("Kontynuuj naukę").font(DS.section)
                                CourseTile(c:current,resume:true)
                            }
                        }
                        if s.state.mode == .focus {FocusStudy(s:s)}
                        if s.part != .morning {insights(s)}
                        if s.part != .evening && !s.allDone {review(s)}
                    } else if s.day<today {review(s)}
    }
    var body:some View {
        content.plannerScrollEdge().background(DS.background).toolbar(.hidden,for:.navigationBar).toolbarBackground(.visible,for:.tabBar)
        .onAppear{
            active=true;school.migrateExercises(Date());resetClock();consumeDayRequest()
            #if DEBUG && targetEnvironment(simulator)
            switch ProcessInfo.processInfo.environment["ASCEND_DAY_PREVIEW"] {
            case "TaskEditor":add(today)
            case "RoutineEditor":editor=DayItem(title:"Poranny spacer",day:today,category:"Forma",part:.morning,rule:.daily)
            case "Review":sheet = .review
            case "Time":sheet = .time
            case "Calendar":selected=LocalDay.add(7,today)
            default:break
            }
            #endif
        }
        .onDisappear{active=false}
        .onChange(of:player.dayRequest?.id){_,_ in consumeDayRequest()}
        .onChange(of:selected){_,_ in expanded=false;collapsed=[];refresh()}
        .onChange(of:player.data.done){_,_ in refresh()}
        .onChange(of:player.data.agenda){_,_ in refresh()}
        .onReceive(school.$committed.dropFirst().receive(on:RunLoop.main)){_ in refresh()}
        .onChange(of:phase){_,p in if p == .active {resetClock()}}
        .onReceive(NotificationCenter.default.publisher(for:UIApplication.significantTimeChangeNotification)){_ in resetClock()}
        .onReceive(NotificationCenter.default.publisher(for:.NSCalendarDayChanged)){_ in resetClock()}
        .animation(reduced ? nil:DS.motion,value:selected)
        .sensoryFeedback(.selection,trigger:selected)
        .sensoryFeedback(.selection,trigger:collapsed)
        .sensoryFeedback(.selection,trigger:model?.state.focus)
        .onChange(of:selected){_,_ in removed=nil}
        .routedSheet(item:$editor){t in TaskEditor(item:t,existing:model?.list.contains{$0.id==t.id} == true,removed:{removed=$0})}
        .routedSheet(item:$sheet){target in
            if let s=model {DayTools(target:target,s:s)}
        }
        .routedSheet(item:$article){Reader(card:$0)}
        .navigationDestination(item:$course){CourseReader(c:$0,resume:true)}
    }
    private func header(_ s:DaySnapshot)->some View {
        let book=school.journal.book
        let greeting=book.schedule.greeting(LocalDay.calendar.component(.hour,from:date))
        return VStack(alignment:.leading,spacing:12){
            HStack(alignment:.center,spacing:12){
                VStack(alignment:.leading,spacing:5){
                    Text(LocalDay.label(selected)).font(.subheadline).foregroundStyle(DS.detail)
                    Text(s.now ? greeting+(book.profile.isEmpty ? "":", "+book.profile):s.day<today ? "Historia dnia":"Plan dnia")
                        .font(.system(size:greetingSize,weight:.bold)).tracking(-0.6).fixedSize(horizontal:false,vertical:true)
                }.frame(maxWidth:.infinity,alignment:.leading)
                Button{player.tab=2}label:{Monogram(name:book.profile.isEmpty ? "A":book.profile)}.accessibilityLabel("Profil")
            }
            HStack{
                Text(school.warning || !player.progressAvailable ? "Plan może być niepełny":s.summary).font(.subheadline).foregroundStyle(s.allDone && player.progressAvailable && !school.warning ? DS.success:DS.detail).fixedSize(horizontal:false,vertical:true)
                Spacer()
                if !s.now {Button("Dzisiaj"){selected=today}}
                Menu{
                    Button("Dostosuj dzień",systemImage:"slider.horizontal.3"){sheet = .mode}
                    Button("Zmień priorytet",systemImage:"flag"){sheet = .focus}
                    Button("Przegląd zaległości",systemImage:"clock.arrow.circlepath"){sheet = .backlog}
                    Button("Podsumowanie",systemImage:"pencil"){sheet = .review}
                    Button("Harmonogram",systemImage:"calendar"){sheet = .settings}
                    Button("Poprzedni tydzień"){selected=LocalDay.add(-7,selected)}
                    Button("Następny tydzień"){selected=LocalDay.add(7,selected)}
                }label:{Label(s.state.mode == .standard ? "Dostosuj":s.state.mode.rawValue,systemImage:"slider.horizontal.3").font(.subheadline.weight(.medium)).frame(minHeight:44)}
                .accessibilityIdentifier("day-options")
            }.padding(.vertical,-6)
            WeekStrip(selected:$selected,today:today)
        }
    }
    private func plan(_ s:DaySnapshot)->some View {
        let light=s.state.mode == .light && !expanded
        let rows=light ? s.limited():s.pending
        return VStack(alignment:.leading,spacing:4){
            HStack{
                Text("Plan dnia").font(DS.section)
                Spacer()
                if s.now {Button{sheet = .time}label:{Image(systemName:"timer").headerIcon()}.accessibilityLabel("Ile masz teraz czasu?")}
                Button{add(selected)}label:{Image(systemName:"plus").headerIcon()}.accessibilityLabel("Dodaj zadanie")
            }.font(.title3.weight(.medium))
            if let removed {
                HStack{
                    Text("Usunięto z planu").font(.subheadline)
                    Spacer()
                    Button("Cofnij"){if school.mutate({ j in
                        j.book.put(removed)
                        if removed.exercise {j.records[removed.course]?.assigned=true}
                    }) {self.removed=nil;school.rescheduleAlerts()}}
                }.padding(.vertical,8)
            }
            if s.list.isEmpty {
                Button{add(selected)}label:{Label("Zaplanuj pierwsze zadanie",systemImage:"plus.circle").frame(minHeight:48)}
                if s.now {NavigationLink("Wybierz cel i ścieżkę"){StudyHistory(preferences:true)}}
            }
            let parts=s.now ? [s.part]+DayPart.allCases.filter{$0 != s.part}:DayPart.allCases
            ForEach(parts,id:\.self){part in
                group(part == .any ? "W dowolnym momencie":part.rawValue,rows.filter{$0.part==part},s)
            }
            if light && rows.count<s.pending.count {
                Button("Pozostałe zadania (\(s.pending.count-rows.count))"){expanded=true}.frame(minHeight:44)
            }
            group("Wykonane",s.completed,s)
            if s.now && school.journal.goals.isEmpty && school.journal.records.isEmpty && !s.list.isEmpty {
                NavigationLink{StudyHistory(preferences:true)}label:{Label("Wybierz cel i ścieżkę",systemImage:"flag").font(.subheadline).frame(minHeight:44)}
            }

        }
    }
    @ViewBuilder private func group(_ name:String,_ rows:[DayItem],_ s:DaySnapshot)->some View {
        if !rows.isEmpty {
            Button{
                withAnimation(reduced ? nil:DS.motion){
                    if !collapsed.insert(name).inserted {collapsed.remove(name)}
                }
            }label:{
                HStack{
                    Text(name.uppercased()+"  ·  \(rows.count)").tracking(1)
                    Image(systemName:collapsed.contains(name) ? "chevron.right":"chevron.down")
                }.font(DS.meta).foregroundStyle(DS.muted).frame(minHeight:44)
            }
            if !collapsed.contains(name){
                ForEach(rows){item in
                    PlannerRow(t:item,toggle:{toggle(item)},edit:{edit(item)})
                        .draggable(item.id)
                        .dropDestination(for:String.self){ids,_ in
                            guard let id=ids.first else{return false}
                            school.journal.book.reorder(id,before:item.id,list:s.list,day:s.day)
                            return true
                        }
                    Divider().padding(.leading,36)
                }
            }
        }
    }
    @ViewBuilder private func insights(_ s:DaySnapshot)->some View {
        if !s.insights.isEmpty && s.state.mode == .standard && !s.allDone {
            VStack(alignment:.leading,spacing:8){
                HStack{
                    Text("Na dziś").font(DS.section)
                    Spacer()
                    NavigationLink("Biblioteka"){ShortReads(cards:Atlas.live.cards.filter{school.catalog.insights.contains($0.id)})}.font(.subheadline)
                }
                ForEach(s.insights){card in
                    HStack(spacing:0){
                        Button{
                            school.journal.book.opened.insert(card.id)
                            article=card
                        }label:{
                            HStack(spacing:12){
                                if let id=card.illustrationId {Plate(name:id,size:68)}
                                VStack(alignment:.leading,spacing:6){
                                    let name=Journal.category(card.area ?? "")
                                    Text(name.uppercased()+" · \(card.minutes) min").font(DS.meta).foregroundStyle(DS.ink(name))
                                    Text(card.blockTitle ?? card.label).font(.headline)
                                    if school.journal.articlesRead?.contains(card.id)==true {Label("Przeczytano",systemImage:"checkmark").font(.caption).foregroundStyle(DS.success)}
                                }.frame(maxWidth:.infinity,alignment:.leading)
                            }
                        }.buttonStyle(.plain).multilineTextAlignment(.leading).accessibilityIdentifier("insight-"+card.id)
                        SaveCard(card:card)
                    }.padding(12).editorialSurface()
                }
            }
        }
    }
    private func review(_ s:DaySnapshot)->some View {
        Button{sheet = .review}label:{
            HStack{
                VStack(alignment:.leading,spacing:6){
                    Text("Jak minął Twój dzień?").font(.headline)
                    Text(s.state.review.edited==nil ? "Zapisz refleksję":"Wróć do refleksji").font(.subheadline).foregroundStyle(DS.detail)
                }
                Spacer()
                Image(systemName:"square.and.pencil").foregroundStyle(DS.accent)
            }.ascendPanel()
        }.buttonStyle(.plain)
    }
}
