import Foundation
let a=try JSONDecoder().decode(Atlas.self,from:Data(contentsOf:URL(fileURLWithPath:"Shared/base.json")))
assert(a.topics.count==78 && a.cards.count==86 && a.products.count==46)
var s=ProgressData()
let now=Date()
assert(s.tasks(a,now).map{$0.id}==["1-0","2-0","3-0"])
s.target=7
assert(s.route(a).map{$0.id}==[1,7])
s.mark("7-0",true,a,now)
assert(s.xp==0)
s.mark("1-0",true,a,now)
s.mark("1-0",true,a,now)
assert(s.xp==10 && s.tasks(a,now).first?.id=="1-0")
s.mark("1-0",false,a,now)
assert(s.xp==0)
s.target=nil
for day in 0..<182 {
 let d=Calendar.current.date(byAdding:.day,value:day,to:now)!
 for task in s.tasks(a,d){s.mark(task.id,true,a,d)}
}
assert(s.xp==2340)
let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
defer{try? FileManager.default.removeItem(at:folder)}
let _=try Disk.edit(at:folder){$0=s}
let readback=try Disk.edit(at:folder){_ in}
assert(readback.done==s.done)
var imported=ProgressData()
try imported.loadWeb(Data(#"{"start":"2026-01-01","done":{"1-0":"2026-01-01","own-123":"2026-01-01"},"targetSkill":7}"#.utf8),a)
assert(imported.xp==10 && imported.target==7)
print("OK — 182 days, 234 tasks, progression, dependency locks, import, persistence")
var sample=ProgressData()
let cal=Calendar(identifier:.gregorian)
let fixed=cal.date(from:DateComponents(year:2026,month:3,day:30,hour:12))!
func back(_ i:Int)->String {ProgressData.key(cal.date(byAdding:.day,value:-i,to:fixed)!)}
sample.done=["1-0":back(1),"1-1":back(2),"2-0":back(2),"3-0":back(7)]
let active=Activity(sample,at:fixed)
assert(active.streak==2 && active.weeklyXP==30 && active.counts==[0,0,0,0,2,1,0])
sample.done["1-2"]=back(0)
assert(Activity(sample,at:fixed).streak==3)
sample.done.removeValue(forKey:"1-0")
assert(Activity(sample,at:fixed).streak==1)
var widget=ProgressData()
widget.checkFromWidget("1-0",value:true,day:back(1),atlas:a,now:fixed)
widget.checkFromWidget("7-0",value:true,day:back(0),atlas:a,now:fixed)
assert(widget.xp==0)
widget.checkFromWidget("1-0",value:true,day:back(0),atlas:a,now:fixed)
assert(widget.xp==10)
print("OK — rolling week, streak, stale widget and out-of-plan actions")
var pathTest=ProgressData()
pathTest.target=13
assert(pathTest.focus(a,now)?.id==1)
for id in [1,7,13] {
    assert(pathTest.focus(a,now)?.id==id)
    for step in a.topic(id)!.steps { pathTest.mark(step.id,true,a,now) }
}
assert(pathTest.focus(a,now)?.id==2)
assert(s.focus(a,now)==nil)
print("OK — tracked prerequisites, goal and fallback")
for area in Set(a.topics.map(\.area)) {
    let tiers=a.tiers(in:area)
    assert(tiers.flatMap{$0}.count==a.topics.filter{$0.area==area}.count)
    for (index,row) in tiers.enumerated() {
        for t in row {
            for id in t.requires where a.topic(id)?.area==area {
                assert(tiers.prefix(index).flatMap{$0}.contains(where:{$0.id==id}))
            }
        }
    }
}
print("OK — map covers all 78 topics and places prerequisites first")
assert(Set(a.cards.map{$0.id}).count == 86)
