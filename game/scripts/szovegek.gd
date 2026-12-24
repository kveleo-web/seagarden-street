class_name Sz
extends RefCounted
# A demó szövegei, magyarul és angolul.
# VÁZLAT: minden párbeszédsor Claude vázlata Virág jegyzete alapján (docs/fejezetek/01-ovi-1988.md).
# Bluem mondatait Virág írja át a saját hangján; a játékban halk jel mutatja, hogy vázlat.
# A német mondatok a gyerek fülének idegenek, ezért mindkét nyelven németül maradnak.

const T := {
	# menü
	"alcim": ["1. fejezet · demó", "Chapter 1 · demo"],
	"inditas": ["Indítás", "Start"],
	"beall": ["Beállítások", "Settings"],
	"kilepes": ["Kilépés", "Quit"],
	"folytatas": ["Folytatás", "Resume"],
	"fomenu": ["Vissza a címképhez", "Back to title"],
	"nyelv": ["Nyelv", "Language"],
	"nyelv_ertek": ["Magyar", "English"],
	"hangero": ["Hangerő", "Volume"],
	"tempo": ["Szövegtempó", "Text speed"],
	"tempo0": ["lassú", "slow"],
	"tempo1": ["közepes", "medium"],
	"tempo2": ["gyors", "fast"],
	"teljes": ["Teljes képernyő", "Fullscreen"],
	"be": ["be", "on"],
	"ki": ["ki", "off"],
	"vissza": ["Vissza", "Back"],
	"vazlat": ["vázlat", "draft"],
	# súgók (billentyű / kontroller)
	"sug_seta_k": ["Nyilak: séta    Space: megnéz", "Arrows: walk    Space: look"],
	"sug_seta_p": ["Kar: séta    A: megnéz", "Stick: walk    A: look"],
	"sug_szolj_k": ["Space: megszólal", "Space: speak up"],
	"sug_szolj_p": ["A: megszólal", "A: speak up"],
	"sug_bemegy_k": ["Space: bemegy", "Space: go in"],
	"sug_bemegy_p": ["A: bemegy", "A: go in"],
	"sug_tovabb_k": ["Space: tovább", "Space: continue"],
	"sug_tovabb_p": ["A: tovább", "A: continue"],
	"vege1": ["Az 1. fejezet demója itt véget ér.", "This is where the Chapter 1 demo ends."],
	# FLIDA
	"f_ablak": ["Kint még mindig esik.", "It's still raining outside."],
	"f_kosar": ["Ez a kosár majdnem akkora, mint én.", "This basket is almost as big as me."],
	"f_polc1": ["Ezen eper van.", "This one has strawberries on it."],
	"f_polc2": ["Ez virágos.", "This one has flowers on it."],
	"f_polc3": ["Ez nagyon csillog.", "This one is really shiny."],
	"f_c1": ["Erdbeer-Schaumbad", "Erdbeer-Schaumbad"],
	"f_c2": ["Kamillen-Handcreme", "Kamillen-Handcreme"],
	"f_c3": ["Haarspray extra stark", "Haarspray extra stark"],
	"f_a1": ["Bluem, gyere, nézd, krémek!", "Bluem, come look, creams!"],
	"f_a2": ["Melyik lehet a kipróbálós?", "Which one is the tester?"],
	"f_a3": ["Talán ez. Ez már ki van bontva.", "Maybe this one. It's already open."],
	"f_o1": ["Halt! Was machen Sie da?", "Halt! Was machen Sie da?"],
	"f_a4": ["Entschuldigung, ich suche nur den Tester.", "Entschuldigung, ich suche nur den Tester."],
	"f_o2": ["Das ist kein Tester. Das ist Ware.", "Das ist kein Tester. Das ist Ware."],
	"f_a5": ["Oh. Das wusste ich nicht. Entschuldigung.", "Oh. Das wusste ich nicht. Entschuldigung."],
	"f_o3": ["Die Tester stehen dort drüben.", "Die Tester stehen dort drüben."],
	# ovi
	"o_1": ["Na, ki mit csinált a hosszú hétvégén?", "So, what did everyone do over the long weekend?"],
	"o_2": ["Mi a mamánál voltunk. Volt torta.", "We went to Grandma's. There was cake."],
	"o_3": ["És te, Bluem?", "And you, Bluem?"],
	"o_4": ["Ausztriában voltunk. Egy nagy boltban.", "We were in Austria. In a big shop."],
	"o_5": ["És odajött egy bácsi. Egy őr.", "And a man came over. A guard."],
	"o_6": ["Miért?", "Why?"],
	"o_7": ["Mert a magyarok lopni akarnak.", "Because Hungarians want to steal."],
	"o_8": ["Akkor ti loptatok!", "So you stole stuff!"],
	"o_z1": ["Bluemék loptak!", "Bluem's family stole stuff!"],
	"o_z2": ["Elvitte őket a rendőr?", "Did the police take them away?"],
	"o_z3": ["Lopni nem szabad.", "You're not allowed to steal."],
	"o_z4": ["Az én apukám sose lop.", "My dad never steals."],
	"o_z5": ["Csend legyen, gyerekek.", "Quiet, children."],
	"o_z6": ["Bluemék tolvajok.", "Bluem's family are thieves."],
	"o_nem": ["Nem, mi…", "No, we…"],
	"o_jo1": ["Nem loptunk! Anya csak ki akarta próbálni a krémet.", "We didn't steal! Mom just wanted to try the cream."],
	"o_jo2": ["Nem lehetett tudni, melyik a kipróbálós.", "You couldn't tell which one was the tester."],
	"o_jo3": ["Á, a teszter. Azt tényleg nehéz megtalálni.", "Ah, the tester. Those really are hard to find."],
	"o_jo4": ["Aha.", "Oh."],
	"o_rossz": ["Na jó. Mindenki mosson kezet, jön az ebéd.", "All right. Everyone wash your hands, lunch is coming."],
	# otthon
	"h_asztal": ["Uborkasaláta.", "Cucumber salad."],
	"h_1": ["Na, mi volt ma az oviban?", "So, how was kindergarten today?"],
	"h_2": ["Elmeséltem a boltot.", "I told them about the shop."],
	"h_3": ["És mit mondtál?", "And what did you say?"],
	"h_4": ["Hogy lopni akartunk.", "That we wanted to steal."],
	"h_5": ["Tessék?", "Excuse me?"],
	"h_z1": ["Bluem, ilyet nem mondunk.", "Bluem, we don't say things like that."],
	"h_z2": ["Mit fognak gondolni rólunk?", "What will they think of us?"],
	"h_z3": ["Az óvónéni is hallotta?", "Did your teacher hear it too?"],
	"h_z4": ["Jaj, istenem.", "Oh, God."],
	"h_nem": ["De…", "But…"],
	"h_jo1": ["Rosszul mondtam. Nem loptunk.", "I said it wrong. We didn't steal."],
	"h_jo2": ["Csak nem tudtuk, melyik a kipróbálós.", "We just didn't know which one was the tester."],
	"h_jo3": ["…Igen. Pontosan így volt.", "…Yes. That's exactly what happened."],
	"h_r1": ["Kicsim, figyelj rám. Mi nem lopni akartunk.", "Sweetheart, listen to me. We didn't want to steal."],
	"h_r2": ["Csak nem találtuk a tesztert. Érted?", "We just couldn't find the tester. Do you understand?"],
	"h_r3": ["Igen.", "Yes."],
}

static func t(kulcs: String, nyelv: String) -> String:
	if not T.has(kulcs):
		return kulcs
	return T[kulcs][1 if nyelv == "en" else 0]
