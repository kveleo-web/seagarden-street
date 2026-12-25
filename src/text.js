// Sea Garden — kétnyelvű szövegek (HU / EN)
// draft: true  -> vázlat, kis tompa sárga pöttyel a buborék jobb felső sarkában (Virág átírja a saját hangjára)
// draft: false -> UI, bolt-/polcfelirat, német szöveg, vagy hangulatmorzsa
// Szabály: nincs terapeuta-hang, nincs kiírt tanulság, nincs "pár/párja".

export const TEXT = {
  // --- UI / Menü (nem vázlat) ---
  title: ["Sea Garden", "Sea Garden"],
  subtitle: ["1. fejezet · őszi hétfő, 1988 / ma", "Chapter 1 · autumn Monday, 1988 / now"],
  menu_start: ["Indítás", "Start"],
  menu_scenes: ["Jelenetek", "Scenes"],
  menu_options: ["Beállítások", "Options"],
  menu_back: ["Vissza", "Back"],
  menu_resume: ["Folytatás", "Resume"],
  menu_restart: ["Főmenü", "Title"],

  opt_lang: ["Nyelv", "Language"],
  opt_lang_hu: ["Magyar", "Hungarian"],
  opt_lang_en: ["Angol", "English"],
  opt_vol: ["Hangerő", "Volume"],
  opt_tempo: ["Szövegtempó", "Text speed"],
  opt_tempo_0: ["Lassú", "Slow"],
  opt_tempo_1: ["Közepes", "Normal"],
  opt_tempo_2: ["Gyors", "Fast"],

  sc_lakas: ["Lakás · reggel", "Apartment · morning"],
  sc_utca: ["Utca · BOMIDO", "Street · BOMIDO"],
  sc_iroda: ["Iroda · hétfő", "Office · Monday"],
  sc_kantin: ["Kantin · ebéd", "Canteen · lunch"],
  sc_flida: ["FLIDA · 1988", "FLIDA · 1988"],
  sc_ovi: ["Óvoda · 1988", "Kindergarten · 1988"],
  sc_konyha: ["Konyha · 1988 este", "Kitchen · 1988 evening"],
  sc_bomido: ["BOMIDO · este", "BOMIDO · evening"],
  sc_lakas_este: ["Lakás · este", "Apartment · evening"],
  sc_intermezzo: ["Lift · Badacsony 1987", "Elevator · Badacsony 1987"],

  hint_walk: ["← → séta · Space / kattintás: néz", "← → walk · Space / click: interact"],
  hint_talk: ["Space: megszólalsz · ← →: elfordulsz", "Space: speak up · ← →: turn away"],
  hint_next: ["Space / kattintás", "Space / click"],
  hint_pause: ["Esc: menü", "Esc: menu"],
  hint_exit_right: ["Jobbra →", "Right →"],
  hint_enter_bomido: ["Space: bemegy", "Space: go in"],
  end_line: ["1. fejezet · vége", "Chapter 1 · end"],
  end_sub: ["(A tompa sárga pöttyös mondatok vázlatok Virág saját hangjához.)", "(Muted gold dots mark draft lines for Virag's own voice.)"],

  // --- Reggel: lakás ---
  l_piano1: ["Hét éve nem nyitottam ki a fedelét.", "Seven years since I last lifted the lid."],
  l_piano2: ["Poros, mégis mindig itt kezdődik a reggel.", "Dusty, and still the first thing I pass."],
  l_perfume1: ["Fél üveg. Sós kókusz.", "Half a bottle. Salted coconut."],
  l_perfume2: ["Nem vettem meg az Angelt akkor se.", "I never did buy the Angel back then."],
  l_t1: ["Megint hétfő?", "Monday again?"],
  l_b1: ["Aha. Esik.", "Yeah. Raining."],
  l_t2: ["Ne késs el. Este meg itt leszek.", "Don't be late. I'll be around tonight."],
  l_t_p3_1: ["Korán jöttél.", "You're back early."],
  l_b_p3_1: ["Megálltam a bolt előtt. Aztán hazajöttem.", "Stopped outside the shop. Then came home."],
  l_t_p3_2: ["Oké. A tea még meleg.", "Okay. The tea's still warm."],
  l_b_p3_2: ["Maradjunk így egy kicsit.", "Let's just stay here a bit."],
  l_door_locked: ["Kint szakad. De indulni kell.", "It's pouring outside. Time to go."],

  // --- Reggel: utca, BOMIDO kirakat ---
  u_echo_1: ["Egy pillanatra mintha más üveg lett volna.", "For a second it looked like a different window."],
  u_echo_2: ["Már csak parfümök. Nem az a bolt.", "Just perfume now. Not that shop."],
  u_shutter: ["Hétfő reggel még le van húzva.", "Still shuttered on Monday morning."],
  u_go: ["A buszhoz kell mennem.", "I need to catch the bus."],

  // --- Iroda · hétfő (átírt kollégák: Marci, Nóra, Klára) ---
  i_win: ["A szemközti iroda már alig látszik a ködben.", "You can barely make out the next building in the fog."],
  i_nora_1: ["Beírtam AI-ba, hogy ossza be a napomat percre pontosan.", "Asked the AI to block my day down to the minute."],
  i_nora_2: ["Ha egy szünet elcsúszik, újratervezi az ebédet is. Elég… hatékony.", "If one break slips, it reschedules lunch too. Pretty… efficient."],
  i_nora_b: ["És ha csak leülnél?", "What if you just sat down for a bit?"],
  i_nora_3: ["Haha, az nincs a táblázatban.", "Haha, that's not on the sheet."],

  i_klara_1: ["Nézd a mai profilképemet. Ez adja a lendületet a héthez.", "Look at today's headshot. Keeps me motivated for the week."],
  i_klara_2: ["Minden reggel generálok egy újat, szuper lesz.", "I generate a new one every morning, feels great."],
  i_klara_b: ["Jól áll a fény.", "The lighting's nice."],

  i_marci_1: ["Átírtad a footert a HTML-es toolban?", "Did you touch the footer on my HTML tool?"],
  i_marci_2: ["Mert ha valaki leveszi a nevemet, lekapcsol az egész app.", "Because if anyone removes my name, the whole app locks up."],
  i_marci_3: ["Így legalább senki nem piszkál bele.", "That way nobody messes with it."],
  i_marci_4: ["Már úgyis mindent agenttel írunk, csak a rend kedvéért.", "We're building everything with agents anyway, just keeping order."],
  i_marci_b_pause: ["Marci, csak a dátumot frissítettem. Nem kell zárni.", "Marci, I only bumped the date. No need to lock it."],
  i_marci_b_sharp: ["Hagyjuk már ezt a footeres cirkuszt, csak működjön!", "Stop with the footer stunt already, just make it work!"],
  i_marci_after_ok: ["…Ja. Oké. Akkor jó.", "…Oh. Okay. Fine then."],
  i_marci_after_sharp: ["…Nem akartam rád kiabálni. De tényleg leállt.", "…Didn't mean to snap. It really did lock me out."],
  i_marci_after_silent: ["Na, mindegy. Szólj, ha fut a gomb.", "Whatever. Let me know if the button works."],
  i_marci_reply_sharp: ["Jó. Nem kell egyből üvölteni.", "Alright. No need to bite my head off."],

  // --- Átcsúszás ---
  tr_empty: ["", ""],

  // --- FLIDA, 1988 ---
  f_ablak: ["Kint még mindig esik.", "It's still raining outside."],
  f_kosar: ["Ez a kosár majdnem akkora, mint én.", "This basket is almost as big as me."],
  f_c1: ["Erdbeer-Schaumbad", "Erdbeer-Schaumbad"],
  f_c2: ["Kamillen-Handcreme", "Kamillen-Handcreme"],
  f_c3: ["Haarspray extra stark", "Haarspray extra stark"],
  f_p1: ["Ezen eper van.", "This one has strawberries on it."],
  f_p2: ["Ez virágos.", "This one has flowers on it."],
  f_p3: ["Ez nagyon csillog.", "This one is really shiny."],
  f_a1: ["Bluem, gyere, nézd, krémek!", "Bluem, come look, creams!"],
  f_a2: ["Melyik lehet a kipróbálós?", "Which one is the tester?"],
  f_a3: ["Talán ez. Ez már ki van bontva.", "Maybe this one. It's already open."],
  f_o1: ["Halt! Was machen Sie da?", "Halt! Was machen Sie da?"],
  f_a4: ["Entschuldigung, ich suche nur den Tester.", "Entschuldigung, ich suche nur den Tester."],
  f_o2: ["Das ist kein Tester. Das ist Ware.", "Das ist kein Tester. Das ist Ware."],
  f_a5: ["Oh. Das wusste ich nicht. Entschuldigung.", "Oh. Das wusste ich nicht. Entschuldigung."],
  f_o3: ["Die Tester stehen dort drüben.", "Die Tester stehen dort drüben."],

  // --- Ovi, 1988 ---
  o_1: ["Na, ki mit csinált a hosszú hétvégén?", "So, what did everyone do over the long weekend?"],
  o_2: ["Mi a mamánál voltunk. Volt torta.", "We went to Grandma's. There was cake."],
  o_3: ["És te, Bluem?", "And you, Bluem?"],
  o_4: ["Ausztriában voltunk. Egy nagy boltban.", "We were in Austria. In a big shop."],
  o_5: ["És odajött egy bácsi. Egy őr.", "And a man came over. A guard."],
  o_6: ["Miért?", "Why?"],
  o_7: ["Mert a magyarok lopni akarnak.", "Because Hungarians want to steal."],
  o_8: ["Akkor ti loptatok!", "So you stole stuff!"],
  o_z1: ["Bluemék loptak!", "Bluem's family stole stuff!"],
  o_z2: ["Elvitte őket a rendőr?", "Did the police take them away?"],
  o_z3: ["Lopni nem szabad.", "You're not allowed to steal."],
  o_z4: ["Az én apukám sose lop.", "My dad never steals."],
  o_z5: ["Csend legyen, gyerekek.", "Quiet, children."],
  o_z6: ["Bluemék tolvajok.", "Bluem's family are thieves."],
  o_nem: ["Nem, mi…", "No, we…"],
  o_jo1: ["Nem loptunk! Anya csak ki akarta próbálni a krémet.", "We didn't steal! Mom just wanted to try the cream."],
  o_jo2: ["Nem lehetett tudni, melyik a kipróbálós.", "You couldn't tell which one was the tester."],
  o_jo3: ["Á, a teszter. Azt tényleg nehéz megtalálni.", "Ah, the tester. Those really are hard to find."],
  o_jo4: ["Aha.", "Oh."],
  o_rossz: ["Na jó. Mindenki mosson kezet, jön az ebéd.", "All right. Everyone wash your hands, lunch is coming."],

  // --- Otthon, 1988 este ---
  h_asztal: ["Uborkasaláta.", "Cucumber salad."],
  h_1: ["Na, mi volt ma az oviban?", "So, how was kindergarten today?"],
  h_2: ["Elmeséltem a boltot.", "I told them about the shop."],
  h_3: ["És mit mondtál?", "And what did you say?"],
  h_4: ["Hogy lopni akartunk.", "That we wanted to steal."],
  h_5: ["Tessék?", "Excuse me?"],
  h_z1: ["Bluem, ilyet nem mondunk.", "Bluem, we don't say things like that."],
  h_z2: ["Mit fognak gondolni rólunk?", "What will they think of us?"],
  h_z3: ["Az óvónéni is hallotta?", "Did your teacher hear it too?"],
  h_z4: ["Jaj, istenem.", "Oh, God."],
  h_nem: ["De…", "But…"],
  h_jo1: ["Rosszul mondtam. Nem loptunk.", "I said it wrong. We didn't steal."],
  h_jo2: ["Csak nem tudtuk, melyik a kipróbálós.", "We just didn't know which one was the tester."],
  h_jo3: ["…Igen. Pontosan így volt.", "…Yes. That's exactly what happened."],
  h_r1: ["Kicsim, figyelj rám. Mi nem lopni akartunk.", "Sweetheart, listen to me. We didn't want to steal."],
  h_r2: ["Csak nem találtuk a tesztert. Érted?", "We just couldn't find the tester. Do you understand?"],
  h_r3: ["Igen.", "Yes."],

  // --- BOMIDO este (1. feloldás rövid, életszerű váltás az eladóval) ---
  b_c1: ["Segíthetek, vagy csak nézelődsz?", "Can I help you, or just looking?"],
  b_c2: ["A bontatlan dobozokat ne nyisd ki, lécci.", "Please don't open the sealed boxes."],
  b_p1_ok: ["Nyugi, ez a teszter. Köszi.", "It's fine, this one's the tester. Thanks."],
  b_p1_sharp: ["Látom, melyik a teszter, nem most jöttem.", "I can read the tester label, thanks."],
  b_c_ok: ["Persze, nyugodtan próbáld ki.", "Sure, go right ahead."],
  b_c_sharp: ["Oké, csak szóltam.", "Okay, just saying."],

  // --- 1987 Badacsony intermezzo ---
  bada_murmur: ["…forma-1…", "…Formula 1…"],
  lift_beep: ["*csipp*", "*beep*"],
};

const NON_DRAFT_PREFIX = /^(title|subtitle|menu_|opt_|sc_|hint_|end_|tr_|f_c[123]|f_o[123]|f_a[45]|lift_beep)/;

export function getText(key, lang = "hu") {
  const entry = TEXT[key];
  if (!entry) return key;
  return entry[lang === "en" ? 1 : 0];
}

export function isDraft(key) {
  return !NON_DRAFT_PREFIX.test(key);
}
