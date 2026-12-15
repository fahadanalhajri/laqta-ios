import Foundation
struct Offer: Codable, Identifiable, Hashable {
  let id:String; let name:String?; let name_ar:String?; let category:String?; let location:String?
  let discount_type:String?; let discount_percent:Int?; let description:String?; let description_ar:String?
  let expires_at:String?; let phone:String?; let map_url:String?; let source_url:String?; let offer_label:String?
  let logo_url:String?; let image_url:String?; let instagram_url:String?; let website_url:String?; let discount_raw:String?; let address:String?
  var title:String { name_ar ?? name ?? "عرض" }
  var program:String { discount_type ?? "أخرى" }
  var programAr:String { ["Tastahel":"تستاهل","Mazaya":"مزايا","Alsafwa":"الصفوة","Emtiyaz":"امتياز","Imtyazat":"امتيازات"][program] ?? program }
  var percentText:String { if let p=discount_percent, p>0 { return "\(p)%" }; return offer_label ?? discount_raw ?? "خصم" }
  var image:URL? { [image_url,logo_url].compactMap{$0}.first.flatMap{URL(string:$0)} }
  var hasImage:Bool { image != nil }
  var detail:String { description_ar ?? description ?? "الوصف غير مكتمل — تحقق من المصدر" }
}
enum OfferStore {
  static func load() -> [Offer] {
    guard let url=Bundle.main.url(forResource:"offers",withExtension:"json"),
          let data=try? Data(contentsOf:url),
          let offers=try? JSONDecoder().decode([Offer].self,from:data) else { return [] }
    return offers
  }
}
