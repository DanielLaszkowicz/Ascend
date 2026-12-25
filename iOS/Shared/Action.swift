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
        defer { WidgetCenter.shared.reloadAllTimelines() }
        _ = try Disk.run {
            guard $0.checkFromWidget(step,value:value,day:day,atlas:.live,now:Date()) else {
                throw OutdatedMission()
            }
        }
        return .result()
    }
}

private struct OutdatedMission: LocalizedError {
    var errorDescription: String? { "Misja jest nieaktualna. Sprawdź Dzisiaj." }
}
