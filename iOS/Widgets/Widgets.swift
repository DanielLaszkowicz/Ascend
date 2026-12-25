import SwiftUI
import Foundation
import WidgetKit
import AppIntents

struct ClockProvider:TimelineProvider {
    func placeholder(in context:Context)->Snapshot { Snapshot(date:Date(),progress:ProgressData()) }
    func read()->Snapshot{
        do{return Snapshot(date:Date(),progress:try Disk.run(),error:Atlas.live.topics.isEmpty)}
        catch{return Snapshot(date:Date(),progress:ProgressData(),error:true)}
    }
    func getSnapshot(in context:Context,completion:@escaping(Snapshot)->Void){completion(read())}
    func getTimeline(in context:Context,completion:@escaping(Timeline<Snapshot>)->Void){
        let now=read()
        let midnight=Calendar.current.date(byAdding:.day,value:1,to:Calendar.current.startOfDay(for:now.date))!
        completion(Timeline(entries:[now],policy:.after(min(midnight,now.date.addingTimeInterval(1800)))))
    }
}
struct DayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind:"pl.danny.ascending.daily",provider:ClockProvider()) { entry in
            Dashboard(snap:entry,panel:.daily)
        }
        .configurationDisplayName("Misje na dziś")
        .description("Odznaczaj kroki misji i sprawdzaj serię ostatnich siedmiu dni.")
        .supportedFamilies([.systemMedium,.systemLarge,.accessoryRectangular])
    }
}
struct RankWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind:"pl.danny.ascending.rank",provider:ClockProvider()) { entry in
            Dashboard(snap:entry,panel:.rank)
        }
        .configurationDisplayName("Poziom i XP")
        .description("Sprawdź, ile brakuje do kolejnego poziomu.")
        .supportedFamilies([.systemSmall,.accessoryCircular])
    }
}
struct GoalWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind:"pl.danny.ascending.goal",provider:ClockProvider()) { entry in
            Dashboard(snap:entry,panel:.goal)
        }
        .configurationDisplayName("Aktywna misja")
        .description("Otwórz najbliższy krok na drodze do celu.")
        .supportedFamilies([.systemSmall,.systemMedium])
    }
}
@main
struct AscendBundle:WidgetBundle {
    var body:some Widget {
        DayWidget()
        RankWidget()
        GoalWidget()
    }
}
