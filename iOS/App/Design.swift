import SwiftUI

enum AscendDesign {
    static func rgb(_ v:Int)->Color {
        Color(red:Double(v>>16)/255,green:Double((v>>8)&255)/255,blue:Double(v&255)/255)
    }
    static let background=Color.black, surface=rgb(0x101012), secondary=rgb(0x151518), raised=rgb(0x1B1B1F)
    static let text=rgb(0xF5F5F7), detail=rgb(0xB8B8C0), muted=rgb(0x96969F)
    static let accent=rgb(0xF59D43), line=Color.white.opacity(0.08)
    static let success=rgb(0x8CB39A), warning=rgb(0xE9B969), error=rgb(0xF38F8F)
    static let categories=["Wygląd","Styl","Kariera","Relacje","Forma","Zdrowie","Osobiste"]
    static func ink(_ name:String)->Color {
        switch name {
        case "Wygląd":rgb(0xB39BC5)
        case "Styl":rgb(0x83B3A4)
        case "Kariera":rgb(0xD4A55C)
        case "Relacje":rgb(0xC68D79)
        case "Forma":rgb(0x83A7C6)
        case "Zdrowie":success
        default:detail
        }
    }
    static let title=Font.largeTitle.bold(), feature=Font.system(.title,weight:.semibold)
    static let section=Font.system(.title2,weight:.semibold), row=Font.system(.body,weight:.medium)
    static let meta=Font.system(.caption,weight:.semibold)
    static let inset:CGFloat=18, padding:CGFloat=20, gap:CGFloat=16, sectionGap:CGFloat=24
    static let radius:CGFloat=22, hero:CGFloat=24, hit:CGFloat=44
    static let motion=Animation.easeInOut(duration:0.2)
}
typealias DS=AscendDesign

extension View {
    func editorialSurface(_ color:Color=DS.surface,radius:CGFloat=DS.radius)->some View {
        let shape=RoundedRectangle(cornerRadius:radius,style:.continuous)
        return background(color,in:shape).overlay(shape.strokeBorder(DS.line,lineWidth:1))
    }
}
struct Monogram:View {
    let name:String
    var body:some View {
        Text(name.split(separator:" ").prefix(2).map{String($0.prefix(1))}.joined().uppercased())
            .font(.system(size:17,weight:.semibold)).foregroundStyle(DS.text).frame(width:46,height:46)
            .background(DS.raised,in:Circle()).overlay(Circle().strokeBorder(DS.line))
    }
}

extension View {
    @ViewBuilder func plannerScrollEdge()->some View {
        if #available(iOS 26.0,*) {
            scrollEdgeEffectStyle(.hard,for:.bottom)
        } else {
            toolbarBackground(.visible,for:.tabBar)
        }
    }
}
