// Sea Garden — kétnyelvű, játékos, szájbarágásmentes szövegek (HU / EN)
// Szabály: sehol ne legyen szájbarágós; ne mesélj, mutass!
// draft: true  -> vázlat, kis tompa sárga pöttyel a buborék jobb felső sarkában
// draft: false -> UI, bolt-/polcfelirat, német szöveg, vagy hangulatmorzsa

export const TEXT = {
  // --- UI / Menü ---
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

  hint_walk: ["← → séta · Space / kattintás", "← → walk · Space / click"],
  hint_talk: ["Space: szól · ← →: elfordul", "Space: speak · ← →: turn away"],
  hint_next: ["Space / kattintás", "Space / click"],
  hint_pause: ["Esc: menü", "Esc: menu"],
  hint_kantin: ["Space / kattintás: falat", "Space / click: bite"],
  hint_drive: ["→ / Space: gáz · ↑: duda", "→ / Space: drive · ↑: horn"],
  hint_flida_tray: ["← → / kattintás: tégely", "← → / click: jar"],
  hint_focus: ["Space: fókusz", "Space: focus"],
  hint_rest: ["Space: pihenés", "Space: rest"],
  hint_fs_close: ["Esc / Vissza: kilépés", "Esc / Back: close"],
  hint_fs_piano: ["1–8 / kattintás: billentyű · Esc: vissza", "1–8 / click: keys · Esc: back"],
  hint_fs_focus: ["← → / kattintás: fókusz · Esc: vissza", "← → / click: focus · Esc: back"],
  hint_fs_click: ["Kattintás / Space · Esc: vissza", "Click / Space · Esc: back"],
  end_line: ["1. fejezet · vége", "Chapter 1 · end"],

  // --- Reggel / este: lakás (Terrence, zongora, POGGEL macska, jogsi, parfüm, farmer) ---
  l_t1: ["Hétfő?", "Monday?"],
  l_b1: ["Sajnos.", "Afraid so."],
  l_t2: ["Kávé van, csoda nincs.", "Coffee's hot. Miracles are out."],
  l_t3: ["Este itt vagyok.", "I'll be here tonight."],
  l_t_extra: ["Ha jön a HTML-es fiú, ne öld meg.", "If the HTML guy shows up, don't kill him."],
  l_t_extra2: ["Poggel írt megint. A macska eladta a fél raktárat.", "Poggel messaged again. The cat sold half the stock."],
  l_piano_t: ["Hét éve most szólt először.", "First sound in seven years."],
  l_cat_t: ["A chat még mindig kéri a kettes számút.", "Chat's still asking for part two."],
  l_cat_b: ["Hétfő van. Most incidens van.", "It's Monday. Incidents first."],
  l_jogsi_b: ["Majd megújítom. Valamikor.", "I'll renew it. Eventually."],
  l_perf_t: ["Tenger?", "Sea?"],
  l_jeans_b: ["Júliusban jó lesz.", "By July."],
  l_t_p3_1: ["Korán jöttél.", "You're back early."],
  l_b_p3_1: ["Esik.", "Raining."],
  l_t_p3_2: ["Még meleg a tea.", "Tea's still warm."],
  l_b_p3_2: ["Maradjunk.", "Let's stay."],
  l_t_p3_extra: ["Kérsz még mézet?", "More honey?"],
  l_b_p3_extra: ["Aha.", "Yeah."],

  // --- Utca · plakát ---
  u_flyer_tear: ["Lehet, hogy pénteken.", "Maybe Friday."],

  // --- Iroda · hétfő (Marci, Nóra, Klára, Zsófi!) ---
  i_nora_opt: ["Optimalizálás", "Optimize"],
  i_nora_1: ["12:24. Optimalizálta a napomat.", "12:24. It optimized my whole day."],
  i_nora_b: ["A szendvicsed is tudja?", "Does your sandwich know?"],
  i_nora_2: ["…12:26. Rohannom kell.", "…12:26. Gotta run."],

  i_klara_1: ["Milyen a mai?", "How's today's?"],
  i_klara_b: ["…Jó a fény.", "…Nice light."],
  i_klara_2: ["Ugye? Ma salátát eszem.", "Right? Eating salad today."],

  i_zsofi_ask: ["Kérdés küldése", "Send prompt"],
  i_zsofi_tag: ["Címke megnézése", "Flip care tag"],
  i_zsofi_q: ["> Hány fokon mossam a kék pulcsit?", "> What temp for a blue sweater?"],
  i_zsofi_a: ["30°C.", "30°C."],
  i_zsofi_ai_long: ["Mosási javaslat: 30°C, kímélő program.", "Wash recommendation: 30°C, gentle cycle."],
  i_zsofi_1: ["Zseniális ez a cucc.", "This thing is genius."],
  i_zsofi_b: ["…Van rajta címke.", "…There's a tag inside."],
  i_zsofi_2: ["Ja, tényleg.", "Oh, right."],

  i_marci_who: ["Ügyfél? Nem tudom, nézd meg a ticketben.", "Client? Dunno, check the ticket."],
  i_marci_1: ["Hozzányúltál?", "Did you touch it?"],
  i_marci_2: ["Nem működik, ha beleírtok.", "Breaks when people edit it."],
  i_marci_3: ["Kétszer szóltam.", "Told you twice."],
  i_marci_4: ["Mindegy.", "Never mind."],
  i_marci_b_pause: ["Csak a dátumot.", "Just the date."],
  i_marci_b_sharp: ["Marci, ez egy HTML-fájl.", "Marci, it's an HTML file."],
  i_marci_after_ok: ["Ne írj bele.", "Don't touch it."],
  i_marci_reply_sharp: ["Akkor írj másikat.", "Write your own then."],
  i_marci_after_sharp: ["…Oké.", "…Okay."],
  i_marci_after_silent: ["Na jó.", "Whatever."],

  // --- Átcsúszás · 1988 hátsó ülés suttogások ---
  car_w1: ["…határnál sor van…", "…queue at the border…"],
  car_w2: ["…aludj még, Bluem…", "…keep sleeping, Bluem…"],
  car_w3: ["…itt már látszik a tábla.", "…there's the sign."],

  // --- FLIDA, 1988 ---
  f_c1: ["Erdbeer-Schaumbad", "Erdbeer-Schaumbad"],
  f_c2: ["Kamillen-Handcreme", "Kamillen-Handcreme"],
  f_c3: ["Haarspray extra stark", "Haarspray extra stark"],
  f_cap_tages: ["Tagescreme · celofánba fóliázva.", "Tagescreme · wrapped in cellophane."],
  f_cap_nacht: ["Nachtcreme · doboz nélkül, ferdén áll a kupak.", "Nachtcreme · unboxed, lid slightly askew."],
  f_cap_hand: ["Handcreme · ÖS 89,- · zárt fólia.", "Handcreme · ÖS 89,- · foil sealed."],
  f_cap_balsam: ["Balsam · NEU · bontatlan.", "Balsam · NEU · unopened."],
  f_cap_tester: ["Tester → · félig az oszlop mögött…", "Tester → · half hidden behind the pillar…"],
  f_sneeze: ["Hapci!", "Achoo!"],
  f_oops: ["Hopp…", "Oops…"],
  f_a1: ["Gyere, nézd!", "Come look!"],
  f_a2: ["Melyik…?", "Which one…?"],
  f_sealed: ["Zárt.", "Sealed."],
  f_o1: ["Halt! Was machen Sie da?", "Halt! Was machen Sie da?"],
  f_a4: ["Ich suche nur den Tester.", "Ich suche nur den Tester."],
  f_o2: ["Das ist Ware.", "Das ist Ware."],
  f_a5: ["Entschuldigung.", "Entschuldigung."],
  f_o3: ["Dort drüben.", "Dort drüben."],

  // --- Óvoda, 1988 ---
  tile_ovi_1: ["Nem loptunk!", "We didn't steal!"],
  tile_ovi_2: ["Csak krémet…", "Just cream…"],
  tile_ovi_3: ["Nem volt ráírva", "Nothing said so"],
  o_kid_bike: ["Nekem már van nagy biciklim.", "I have a big bike now."],
  o_kid_b: ["Ügyes.", "Cool."],
  o_1: ["Ki hol volt a hétvégén?", "Where did everyone go?"],
  o_2: ["Mamánál. Volt torta.", "Grandma's. Cake."],
  o_3: ["Bluem?", "Bluem?"],
  o_4: ["Ausztriában. Egy boltban.", "Austria. A shop."],
  o_5: ["Odajött egy őr.", "A guard came over."],
  o_6: ["Miért?", "Why?"],
  o_7: ["Mert a magyarok lopni akarnak.", "Because Hungarians steal."],
  o_8: ["Ti loptatok!", "You stole!"],
  o_z1: ["Bluemék loptak!", "Bluem stole!"],
  o_z2: ["Jött a rendőr?", "Police?"],
  o_z3: ["Lopni nem szabad!", "No stealing!"],
  o_z4: ["Apa sose lop.", "Dad never steals."],
  o_z5: ["Gyerekek…", "Children…"],
  o_z6: ["Tolvajok.", "Thieves."],
  o_nem: ["Nem…", "No…"],
  o_jo1: ["Nem loptunk! Anya csak krémet akart.", "We didn't steal! Mom wanted cream."],
  o_jo2: ["Nem volt ráírva, melyik a nyitott.", "Nothing said which was open."],
  o_jo3: ["Ja, a teszter… Na, kézmosás.", "Oh, the tester… Go wash up."],
  o_rossz: ["Elég. Kézmosás.", "Enough. Wash up."],

  // --- Konyha, 1988 este ---
  tile_konyha_1: ["Nem loptunk.", "We didn't steal."],
  tile_konyha_2: ["Nem volt rajta,", "Nothing marked"],
  tile_konyha_3: ["melyik a teszter.", "the tester."],
  h_mom_steal: ["Előbb vacsora, Bluem.", "Dinner first, Bluem."],
  h_1: ["Mi volt az oviban?", "How was kindergarten?"],
  h_2: ["Meséltem a boltról.", "I told them about the shop."],
  h_3: ["Mit?", "What?"],
  h_4: ["Hogy lopni akartunk.", "That we wanted to steal."],
  h_5: ["Tessék?", "Excuse me?"],
  h_z1: ["Ilyet nem mondunk.", "We don't say that."],
  h_z2: ["Mit gondolnak rólunk?", "What will they think?"],
  h_z3: ["Az óvónéni is hallotta?", "Your teacher heard?"],
  h_z4: ["Jaj, istenem.", "Oh, God."],
  h_nem: ["De…", "But…"],
  h_jo1: ["Nem loptunk.", "We didn't steal."],
  h_jo2: ["Csak nem volt rajta, melyik a teszter.", "Nothing marked the tester."],
  h_jo3: ["…Igen. Ennyi volt.", "…Yes. That's all."],
  h_r1: ["Figyelj rám. Nem loptunk.", "Listen. We didn't steal."],
  h_r2: ["Csak rossz tégelyt nyitottam ki.", "Wrong jar."],
  h_r3: ["Igen.", "Yes."],

  // --- BOMIDO · este (1. ág) ---
  b_c1: ["Segíthetek?", "Can I help?"],
  b_c2: ["Az bontatlan.", "That's sealed."],
  b_p1_ok: ["Ez a teszter. Köszi.", "This one's the tester. Thanks."],
  b_p1_sharp: ["Látom, melyik a teszter.", "I see which is the tester."],
  b_c_ok: ["Ja, bocs. Nyugodtan.", "Oh, sorry. Go ahead."],
  b_c_sharp: ["Csak szóltam.", "Just saying."],

  // --- 1987 Badacsony intermezzo ---
  bada_mama: ["Vigyázz a szálkára, kicsim…", "Watch the little bones, sweetheart…"],
  bada_murmur_1: ["…forma-1…", "…Formula 1…"],
  bada_murmur_2: ["…öt óra…", "…five o'clock…"],
  bada_murmur_3: ["…hagyjuk már…", "…leave it…"],
  bada_foam: ["Brrr!", "Brrr!"],
};

const NON_DRAFT_PREFIX = /^(title|subtitle|menu_|opt_|sc_|hint_|end_|f_c[123]|f_cap_|f_o[123]|f_a[45]|f_sneeze|car_w|tile_|bada_murmur_|bada_foam|bada_mama|i_nora_opt|i_zsofi_ask|i_zsofi_tag|i_zsofi_ai_long|i_zsofi_[qa])/;

export function getText(key, lang = "hu") {
  const entry = TEXT[key];
  if (!entry) return key;
  return entry[lang === "en" ? 1 : 0];
}

export function isDraft(key) {
  return !NON_DRAFT_PREFIX.test(key);
}
