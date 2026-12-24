import SwiftUI

struct HealthEntry:Decodable,Identifiable {
    let group:Int
    let title,tag,price,product,plus,minus,ask,market:String
    let sources:[String]
    var id:String {title}
    static let all:[Self] = {
        guard let url=Bundle.main.url(forResource:"health",withExtension:"json"),
              let data=try? Data(contentsOf:url),let rows=try? JSONDecoder().decode([Self].self,from:data) else{return []}
        return rows
    }()
    var color:Color {.orange}
    var icon:String {["cross.case.fill","leaf.fill","pills.fill"][group]}
}
struct HealthHub:View {
    @EnvironmentObject var school:Academy
    @State private var group=0
    @State private var query=""
    @State private var searching=false
    @FocusState private var focused:Bool
    @State private var selected:HealthEntry?
    @AppStorage("healthQuestions") var saved=""
    var body:some View {
        let ids=saved.split(separator:"|").map(String.init)
        let items=HealthEntry.all.filter{entry in
            if !query.isEmpty {return [entry.title,entry.product,entry.tag].joined(separator:" ").localizedCaseInsensitiveContains(query)}
            return group==3 ? ids.contains(entry.id) : entry.group==group
        }
        VStack(alignment:.leading,spacing:10) {
            PageHeader(title:"Zdrowie"){
                if let t=school.catalog.tracks.first(where:{$0.id=="lift"}){
                    NavigationLink{Curriculum(t:t)}label:{Image(systemName:"book").headerIcon()}.accessibilityLabel(t.title)
                }
                Button{
                    searching.toggle()
                    if !searching { query="" }
                }label:{Image(systemName:searching ? "xmark":"magnifyingglass").headerIcon()}
                .accessibilityLabel(searching ? "Zamknij wyszukiwanie":"Szukaj")
            }
            if searching {
                TextField("Badanie, lek lub suplement",text:$query).focused($focused)
                    .padding(12).background(Color(white:0.11),in:Capsule()).padding(.horizontal,20)
                    .onAppear{focused=true}
            }
            if query.isEmpty {CategoryBar(names:["Badania","Suplementy","Leki","Pytania"],group:$group)}
            if items.isEmpty {
                ContentUnavailableView(group==3 && query.isEmpty ? "Lista na wizytę" : "Brak wyników",systemImage:"text.bubble",description:Text(query.isEmpty ? "Otwórz kartę i zapisz pytanie do omówienia." : "Wpisz nazwę produktu lub substancji."))
            } else {
                ScrollView {
                    LazyVStack(alignment:.leading,spacing:0) {
                        Text(!query.isEmpty ? "Wyniki ze wszystkich kategorii" : ["Najpierw sprawdź bilans NFZ. Ceny prywatne dotyczą Łodzi.","Przykłady z polskich aptek. Sprawdź preparaty, które już przyjmujesz.","Wyłącznie na receptę. Wybór i zmianę leczenia omów z lekarzem.","Do omówienia na wizycie"][group]).textCase(nil).font(.subheadline).foregroundStyle(.secondary).padding(.vertical,12)
                        ForEach(items){item in
                            Button{selected=item}label:{
                                HStack(spacing:12) {
                                    Image(systemName:item.icon).foregroundStyle(item.color).frame(width:40,height:44).background(item.color.opacity(0.16),in:RoundedRectangle(cornerRadius:13))
                                    VStack(alignment:.leading,spacing:4){
                                        Text(item.title).font(.headline)
                                        Text(group==3 && query.isEmpty ? item.ask:item.tag).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength:0)
                                    if group != 3 {Text(item.price).font(.caption.bold().monospacedDigit()).foregroundStyle(item.color).fixedSize(horizontal:true,vertical:false)}
                                    Image(systemName:"chevron.right").font(.caption2).foregroundStyle(.tertiary)
                                }.padding(.vertical,6).contentShape(Rectangle())
                            }.buttonStyle(.plain).accessibilityIdentifier("health-"+item.title)
                            Divider().padding(.leading,52)
                        }
                        Text("Polska · 22.12.2026\nCeny orientacyjne bez promocji i ewentualnej opłaty za pobranie. Stany aptek i odpłatność mogą się zmienić.").padding(.bottom,55)
                            .font(.footnote).foregroundStyle(.secondary).padding(.top,16)
                    }.padding(.horizontal,20)
                }.id(group).scrollDismissesKeyboard(.immediately)
            }
        }.toolbar(.hidden,for:.navigationBar)
        .sheet(item:$selected){entry in HealthDetail(item:entry,saved:$saved)}
    }
}
struct HealthDetail:View {
    let item:HealthEntry
    @Binding var saved:String
    @Environment(\.dismiss) var dismiss
    var body:some View {
        let ids=saved.split(separator:"|").map(String.init)
        let on=ids.contains(item.id)
        NavigationStack {
            ScrollView {
                VStack(alignment:.leading,spacing:18){
                    Label(item.tag,systemImage:item.icon).foregroundStyle(item.color).font(.subheadline.bold())
                    Text(item.title).font(.system(.largeTitle,design:.serif,weight:.bold))
                    VStack(alignment:.leading,spacing:8) {
                        Text(item.product).font(.headline)
                        Text(item.price).font(.title2.bold()).foregroundStyle(item.color)
                        Text(item.group==0 ? "Cena orientacyjna · Łódź lub program NFZ" : item.group==1 ? "Suplement diety · cena za opakowanie" : "Na receptę · cena za opakowanie. Refundacja zależy od uprawnień. Moc identyfikuje produkt i nie jest zaleceniem dawkowania.").font(.footnote).foregroundStyle(.secondary)
                    }.ascendPanel()
                    block(item.group==0 ? "Co sprawdza" : "Możliwe korzyści",item.plus,"plus.circle",.mint)
                    block(item.group==0 ? "Ograniczenia" : "Ryzyko i ograniczenia",item.minus,"exclamationmark.triangle",.orange)
                    block("Do omówienia",item.ask,"text.bubble",.secondary)
                    Button(on ? "Usuń z pytań" : "Zapisz na wizytę",systemImage:on ? "checkmark":"plus"){
                        saved=(on ? ids.filter{$0 != item.id}:ids+[item.id]).joined(separator:"|")
                    }.buttonStyle(.bordered).controlSize(.large)
                    Divider()
                    DisclosureGroup("Źródła i ceny · 22.12.2026"){
                    ForEach([item.market]+item.sources.filter{$0 != item.market},id:\.self){link in
                        if let url=URL(string:link){ Link(destination:url){Label(url.host() ?? link,systemImage:"arrow.up.right.square")} }
                    }
                    }
                }.padding(22)
            }.toolbar{ToolbarItem(placement:.cancellationAction){Button("Zamknij",systemImage:"xmark"){dismiss()}}}
        }.presentationDragIndicator(.visible)
    }
    func block(_ title:String,_ text:String,_ icon:String,_ color:Color)->some View {
        VStack(alignment:.leading,spacing:7){
            Label(title,systemImage:icon).font(.headline).foregroundStyle(color)
            Text(text).lineSpacing(4)
        }
    }
}
