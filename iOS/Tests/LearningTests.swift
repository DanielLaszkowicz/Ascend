import Foundation

@main struct LearningTests {
    @MainActor static func main() throws {
        let root=URL(fileURLWithPath:"App/Academy",isDirectory:true)
        func load<T:Decodable>(_ name:String)throws->T{
            try JSONDecoder().decode(T.self,from:Data(contentsOf:root.appendingPathComponent(name+".json")))
        }
        let catalog:Catalog=try load("index")
        let all=catalog.courses
        let paths=catalog.tracks
        let preview=CommandLine.arguments.contains("--preview")
        if !preview {
            precondition(paths.count>=5 && all.count>=30 && all.filter(\.deep).count>=5)
        }
        precondition(Set(all.map(\.id)).count==all.count)
        precondition(Set(paths.map(\.id)).count==paths.count)
        precondition(Set(catalog.insights).count>=15)
        var ids=Set<String>(),questions=0,blocks=Set<String>()
        for course in all {
            precondition(catalog.path(course) != nil)
            precondition(ids.insert(course.art).inserted,course.art)
            precondition(FileManager.default.fileExists(atPath:root.appendingPathComponent(course.art+"@3x.png").path))
            let l:Lesson=try load(course.id)
            precondition(l.chapters.count==course.count && !l.sources.isEmpty)
            precondition((3...10).contains(l.task.minutes) && l.task.minutes==course.practice)
            var words=0
            for (i,ch) in l.chapters.enumerated(){
                precondition(ch.id==course.id+"-"+String(i+1) && !ch.blocks.isEmpty)
                for b in ch.blocks {
                    precondition(blocks.insert(b.id).inserted)
                    words+=b.text.split(whereSeparator:{$0.isWhitespace}).count
                }
            }
            precondition(words==course.words && course.minutes==(words+194)/195)
            precondition((3...5).contains(l.quiz.count))
            for q in l.quiz {
                precondition(q.matches(q.correct) && !q.matches([]))
                precondition((1...l.chapters.count).contains(q.chapter))
                precondition(!q.explanation.isEmpty && q.correct.isSubset(of:Set(q.options.indices)))
                questions+=1
            }
        }
        let suite="test.learning."+UUID().uuidString
        let defaults=UserDefaults(suiteName:suite)!
        defer {defaults.removePersistentDomain(forName:suite)}
        defaults.set("waves|coat",forKey:"bookmarks")
        let a=Academy(defaults:defaults,catalog:catalog)
        let track=paths.first{$0.id=="sales"}!
        let sales=catalog.list(track.id)
        let first=sales[0]
        a.journal.goals.insert(track.id)
        let feed=a.journal.rank(catalog,seed:0)
        precondition(feed==a.journal.rank(catalog,seed:0))
        precondition(feed.first==first && Set(feed.prefix(3).map(\.track)).count==3)
        a.journal.saved.insert(first.id)
        let mark=BookmarkPosition(chapter:"sales1-1",block:"sample",fraction:0.65,progress:0.15)
        a.update(first){$0.location=mark;$0.chapters.insert(mark.chapter);$0.assigned=true;$0.attempts=[1,3]}
        let b=Academy(defaults:defaults,catalog:catalog)
        let r=b.journal.records[first.id]!
        precondition(r.location==mark && r.chapters.contains(mark.chapter) && r.assigned && r.attempts.max()==3)
        precondition(b.journal.saved.contains(first.id) && !b.journal.complete(first))
        precondition(b.journal.latest(all)==first && b.next(first)==sales[1])
        var older=r
        older.version="old"
        older.migrate(to:first)
        precondition(older.location==mark && older.attempts.isEmpty && older.previousScores?["old"]==[1,3])
        b.journal.votes[sales[1].id] = -3
        precondition(!b.journal.rank(catalog,seed:1).contains(sales[1]))
        for c in sales {b.update(c){$0.finished=Date()}}
        precondition(b.done(track)==sales.count && b.next(first)==nil && b.journal.latest(all)==nil)
        precondition(!b.journal.rank(catalog,seed:2).contains(first))
        let links:[String:String]=try load("links")
        precondition(links["waves"]=="hair1" && links.values.allSatisfy{all.map(\.id).contains($0)})
        precondition(defaults.string(forKey:"bookmarks")=="waves|coat")
        let bytes=Data("broken".utf8)
        defaults.set(bytes,forKey:"ascend.learning.v1")
        let broken=Academy(defaults:defaults,catalog:catalog)
        broken.update(first){$0.finished=Date()}
        precondition(broken.warning && defaults.data(forKey:"ascend.learning.v1")==bytes)
        print("OK",all.count,"courses",questions,"questions",blocks.count,"blocks",catalog.insights.count,"short reads")
    }
}
