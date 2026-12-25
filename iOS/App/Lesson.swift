import SwiftUI

private struct Frames: PreferenceKey {
    static var defaultValue:[String:CGRect] = [:]
    static func reduce(value:inout [String:CGRect],nextValue:()->[String:CGRect]){
        value.merge(nextValue(),uniquingKeysWith:{_,new in new})
    }
}
private extension View {
    func measured(_ id:String)->some View {
        background(GeometryReader { geo in Color.clear.preference(key:Frames.self,value:[id:geo.frame(in:.named("page"))]) }).id(id)
    }
}
private final class ScrollHandle:ObservableObject {
    weak var scroll: UIScrollView?
    var frames=[String:CGRect]()
    var pause:Task<Void,Never>?
    var seen=Set<String>()
    func restore(_ rect:CGRect, _ fraction:Double){
        guard let s=scroll else{return}
        let inset=s.adjustedContentInset
        let y=s.contentOffset.y+rect.minY+fraction*rect.height
        let end=s.contentSize.height-s.bounds.height+inset.bottom
        s.setContentOffset(CGPoint(x:s.contentOffset.x,y:max(-inset.top,min(end,y))),animated:false)
    }
}
private struct HandleView:UIViewRepresentable {
    let handle: ScrollHandle
    func makeUIView(context:Context)->UIView{UIView()}
    func updateUIView(_ view:UIView,context:Context){
        DispatchQueue.main.async{
            var node=view.superview
            while let v=node {
                if let s=v as? UIScrollView {handle.scroll=s;break}
                node=v.superview
            }
        }
    }
}
struct CourseReader:View {
    // Keep the open lesson independent of reordering in the underlying feed.
    @State private var displayed:Course
    let resume:Bool
    init(c:Course,resume:Bool=false){_displayed=State(initialValue:c);self.resume=resume}
    var body:some View {
        ReadingPage(c:displayed,resume:resume){next in displayed=next}.id(displayed.id)
    }
}
private struct ReadingPage:View {
    @EnvironmentObject var player:Player
    @EnvironmentObject var school:Academy
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @Environment(\.scenePhase) var phase
    @Environment(\.dynamicTypeSize) var size
    @StateObject private var handle=ScrollHandle()
    let c:Course
    let resume:Bool
    let advance:(Course)->Void
    @State private var lesson:Lesson?
    @State private var failed=false
    @State private var ready=false
    @State private var confirmRestart=false
    @State private var location=BookmarkPosition()
    @State private var visited=Set<String>()
    @ScaledMetric var font:CGFloat=19
    @ScaledMetric var heading:CGFloat=26
    var body:some View {
        Group {
            if let lesson { page(lesson) }
            else if failed {ContentUnavailableView("Nie udało się otworzyć kursu",systemImage:"book.closed")}
            else {ProgressView()}
        }.navigationBarTitleDisplayMode(.inline).toolbar(.hidden,for:.tabBar)
        .onAppear{
            player.readingCourse=c.id
            if lesson==nil {lesson=Catalog.load(c.id)}
            failed=lesson==nil
            guard !failed else{return}
            school.update(c){$0.opened=Date()}
            location=school.journal.records[c.id]?.location ?? BookmarkPosition()
            handle.seen=school.journal.records[c.id]?.seen ?? []
            visited=school.journal.records[c.id]?.chapters ?? []
        }.onDisappear{
            save()
            ready=false
            if player.readingCourse==c.id {player.readingCourse=nil}
            school.rescheduleAlerts()
        }
        .sensoryFeedback(.selection,trigger:lesson != nil)
        .onChange(of:phase){_,p in if p != .active {save()}}
    }
    private func save(){
        handle.pause?.cancel()
        handle.pause=nil
        guard ready,let lesson else{return}
        school.update(c){
            $0.remember(location,completed:lesson.chapters.allSatisfy{visited.contains($0.id)})
            $0.chapters=visited
            $0.seen=handle.seen
        }
    }
    private func update(_ rects:[String:CGRect],_ l:Lesson){
        handle.frames=rects
        guard ready,let start=rects["intro"],let end=rects["end"] else{return}
        var anchor=BookmarkPosition(progress:max(0,min(1,-start.minY/max(1,end.minY-start.minY))))
        for chapter in l.chapters {
            if let y=rects[chapter.id]?.minY,y<=1 {
                anchor.chapter=chapter.id
                anchor.block=chapter.id
                anchor.fraction=0
            }
            for b in chapter.blocks {
                guard let r=rects[b.id],r.minY<=1 else{continue}
                anchor.chapter=chapter.id
                anchor.block=b.id
                anchor.fraction=min(1,max(0,-r.minY/max(1,r.height)))
                if r.maxY >= -16 {handle.seen.insert(b.id)}
                if b.id==chapter.blocks.last?.id,let first=chapter.blocks.first,handle.seen.contains(first.id) {
                    visited.insert(chapter.id)
                }
            }
        }
        if end.minY<=1 {
            if !l.chapters.allSatisfy({visited.contains($0.id)}) {
                anchor.progress=school.journal.records[c.id]?.readingProgress ?? 0
            }
            anchor.block="end"
            anchor.fraction=0
            for key in ["practice","quiz","finish"] {
                if let r=rects[key],r.minY<=1 {
                    anchor.block=key
                    anchor.fraction=min(1,max(0,-r.minY/max(1,r.height)))
                }
            }
        }
        guard location != anchor else{return}
        location=anchor
        handle.pause?.cancel()
        handle.pause=Task { @MainActor in
            try? await Task.sleep(for:.milliseconds(280))
            if !Task.isCancelled {save()}
        }
    }
    private func page(_ l:Lesson)->some View {
        ScrollViewReader{proxy in
            VStack(spacing:0){
                let saved=school.journal.records[c.id]?.readingProgress ?? 0
                ProgressView(value:school.message == nil ? max(saved,min(0.99,location.progress)):saved).animation(reduceMotion ? nil:.easeOut(duration:0.16),value:location.progress).tint(.orange).accessibilityLabel("Postęp czytania")
                ScrollView {
                    VStack(alignment:.leading,spacing:22){
                        intro.measured("intro")
                        ForEach(Array(l.chapters.enumerated()),id:\.element.id){i,ch in
                            VStack(alignment:.leading,spacing:8){
                                Text("ROZDZIAŁ \(i+1)").tracking(1).font(.caption.bold()).foregroundStyle(.orange)
                                Text(ch.title).font(.system(size:heading,weight:.bold)).accessibilityAddTraits(.isHeader)
                            }.padding(.top,16).measured(ch.id)
                            ForEach(ch.blocks){b in
                                passage(b).fixedSize(horizontal:false,vertical:true).measured(b.id)
                            }
                        }
                        Text("Zapamiętaj").font(.title.bold()).measured("end")
                        ForEach(l.summary,id:\.self){point in Label(point,systemImage:"checkmark").font(.body).lineSpacing(5)}
                        if school.journal.records[c.id]?.readingCompleted != true {
                            Button("Oznacz jako przeczytane"){
                                school.update(c){$0.remember(location,completed:true)}
                            }.buttonStyle(.bordered)
                        }
                        PracticePanel(c:c,task:l.task).measured("practice")
                        if !l.quiz.isEmpty {
                            QuizPanel(c:c,l:l){index in
                                if l.chapters.indices.contains(index){proxy.scrollTo(l.chapters[index].id,anchor:.top)}
                            }.measured("quiz")
                        }
                        ending(l).measured("finish")
                    }.padding(.horizontal,24).padding(.bottom,100).background(HandleView(handle:handle))
                }.coordinateSpace(name:"page")
                .onPreferenceChange(Frames.self){rects in update(rects,l)}
                .task(id:size){
                    ready=false
                    for _ in 0..<25 {
                        if handle.scroll != nil && handle.frames["end"] != nil {break}
                        try? await Task.sleep(for:.milliseconds(24))
                    }
                    guard !Task.isCancelled else{return}
                    if resume,let r=school.journal.records[c.id],r.readingCompleted && !r.courseCompleted {
                        proxy.scrollTo(!r.practiced ? "practice":!r.quizStatus && !l.quiz.isEmpty ? "quiz":"finish",anchor:.top)
                    } else if let rect=handle.frames[location.block] {handle.restore(rect,location.fraction)}
                    else if !location.chapter.isEmpty {proxy.scrollTo(location.chapter,anchor:.top)}
                    ready=true
                }
            }.alert("Zacząć kurs od nowa?",isPresented:$confirmRestart){
                Button("Anuluj",role:.cancel){}
                Button("Zacznij od nowa",role:.destructive){
                    guard school.update(c, {$0.restart()}) else {return}
                    ready=false;handle.pause?.cancel()
                    visited=[];handle.seen=[];location=BookmarkPosition()
                    proxy.scrollTo("intro",anchor:.top)
                    DispatchQueue.main.async{ready=true}
                }
            }message:{Text("Wyzerujesz postęp czytania i ukończenie kursu. Zachowasz notatki, ćwiczenie i wyniki quizu.")}
            .toolbar{
                ToolbarItemGroup(placement:.topBarTrailing){
                    Menu {
                        ForEach(Array(l.chapters.enumerated()),id:\.element.id){i,ch in
                            Button{proxy.scrollTo(ch.id,anchor:.top)}label:{
                                Label("\(i+1). "+ch.title,systemImage:location.chapter==ch.id ? "arrow.right.circle":visited.contains(ch.id) ? "checkmark.circle":"circle")
                            }
                        }
                        Button("Podsumowanie"){proxy.scrollTo("end",anchor:.top)}
                        Button("Zacznij od nowa",role:.destructive){confirmRestart=true}
                    }label:{Image(systemName:"list.bullet")}.accessibilityLabel("Spis treści")
                    SaveLesson(course:c)
                }
            }
        }
    }
    private var intro:some View {
        VStack(alignment:.leading,spacing:12){
            Plate(name:c.art,size:128)
            Text((school.catalog.path(c)?.category ?? "").uppercased()+" · "+c.level).font(.subheadline.bold()).foregroundStyle(.orange)
            Text(c.title).font(.largeTitle.bold()).accessibilityIdentifier("reader-"+c.id)
            Text("\(c.minutes) min · \(c.count) rozdz. · ćwiczenie \(c.practice) min").font(.subheadline).foregroundStyle(.secondary)
            Text(c.goal).font(.title3).lineSpacing(5)
            Divider()
        }
    }
    @ViewBuilder private func passage(_ b:Passage)->some View {
        if b.kind=="ilustracja" {Plate(name:b.text,size:178)}
        else if b.kind=="tekst" {Text(b.text).font(.system(size:font)).lineSpacing(6)}
        else if b.kind=="nagłówek" {Text(b.text).font(.title2.bold())}
        else {
            VStack(alignment:.leading,spacing:8){
                Text(b.kind).font(.headline).foregroundStyle(.orange)
                Text(b.text).font(.system(size:font)).lineSpacing(6)
            }.padding(.leading,16).overlay(alignment:.leading){Capsule().fill(.orange.opacity(0.65)).frame(width:2)}
        }
    }
    private func ending(_ l:Lesson)->some View {
        VStack(alignment:.leading,spacing:20){
            if school.journal.complete(c){Label("Kurs ukończony",systemImage:"checkmark.circle.fill").foregroundStyle(.orange)}
            else {
                Button("Ukończ kurs"){school.update(c){$0.remember(location,completed:true);$0.finished=Date()}}.buttonStyle(.borderedProminent).foregroundStyle(.black)
            }
            if let t=school.catalog.path(c){
                Text(t.title).font(.headline)
                ProgressView(value:Double(school.done(t)),total:Double(school.catalog.list(t.id).count)){Text("Ukończone kursy  \(school.done(t)) / \(school.catalog.list(t.id).count)")}
            }
            if let next=school.next(c){
                Button{save();advance(next)}label:{Label("Dalej · "+next.title,systemImage:"arrow.right.circle")}.accessibilityIdentifier("next-course")
            }
            DisclosureGroup("Rozwijane kompetencje"){
                ForEach(SkillGraph.shared.nodes.filter{$0.leaf && $0.courses.contains(c.id)}){n in
                    Button{save();player.showSkill(n.id)}label:{Label(n.title,systemImage:"map").padding(.vertical,8)}
                }
            }
            DisclosureGroup("Źródła i dalsza lektura"){
                Text("Przykłady, dialogi i zadania są autorskimi ćwiczeniami.").font(.footnote).foregroundStyle(.secondary)
                ForEach(l.sources){s in
                    if let link=URL(string:s.url),link.scheme=="https" {
                        VStack(alignment:.leading,spacing:6){
                            Link(s.title,destination:link)
                            Text([s.author,s.year,s.kind].joined(separator:" · ")).font(.caption)
                            Text("Sprawdzono "+s.checked).font(.caption).foregroundStyle(.secondary)
                        }.frame(maxWidth:.infinity,alignment:.leading).padding(.vertical,8)
                    }
                }
            }
        }
    }
}
struct PracticePanel:View {
    @EnvironmentObject var school:Academy
    let c:Course
    @State private var planning:DayItem?
    let task:Assignment
    var body:some View{
        let r=school.journal.records[c.id] ?? Record()
        VStack(alignment:.leading,spacing:14){
            Text("Ćwiczenie · \(task.minutes) min").font(.subheadline).foregroundStyle(.orange)
            Text(task.title).font(.title2.bold())
            Text(task.instructions).lineSpacing(5)
            TextField("Twoja odpowiedź",text:Binding(get:{school.answerDrafts[c.id] ?? school.journal.records[c.id]?.notes ?? ""},set:{v in school.saveAnswer(v,for:c)}),axis:.vertical).textFieldStyle(.roundedBorder)
            if let draft=school.answerDrafts[c.id] {
                Text("Odpowiedź pozostaje w szkicu do zamknięcia aplikacji.")
                Button("Ponów zapis"){school.saveAnswer(draft,for:c)}
                Button("Odrzuć szkic",role:.destructive){school.answerDrafts[c.id]=nil}
            }
            DisclosureGroup("Jak ocenić swoją próbę?"){Text(task.criteria).padding(.top,8)}
            let existing=school.journal.book.entries["practice-"+c.id]
            if let item=existing,!item.skipped {
                Button{planning=school.journal.row(item,ProgressData())}label:{
                    Label("Dodano do planu · "+LocalDay.label(item.day),systemImage:"calendar.badge.checkmark")
                }.accessibilityIdentifier("planned-"+c.id)
            } else if !r.practiced {
                Button("Dodaj do Dzisiaj"){planning=school.exercise(c,task,LocalDay.key(Date()))}
            }
            Button(r.practiced ? "Cofnij wykonanie ćwiczenia":"Oznacz jako wykonane"){
                if school.setPractice(!r.practiced,for:c,now:Date()) {school.rescheduleAlerts()}
            }.buttonStyle(.bordered).sensoryFeedback(.selection,trigger:r.practiced)
        }.ascendPanel().routedSheet(item:$planning){t in
            TaskEditor(item:t,existing:school.journal.book.entries[t.id]?.skipped==false)
        }
    }
}
private struct QuizPanel:View {
    @EnvironmentObject var school:Academy
    let c:Course
    let l:Lesson
    let revisit:(Int)->Void
    @State var index=0
    @State var chosen=Set<Int>()
    @State var checked=false
    @State var score=0
    var body:some View {
        VStack(alignment:.leading,spacing:14){
            Text("Sprawdź się").font(.title2.bold())
            if let best=school.journal.records[c.id]?.attempts.max(){Text("Najlepszy wynik  \(best) / \(l.quiz.count)").font(.subheadline)}
            if index<l.quiz.count {
                let q=l.quiz[index]
                Text("Pytanie \(index+1) z \(l.quiz.count)").foregroundStyle(.secondary)
                Text(q.prompt).font(.headline)
                if q.correct.count>1 {Text("Zaznacz wszystkie pasujące odpowiedzi.").font(.subheadline)}
                ForEach(q.options.indices,id:\.self){i in
                    Button{
                        guard !checked else{return}
                        if q.correct.count==1 {chosen=[i]}
                        else if chosen.contains(i){chosen.remove(i)}else{chosen.insert(i)}
                    }label:{
                        Label(q.options[i],systemImage:chosen.contains(i) ? "checkmark.circle.fill":"circle").multilineTextAlignment(.leading).frame(maxWidth:.infinity,alignment:.leading).padding(.vertical,6)
                    }.foregroundStyle(checked ? (q.correct.contains(i) ? Color.orange:Color(white:0.76)):Color.white)
                    .allowsHitTesting(!checked).accessibilityIdentifier("answer-\(i)")
                }
                if checked {
                    Text(chosen==q.correct ? "Dobrze":"Spróbuj inaczej").bold()
                    if chosen != q.correct {
                        Text(q.correct.sorted().map{q.options[$0]}.joined(separator:" • ")).foregroundStyle(.orange)
                    }
                    Text(q.explanation).lineSpacing(4)
                    Button("Wróć do rozdziału \(q.chapter)"){revisit(q.chapter-1)}
                    Button(index+1==l.quiz.count ? "Zobacz wynik":"Kolejne pytanie"){index+=1;chosen=[];checked=false}
                } else {
                    Button("Sprawdź odpowiedź"){
                        guard !checked else {return}
                        let result = score + (q.matches(chosen) ? 1:0)
                        if index+1 == l.quiz.count && !school.update(c, {$0.attempts.append(result)}) {return}
                        score=result
                        checked=true
                    }.disabled(chosen.isEmpty)
                }
            } else {
                Text("Twój wynik  \(score) / \(l.quiz.count)")
                Button("Powtórz quiz"){index=0;score=0}
            }
        }.ascendPanel()
    }
}
