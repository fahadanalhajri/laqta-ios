import SwiftUI
struct ContentView: View {
  @State private var offers:[Offer]=OfferStore.load()
  @State private var program="الكل"; @State private var category="الكل"; @State private var query=""
  @AppStorage("savedIDs") private var savedRaw=""
  var saved:Set<String>{ Set(savedRaw.split(separator:",").map(String.init)) }
  var programs:[String]{ ["الكل"]+Array(Set(offers.map(\.programAr))).sorted() }
  var categories:[String]{ ["الكل"]+Array(Set(offers.compactMap(\.category))).sorted() }
  var filtered:[Offer]{ offers.filter{ (program=="الكل"||$0.programAr==program) && (category=="الكل"||$0.category==category) && (query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) || ($0.name ?? "").localizedCaseInsensitiveContains(query)) } }
  var body:some View{
    TabView{
      NavigationStack{
        ScrollView{
          VStack(alignment:.leading,spacing:14){
            Text("لقطة").font(.largeTitle.bold()); Text("خصومات الجهات في قطر في مكان واحد").foregroundStyle(.secondary)
            chips(programs,selection:$program); chips(categories,selection:$category)
            Text("\(filtered.count) عرض").font(.caption).foregroundStyle(.secondary)
            LazyVStack(spacing:12){ ForEach(filtered){ offer in NavigationLink(value:offer){ OfferCard(offer:offer) }.buttonStyle(.plain) } }
          }.padding()
        }
        .searchable(text:$query,prompt:"ابحث عن محل أو خصم")
        .navigationDestination(for:Offer.self){ OfferDetail(offer:$0,saved:saved.contains($0.id)){ toggle($0.id) } }
      }.tabItem{ Label("العروض",systemImage:"tag.fill") }
      NavigationStack{
        List(offers.filter{saved.contains($0.id)}){ offer in NavigationLink(value:offer){ OfferCard(offer:offer) } }
        .navigationTitle("المحفوظة والتنبيهات")
        .navigationDestination(for:Offer.self){ OfferDetail(offer:$0,saved:true){ toggle($0.id) } }
        .overlay{ if saved.isEmpty{ ContentUnavailableView("ما حفظت عروض بعد",systemImage:"bell",description:Text("احفظ عرضًا وبيظهر هنا للتنبيه قبل انتهائه عند توفر تاريخ انتهاء.")) } }
      }.tabItem{ Label("محفوظة",systemImage:"bell.fill") }
    }.tint(.green)
  }
  func chips(_ items:[String],selection:Binding<String>)->some View{
    ScrollView(.horizontal,showsIndicators:false){ HStack{ ForEach(items,id:\.self){ item in
      Button(item){ selection.wrappedValue=item }.padding(.horizontal,14).padding(.vertical,8)
      .background(selection.wrappedValue==item ? Color.green : Color.gray.opacity(0.15)).foregroundStyle(selection.wrappedValue==item ? .white : .primary).clipShape(Capsule())
    } } }
  }
  func toggle(_ id:String){ var s=saved; if s.contains(id){s.remove(id)}else{s.insert(id)}; savedRaw=s.sorted().joined(separator:",") }
}
struct OfferCard:View{ let offer:Offer; var body:some View{
  HStack(spacing:12){
    AsyncImage(url:offer.image){ img in img.resizable().scaledToFill() } placeholder:{ ZStack{ Color.green.opacity(0.12); Image(systemName:"photo").foregroundStyle(.green) } }
    .frame(width:84,height:84).clipShape(RoundedRectangle(cornerRadius:14))
    VStack(alignment:.leading,spacing:5){
      Text(offer.title).font(.headline).lineLimit(2)
      Text("\(offer.programAr) • \(offer.category ?? "عام")").font(.caption).foregroundStyle(.secondary)
      if !offer.hasImage{ Text("الصورة غير مكتملة").font(.caption2).foregroundStyle(.orange) }
      Text(offer.percentText).font(.title3.bold()).foregroundStyle(.green)
    }; Spacer()
  }.padding(10).background(Color(.secondarySystemBackground)).clipShape(RoundedRectangle(cornerRadius:16))
}}
struct OfferDetail:View{ let offer:Offer; let saved:Bool; let toggle:()->Void; var body:some View{
  ScrollView{ VStack(alignment:.leading,spacing:16){
    AsyncImage(url:offer.image){ img in img.resizable().scaledToFill() } placeholder:{ ZStack{ Color.green.opacity(0.12); VStack{ Image(systemName:"photo"); Text("الصورة غير مكتملة") } } }
    .frame(height:240).frame(maxWidth:.infinity).clipped().clipShape(RoundedRectangle(cornerRadius:18))
    Text(offer.title).font(.title.bold()); Text("\(offer.programAr) — \(offer.percentText)").font(.title3.bold()).foregroundStyle(.green)
    row("الفئة",offer.category); row("الموقع/الفروع",offer.address ?? offer.location); row("الشروط والمعلومات",offer.detail); row("تاريخ الانتهاء",offer.expires_at ?? "غير مذكور في المصدر")
    HStack{
      if let p=offer.phone, let u=URL(string:"tel:\\(p.filter{$0.isNumber || $0=="+"})"){ Link("اتصال",destination:u) }
      if let p=offer.phone, let u=URL(string:"https://wa.me/\\(p.filter{$0.isNumber})"){ Link("واتساب",destination:u) }
      if let m=offer.map_url, let u=URL(string:m){ Link("الاتجاهات",destination:u) }
      else if let q=(offer.address ?? offer.location)?.addingPercentEncoding(withAllowedCharacters:.urlQueryAllowed), let u=URL(string:"https://maps.apple.com/?q=\\(q)"){ Link("الاتجاهات",destination:u) }
    }.buttonStyle(.borderedProminent)
    Button(saved ? "إزالة من المحفوظة" : "حفظ وتنبيه"){ toggle() }.buttonStyle(.bordered)
    if let s=offer.source_url, let u=URL(string:s){ Link("المصدر الرسمي",destination:u).font(.caption) }
  }.padding() }.navigationTitle("تفاصيل العرض")
 }
 func row(_ t:String,_ v:String?)->some View{ VStack(alignment:.leading,spacing:4){ Text(t).font(.headline); Text(v ?? "غير مذكور").foregroundStyle(.secondary) } }
}
