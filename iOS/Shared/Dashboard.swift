import SwiftUI
import Foundation
import WidgetKit
import AppIntents

struct Snapshot: TimelineEntry {
    let date:Date
    let progress:ProgressData
    var error=false
}
enum Panel:String {
    case daily,rank,goal
}
struct Dashboard:View {
    let snap:Snapshot
    let panel:Panel
    @Environment(\.widgetFamily) private var systemFamily
    var previewSize: WidgetFamily? = nil
    var family: WidgetFamily { previewSize ?? systemFamily }
    var p:ProgressData{snap.progress}
    var level:Int{1+p.xp/100}
    var summary: MissionSummary { MissionSummary(p,.live,snap.date,error:snap.error) }
    var destination:String {
        summary.destination(goalPanel:panel == .goal,rectangular:family == .accessoryRectangular)
    }
    var content:some View {
        let summary = self.summary
        return Group {
            if summary.state == .unavailable {Text(summary.title).font(.caption)}
            else if family == .accessoryCircular {
                Gauge(value:Double(p.xp%100)/100){Text("LV") } currentValueLabel:{Text("\(level)")}.gaugeStyle(.accessoryCircular)
            } else if family == .accessoryRectangular {
                VStack(alignment:.leading){
                    Text("ASCEND  ·  \(p.xp) XP").font(.caption.bold())
                    Text(summary.next?.title ?? summary.title).font(.headline).lineLimit(2).privacySensitive()
                }
            } else {
                VStack(alignment:.leading,spacing:6) {
                    HStack {
                        Image(systemName:panel == .rank ? "flame.fill" : panel == .goal ? "scope" : "checklist")
                        Text(panel == .daily ? summary.title : panel == .rank ? "Poziom" : "Misja")
                        Spacer()
                        if panel == .daily && !summary.rows.isEmpty {Text("\(summary.rows.filter{p.done[$0.id] != nil}.count)/\(summary.rows.count)")}
                    }.font(.caption.bold()).foregroundStyle(.orange)
                    if panel == .daily {
                        if family == .systemLarge {
                            Text("Poziom \(level)   ·   \(p.xp) XP").font(.title2.bold())
                            ProgressView(value: Double(p.xp%100)/100).tint(.orange)
                            Spacer(minLength:4)
                        }
                        ForEach(summary.rows.prefix(3)){ item in
                            let done=p.done[item.id] != nil
                            Button(intent:CheckMission(item.id,value:!done,date:snap.date)){
                                HStack{
                                    Image(systemName:done ? "checkmark.circle.fill":"circle").foregroundStyle(.orange)
                                    Text(item.title).font(family == .systemLarge ? .headline : .subheadline.weight(.medium)).strikethrough(done).lineLimit(1).minimumScaleFactor(0.82)
                                    Spacer(minLength:0)
                                }.frame(maxWidth:.infinity,minHeight:family == .systemLarge ? 42 : 26,alignment:.leading).contentShape(Rectangle())
                            }.buttonStyle(.plain).privacySensitive()
                            .accessibilityLabel((done ? "Cofnij " : "Zalicz ") + item.title)
                        }
                        if family == .systemLarge {
                            Spacer(minLength:4)
                            ActivityStrip(activity:Activity(p,at:snap.date))

                        }
                    } else if panel == .rank {
                        Spacer(minLength:0)
                        ZStack {
                            Circle().stroke(.white.opacity(0.13),lineWidth:6)
                            Circle().trim(from:0,to:CGFloat(p.xp%100)/100).stroke(.orange,style:StrokeStyle(lineWidth:6,lineCap:.round)).rotationEffect(.degrees(-90))
                            Text("\(level)").font(.system(size:32,weight:.bold,design:.rounded))
                        }.frame(maxWidth:.infinity,maxHeight:78)
                        Spacer(minLength:0)
                        Text("\(p.xp) XP").font(.caption.bold()).frame(maxWidth:.infinity)
                    } else {
                        Spacer(minLength:0)
                        Text(summary.goal?.title ?? summary.title).privacySensitive().font(.headline).lineLimit(2).minimumScaleFactor(0.8)
                        Text(summary.goalAction).font(.caption).lineLimit(3).privacySensitive()
                    }
                }.frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.topLeading).foregroundStyle(.white)
            }
        }
    }
    var body:some View {
        content.widgetURL(URL(string:destination))
        .containerBackground(for:.widget){ LinearGradient(colors:[Color(white:0.17),Color(white:0.055)],startPoint:.topTrailing,endPoint:.bottomLeading) }
    }
}
