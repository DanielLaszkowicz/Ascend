import Foundation
import AppIntents
import WidgetKit

struct CheckMission: AppIntent {
    static var title: LocalizedStringResource = "Zmień stan kroku"
    static var openAppWhenRun: Bool = false
    @Parameter(title: "Krok") var step: String
    @Parameter(title: "Ukończony") var value: Bool
    @Parameter(title: "Dzień") var day: String
    init(){}
    init(_ id:String, value:Bool,date:Date){
        self.step=id
        self.value=value
        self.day=ProgressData.key(date)
    }
    func perform() async throws -> some IntentResult {
        let now=Date()
        _ = try Disk.run { $0.checkFromWidget(step,value:value,day:day,atlas:.live,now:now) }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
