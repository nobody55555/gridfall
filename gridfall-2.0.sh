#!/usr/bin/env bash
# GRIDFALL 2.0.0 | Standalone build. Edit src/ and locales/ then run make.
set -euo pipefail
system_locale=${LC_ALL:-${LC_MESSAGES:-${LANG:-C}}}
export LC_ALL=C
umask 077
declare -A msg
declare -a tongues=(de en th mk) columns=(3 4 5 6)
codes='de|en|th|mk'
parallel=0 topic=1
catalogue() {
    printf '%s\n' "$catalog"
}
IFS= read -r -d '' catalog <<'WORDS' || :
Z	native	Deutsch	English	ไทย	Македонски
Z	syndicate	Syndikat	Syndicate	สหกรณ์	Синдикат
Z	week	Woche	Week	สัปดาห์	Недела
Z	openPlay	Freies Spiel	Endless	เล่นต่อได้	Слободна игра
Z	start	Syndikat gegründet	Charter signed	ตั้งสหกรณ์แล้ว	Основан синдикат
Z	market	MARKT	MARKET	ตลาด	ПАЗАР
Z	unit	HAC je Einheit	HAC per unit	HAC ต่อหน่วย	HAC по единица
Z	close	Schluss	Close	ปิดตลาด	Затворање
Z	history	Verlauf	History	ย้อนหลัง	Историја
Z	demand	Nachfrage	Demand	อุปสงค์	Побарувачка
Z	trend	Trend	Trend	แนวโน้ม	Тренд
Z	plan	Plan	Plan	แผน	План
Z	assume	Plan ohne KI-Ausbruch	Plan assumes no breach	แผนกรณี AI ไม่หลุดการควบคุม	План без пробив на ВИ
Z	ops	BETRIEB	OPERATIONS	การเดินระบบ	ПОГОН
Z	solar	Solar	Solar	แสงอาทิตย์	Соларна
Z	tank	Speicher	Storage	คลังไฟ	Батерија
Z	now	Jetzt	Now	ตอนนี้	Сега
Z	change	Saldo	Change	ผลต่าง	Промена
Z	safety	Aufsicht	Safety	ความเสี่ยง	Надзор
Z	health	Zustand	Health	สภาพ	Состојба
Z	drift	Drift	Drift	เบี่ยงเบน	Отстапка
Z	risk	Ausbruch	Breach	หลุดระบบ	Пробив
Z	load	Last	Load	โหลด	Товар
Z	guard	Wachen	Guards	ยาม	Чувари
Z	sale	Auktion	Auction	ประมูล	Аукција
Z	powerBuy	Strom kaufen	Buy power	ซื้อไฟ	Купи струја
Z	powerSell	Verkaufen	Sell power	ขายไฟ	Продади
Z	repair	Wartung	Repair	ซ่อมบำรุง	Сервис
Z	purge	KI isolieren	Isolate AI	แยก AI	Изолирај ВИ
Z	upgrade	Cluster	Upgrade	อัปเกรด	Надгради
Z	expand	Solarpark	Add solar	เพิ่มแผง	Панели
Z	cancel	Abwahl	Clear	ยกเลิก	Откажи
Z	auto	Autowoche	Auto week	อัตโนมัติ	Автоматски
Z	hold	Kein Auftrag	No order	ไม่มีคำสั่ง	Без налог
Z	blocked	Gesperrt	Blocked	ทำไม่ได้	Блокирано
Z	fullHp	Cluster intakt	Already healthy	สภาพสมบูรณ์แล้ว	Исправен кластер
Z	noDrift	Keine Drift	No drift	ไม่มีการเบี่ยงเบน	Нема отстапка
Z	topTier	Maximale Stufe	Top tier	ระดับสูงสุดแล้ว	Највисоко ниво
Z	topSolar	Solarpark ausgebaut	Solar limit reached	เต็มพื้นที่แล้ว	Максимум панели
Z	noSpace	Speicher voll oder leer	Storage full or empty	คลังไฟเต็มหรือว่าง	Полна или празна батерија
Z	noFunds	Reserven fehlen	Insufficient reserves	ทุนสำรองไม่พอ	Нема доволно резерви
Z	throttle	Drosselung	Throttled	ลดกำลัง	Ограничување
Z	alert	Gefahr	Danger	อันตราย	Опасност
Z	end	Endstand	Final balance	ยอดสุดท้าย	Крајна состојба
Z	restart	Ein neues Syndikat startest du mit --new.	Use --new to start another syndicate.	เริ่มสหกรณ์ใหม่ด้วย --new	Започни нов синдикат со --new.
Z	INSOLVENT	Zahlungsunfähig	Insolvent	ล้มละลาย	Банкрот
Z	OFFLINE	Totalausfall	Cluster offline	ระบบหยุดทำงาน	Дефект на кластерот
Z	TAKEOVER	KI übernimmt	AI takeover	AI ยึดระบบ	ВИ ја презеде контролата
Z	won	52 Wochen geschafft! Du kannst weiterspielen.	52 weeks survived! Keep playing.	ผ่าน 52 สัปดาห์แล้ว เล่นต่อได้เลย	Издржа 52 недели! Продолжи да играш.
Z	unknown	Mit ? öffnest du die Hilfe.	Press ? for help.	กด ? เพื่อดูวิธีเล่น	Притисни ? за помош.
Z	resize	Fenster auf 80×24 vergrössern oder Q drücken.	Resize to 80×24 or press Q.	ขยายหน้าต่างเป็น 80×24 หรือกด Q	Зголеми го прозорецот на 80×24 или притисни Q.
Z	settle	Woche	Commit	จบสัปดาห์	Заврши
Z	back	Zurück	Back	กลับ	Назад
Z	news	News	News	ข่าว	Вести
Z	charts	Kurse	Charts	กราฟ	График
Z	journal	Journal	Ledger	บัญชี	Книга
Z	help	Hilfe	Help	วิธีเล่น	Помош
Z	exit	Ende	Quit	ออก	Излез
Z	compare	Vergleich	Compare	เทียบแผน	Спореди
Z	language	Sprache	Language	ภาษา	Јазик
Z	parallel	Zweitsprache	Second language	ภาษาที่สอง	Втор јазик
Z	parallelHint	[P] Zeigt die Meldung zusätzlich in einer zweiten Sprache.	[P] Also show the headline in a second language.	[P] แสดงพาดหัวข่าวเป็นภาษาที่สองด้วย	[P] Прикажи го насловот и на втор јазик.
Z	langHint	Wähle die Sprache per Zahl. Die Woche bleibt offen.	Press a number to switch languages without committing a week.	กดตัวเลขเพื่อเปลี่ยนภาษาโดยไม่จบสัปดาห์	Избери јазик со број без да ја завршиш неделата.
Z	none	Aus	Off	ปิด	Исклучено
Z	quiet	Ruhiger Handel	Quiet markets	ตลาดทรงตัว	Мирен пазар
Z	bloom	Sonnenrekord	Solar surge	แดดแรงเป็นพิเศษ	Сончев рекорд
Z	dust	Staubfront	Dust front	พายุฝุ่น	Прашина
Z	rush	KI-Boom	AI boom	AI มาแรง	Бум на ВИ
Z	strike	Streik	Feed strike	งดดูฟีด	Штрајк
Z	coolant	Kühlleck	Coolant leak	ระบบหล่อเย็นรั่ว	Истекување
Z	fork	Abtrünnige KI	Rogue AI	AI แตกตัว	Одметната ВИ
Z	breach	KI-Ausbruch	AI breach	AI หลุดการควบคุม	Пробив на ВИ
Z	normalTitle	Schichtwechsel im Rechenzentrum. Die Märkte öffnen ruhig.	Shift change at the data centre. Markets open quietly.	ศูนย์ข้อมูลเปลี่ยนกะ ตลาดเปิดอย่างสงบ	Смена во центарот за податоци. Пазарот отвора мирно.
Z	lowEnergy	Der Strom reicht nicht für die geplante Last.	Power will fall short at this load.	ไฟฟ้าไม่พอสำหรับโหลดที่ตั้งไว้	Нема доволно струја за планираниот товар.
Z	riskTitle	Die Aufsicht meldet verdächtigen Datenverkehr.	The guards report unusual traffic.	ยามพบการรับส่งข้อมูลผิดปกติ	Чуварите пријавуваат сомнителен сообраќај.
Z	wearTitle	Die Techniker empfehlen eine Wartung.	Engineers recommend servicing the cluster.	ช่างแนะนำให้ซ่อมบำรุงคลัสเตอร์	Техничарите препорачуваат сервис на кластерот.
Z	weakTitle	Die Auftragsbücher leeren sich. Käufer zögern.	Orders are thinning out. Buyers hesitate.	คำสั่งซื้อลดลง ผู้ซื้อยังลังเล	Нарачките се намалуваат. Купувачите се двоумат.
Z	riseTitle	Knappe Rechenzeit treibt die Gebote hoch.	Scarce compute drives up bids.	กำลังประมวลผลขาดตลาด ราคาประมูลสูงขึ้น	Недостигот на пресметковна моќ ги крева понудите.
Z	fallTitle	Käufer drücken die Gebote für Rechenzeit.	Buyers cut bids for compute.	ผู้ซื้อลดราคาที่เสนอซื้อกำลังประมวลผล	Купувачите нудат помалку за пресметковна моќ.
Z	fullTitle	Speicher voll. Überschuss verfällt.	Storage is full. Surplus will be lost.	คลังไฟเต็ม ไฟส่วนเกินจะสูญเปล่า	Батеријата е полна. Вишокот струја ќе се изгуби.
Z	bloomTitle	SONNENREKORD   Die Dachfelder liefern weit über Soll.	SOLAR SURGE   The rooftops are beating forecasts.	แดดจัด   แผงบนหลังคาผลิตไฟได้เกินคาด	СОНЧЕВ РЕКОРД   Панелите ги надминаа очекувањата.
Z	dustTitle	STAUBFRONT   Asche verdunkelt die Solarfelder.	DUST FRONT   Ash darkens the solar fields.	พายุฝุ่น   เถ้าถ่านบดบังแผงโซลาร์	ПРАШИНА   Пепелта ги засенува соларните полиња.
Z	rushTitle	KI-BOOM   Agenten suchen dringend Rechenzeit.	AI BOOM   Agents scramble for compute.	AI มาแรง   เอเจนต์ต้องการกำลังประมวลผลด่วน	БУМ НА ВИ   Агентите бараат пресметковна моќ.
Z	strikeTitle	STREIK   Die Menschen schalten ihre Feeds ab.	FEED STRIKE   People turn off their feeds.	งดดูฟีด   ผู้คนพร้อมใจกันปิดฟีดข่าว	ШТРАЈК   Луѓето престанаа да ги следат објавите.
Z	coolantTitle	KÜHLLECK   Im Serverraum fällt ein Kühlkreis aus.	COOLANT LEAK   A cooling loop fails in the server room.	ระบบหล่อเย็นรั่ว   วงจรระบายความร้อนในห้องเซิร์ฟเวอร์ขัดข้อง	ДЕФЕКТ   Откажа системот за ладење на серверите.
Z	forkTitle	ROGUE AI   Eine Kopie entzieht sich der Aufsicht.	ROGUE AI   A model copy slips past the guards.	AI แตกตัว   สำเนาโมเดลหลบการตรวจสอบ	ОДМЕТНАТА ВИ   Копија на моделот го избегна надзорот.
Z	surplusHint	[S] Export oder [L] mehr Last	[S] Export or [L] raise load	[S] ขายไฟ หรือ [L] เพิ่มโหลด	[S] Продажба или [L] поголем товар
Z	fullHint	Speicher voll. [S] Export prüfen	Storage full. [S] Consider selling	คลังไฟเต็ม [S] ลองขายไฟ	Полна батерија. [S] Провери продажба
Z	shortHint	[B] Zukauf oder [L] Last senken	[B] Buy or [L] reduce load	[B] ซื้อไฟ หรือ [L] ลดโหลด	[B] Купи или [L] намали товар
Z	enough	Reserve reicht. [L] Last prüfen	Buffer sufficient. [L] Check load	ไฟสำรองพอ [L] ตรวจโหลด	Има резерва. [L] Провери товар
Z	adjustLoad	[L] Last anpassen	[L] Adjust load	[L] ปรับโหลด	[L] Прилагоди товар
Z	shock	Nachfrageschock	Demand shock	อุปสงค์เปลี่ยน	Шок на побарувачка
Z	points	Pkt.	pp	จุด	п.п.
Z	counter	PLANVERGLEICH	COMPARE PLANS	เทียบแผน	СПОРЕДБА
Z	sameShock	Gleicher Schock, gleicher Auftrag	Same shock and order	เหตุการณ์และคำสั่งเดียวกัน	Ист шок и ист налог
Z	compareHint	[D] wechselt die Spalte, [L] [T] [C] [V] ändern den Plan.	[D] cycles the variable. [L] [T] [C] [V] adjust the plan.	[D] สลับตัวแปร [L] [T] [C] [V] ปรับแผน	[D] менува параметар. [L] [T] [C] [V] го менуваат планот.
Z	flows	WOCHENBILANZ	WEEKLY FLOWS	สรุปสัปดาห์	НЕДЕЛЕН БИЛАНС
Z	gross	Produktion	Output	ผลิต	Производство
Z	auction	Verkauf	Sold	ขาย	Продадено
Z	waste	Verlust	Loss	สูญเสีย	Загуба
Z	draw	Verbrauch	Used	ใช้ไป	Потрошено
Z	revenue	Erlös	Revenue	รายรับ	Приход
Z	running	Betrieb	Running cost	ค่าเดินระบบ	Трошоци
Z	interest	Zinsen	Interest	ดอกเบี้ย	Камата
Z	eventLog	MELDUNGEN	NEWS WIRE	ข่าวตลาด	ВЕСТИ
Z	vsLast	Änderung zur Vorwoche	Change vs last week	เทียบกับสัปดาห์ก่อน	Промена од минатата недела
Z	chartTitle	KURSGRAFIK	PRICE HISTORY	กราฟย้อนหลัง	ГРАФИК
Z	low	Tief	Low	ต่ำสุด	Најниско
Z	high	Hoch	High	สูงสุด	Највисоко
Z	scrub	Mit ← / → oder , / . bewegst du die Zeitmarke.	Move the time marker with ← / → or , / .	เลื่อนตัวชี้เวลาด้วย ← / → หรือ , / .	Со ← / → или , / . помести ја ознаката за време.
Z	record	Buchung	Entry	รายการ	Ставка
Z	opening	Startkapital	Opening grant	ทุนเริ่มต้น	Почетен капитал
Z	decay	Speicherverlust	Storage loss	ไฟที่สูญเสีย	Загуба во батеријата
Z	generation	Stromproduktion	Power generation	ผลิตไฟฟ้า	Производство на струја
Z	plant	Anlagen und Cluster	Plant and cluster	โรงไฟฟ้าและคลัสเตอร์	Централа и кластер
Z	inference	Inferenz	Inference	ประมวลผล	Обработка
Z	ubiEntry	UBI-Abgabe	UBI transfer	เงินสมทบ UBI	Придонес за UBI
Z	cut	Abregelung	Curtailment	ตัดไฟส่วนเกิน	Отфрлен вишок
Z	computeSale	PFh-Auktion	Compute auction	ประมูล PFh	Аукција на PFh
Z	ruleTitle	SPIELREGELN	FIELD GUIDE	วิธีเล่น	ПРАВИЛА
Z	rule1	Überlebe 52 Wochen. Danach kannst du frei weiterspielen.	Survive 52 weeks. Then play on for as long as you like.	อยู่รอด 52 สัปดาห์ จากนั้นเล่นต่อได้ตามต้องการ	Издржи 52 недели. Потоа играј колку што сакаш.
Z	rule2	[Enter] speichert die Woche. [A] lässt den Autopiloten entscheiden.	[Enter] commits the week. [A] gives the week to the autopilot.	[Enter] จบและบันทึกสัปดาห์ [A] ให้ระบบตัดสินใจแทน	[Enter] зачувува недела. [A] му ја препушта на автопилотот.
Z	rule3	[L] Über 85% steigt die Drift stärker. Strommangel bremst die KI.	[L] Above 85% drift grows faster. Low power throttles compute.	[L] โหลดเกิน 85% จะเบี่ยงเบนเร็วขึ้น ไฟไม่พอทำให้ AI ช้าลง	[L] Над 85% расте отстапката. Недостигот на струја ја забавува ВИ.
Z	rule4	[T] UBI kostet neue PFh und stabilisiert die Nachfrage.	[T] UBI takes a share of new PFh and stabilises demand.	[T] แบ่ง PFh ที่ผลิตใหม่ให้ UBI เพื่อรักษาเสถียรภาพของอุปสงค์	[T] UBI зема дел од новите PFh и ја стабилизира побарувачката.
Z	rule5	[C] Jede Wache kostet 8 HAC und 2 MWh. Sie senkt die Drift.	[C] Each guard costs 8 HAC and 2 MWh and reduces drift.	[C] ยามแต่ละคนใช้ 8 HAC และ 2 MWh เพื่อลดการเบี่ยงเบน	[C] Секој чувар чини 8 HAC и 2 MWh и ја намалува отстапката.
Z	rule6	[V] Verkaufe einen Anteil aller PFh. Viel Angebot senkt den Kurs.	[V] Auction a share of all PFh. Large sales depress the price.	[V] ขายตามสัดส่วนของ PFh ทั้งหมด ยิ่งขายมากราคายิ่งลด	[V] Продади дел од сите PFh. Поголема понуда ја намалува цената.
Z	rule7	[M] Reparatur +26 für 55 HAC. [F] Isolation −35 Drift für 65 HAC.	[M] Repair +26 for 55 HAC. [F] Isolate AI for −35 drift at 65 HAC.	[M] ซ่อม +26 ใช้ 55 HAC [F] แยก AI ลดเบี่ยงเบน 35 ใช้ 65 HAC	[M] Сервис +26 за 55 HAC. [F] Изолација −35 отстапка за 65 HAC.
Z	rule8	[U] Cluster verbessern. [G] Solar und Speicher ausbauen.	[U] Upgrade the cluster. [G] Expand solar and storage.	[U] อัปเกรดคลัสเตอร์ [G] เพิ่มแผงโซลาร์และคลังไฟ	[U] Надгради го кластерот. [G] Додај панели и батерии.
Z	rule9	[B] Kauf +3%, [S] Verkauf −3%, bis 40 MWh. Speicherverlust 3.5%.	[B] Buy at +3%, [S] sell at −3%, up to 40 MWh. Storage loses 3.5%.	[B] ซื้อ +3% [S] ขาย −3% ไม่เกิน 40 MWh คลังไฟสูญเสีย 3.5%	[B] Купи +3%, [S] продај −3%, до 40 MWh. Батеријата губи 3.5%.
Z	rule10	[N] Auftrag löschen. Ein Auftrag pro Woche, Kauf vor dem Schock.	[N] Clear your order. One per week, filled before the shock.	[N] ยกเลิกคำสั่ง ทำได้หนึ่งคำสั่งต่อสัปดาห์ก่อนเหตุการณ์	[N] Откажи. Еден налог неделно, извршен пред шокот.
Z	rule11	Der Schock steht fest. Alle Pläne gelten ohne KI-Ausbruch.	The shock is known. All forecasts assume no AI breach.	ทราบเหตุการณ์ล่วงหน้า ทุกแผนสมมติว่า AI ยังอยู่ในการควบคุม	Шокот е познат. Сите проекции се без пробив на ВИ.
Z	rule12	Ein Ausbruch kostet 24% der PFh, 45 HAC und 7 Zustandspunkte.	A breach costs 24% of your PFh, 45 HAC and 7 health points.	หาก AI หลุด จะเสีย PFh 24% เงิน 45 HAC และสภาพเครื่อง 7 จุด	Пробивот чини 24% од PFh, 45 HAC и 7 поени од состојбата.
Z	rule13	Ende bei 0 Zustand, 100 Drift oder weniger als −250 HAC.	Game over at zero health, 100 drift or a balance below −250 HAC.	จบเกมเมื่อสภาพเป็น 0 เบี่ยงเบนถึง 100 หรือ HAC ต่ำกว่า −250	Крај при состојба 0, отстапка 100 или салдо под −250 HAC.
Z	usage	Aufruf	Usage	วิธีใช้	Употреба
Z	cliNew	Neues Syndikat gründen, bisherige Spiele behalten.	Start a new campaign and keep earlier ones.	เริ่มสหกรณ์ใหม่และเก็บเกมเดิม	Започни нова игра и зачувај ги претходните.
Z	cliReset	Nur die neueste Kampagne endgültig ersetzen.	Permanently replace the newest campaign only.	ลบและแทนที่เฉพาะเกมล่าสุดอย่างถาวร	Трајно замени ја само најновата игра.
Z	cliLoad	Kampagne für diese Sitzung wählen.	Select a campaign for this session.	เลือกเกมสำหรับครั้งนี้	Избери игра за оваа сесија.
Z	cliSeed	Startwert für neue Spiele, 1 bis 2147483646.	Initial seed for fresh games, 1 to 2147483646.	ค่าเริ่มต้นสำหรับเกมใหม่ ตั้งแต่ 1 ถึง 2147483646	Почетна вредност за нова игра од 1 до 2147483646.
Z	cliTurns	N Autowochen, 0 zeigt nur den Stand.	Run N auto weeks, 0 shows status only.	เล่นอัตโนมัติ N สัปดาห์ ใช้ 0 เพื่อดูสถานะ	Играј N недели автоматски, 0 само за преглед.
Z	cliLang	Sprache wechseln, im Spiel mit I.	Change language, or use I during play.	เลือกภาษา หรือกด I ระหว่างเล่น	Избери јазик или притисни I во играта.
Z	cliIntro	Ohne Optionen wird die neueste Kampagne in ./economy.db fortgesetzt.	No options resumes the newest campaign in ./economy.db.	หากไม่ระบุตัวเลือก ระบบจะเล่นเกมล่าสุดใน ./economy.db ต่อ	Без опции се продолжува најновата игра во ./economy.db.
Z	cliMode	Terminal ab 80×24. Ohne Terminal erscheint ein Statusbericht.	Use 80×24 or larger. Without a terminal, print a status line.	ใช้เทอร์มินัลอย่างน้อย 80×24 หากไม่มีจะแสดงสถานะ	Потребни се барем 80×24. Без терминал се печати состојбата.
Z	errNum	Zahl erwartet	Expected a number	ต้องระบุตัวเลข	Се очекува број
Z	errArg	Ungültige Option oder ungültiger Wert	Invalid option or value	ตัวเลือกหรือค่าไม่ถูกต้อง	Невалидна опција или вредност
Z	errConflict	Widersprüchliche Optionen	Conflicting options	ตัวเลือกขัดแย้งกัน	Спротивставени опции
Z	errSeed	Gespeicherter Startwert bleibt erhalten. Verwende --new.	Saved games keep their seed. Use --new.	เกมที่บันทึกไว้ใช้ค่าเริ่มต้นเดิม โปรดใช้ --new	За нова почетна вредност користи --new.
Z	errMissing	Fehlende Programme	Missing commands	ไม่มีคำสั่งต่อไปนี้	Недостасуваат команди
Z	errDb	Unbekannte Datenbank oder Version. Keine Änderung.	Unrecognised database or version. No changes made.	ไม่รู้จักฐานข้อมูลหรือเวอร์ชัน จึงไม่มีการเปลี่ยนแปลง	Непозната база или верзија. Нема промени.
Z	errPath	Unsicherer Datenbankpfad	Unsafe database path	ตำแหน่งฐานข้อมูลไม่ปลอดภัย	Небезбедна патека за базата
Z	errLock	Das Syndikat ist bereits geöffnet.	Another session is open.	เปิดเกมนี้อยู่แล้ว	Играта е веќе отворена.
Z	errSlot	Kampagne nicht gefunden	Campaign not found	ไม่พบเกม	Играта не е пронајдена
Z	errState	Spielstand oder Regeln ungültig	Invalid state or rules	ข้อมูลเกมหรือกฎไม่ถูกต้อง	Невалидна состојба или правила
Z	order	Auftrag	Order	คำสั่ง	Налог
Z	genShort	Erzeugung	Generation	ผลิตไฟ	Создадено
Z	cliLarge	Ein grösseres Terminal anfordern (128×43).	Request a larger terminal (128×43).	ขอขยายหน้าต่างเป็น 128×43 หากรองรับ	Побарај поголем прозорец (128×43).
Z	options	Optionen	options	ตัวเลือก	опции
WORDS
catalog=${catalog%$'\n'}
select_lang() {
    local -a row
    local i
    column=0
    for i in "${!tongues[@]}"; do
        if [[ ${tongues[i]} == "$1" ]]; then column=$((i+3)); break; fi
    done
    (( column )) || die "--lang $codes"
    if ((column==parallel)); then parallel=0; fi
    while IFS=$'\t' read -r -a row; do
        msg[${row[1]}]=${row[column-1]}
    done <<< "$catalog"
}
usage() {
    printf '%s\n' "GRIDFALL 2.0.0   ·   ${msg[usage]}   ./${0##*/} [${msg[options]}]"
    printf '  %-22s %s\n' '-n, --new' "${msg[cliNew]}" '-r, --reset' "${msg[cliReset]}" \
        '-l, --load ID' "${msg[cliLoad]}" '-s, --seed N' "${msg[cliSeed]}" \
        '-t, --turns N' "${msg[cliTurns]}" "-i, --lang $codes" "${msg[cliLang]}" '-w, --large' "${msg[cliLarge]}" \
        '-h, --help' "${msg[help]}"
    printf '\n%s\n%s\n' "${msg[cliIntro]}" "${msg[cliMode]}"
}
die() { printf 'gridfall: %s\n' "$*" >&2; exit 1; }
mode=resume plan='' slot='' turns='' seed='' tmp='' restore='' interactive=0 large=0 requested=''
cleanup() {
    if [[ -n ${PAINT_PID:-} ]]; then kill "$PAINT_PID" 2>/dev/null || :; fi
    if [[ -n $restore ]]; then printf '%s' "$restore" || :; fi
    if [[ -n $requested && "$(tput lines);$(tput cols)" == "$requested" ]]; then
        printf '\033[8;%st' "$original" || :
    fi
    if [[ -n $tmp ]]; then rm -rf -- "$tmp"; fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 129' HUP
trap 'exit 143' TERM

parse_args() {
    local opt want_help=0
    while getopts ':nrwl:t:s:i:h-:' opt; do
        if [[ $opt == - ]]; then
            case $OPTARG in
                lang|lang=*)
                    if [[ $OPTARG == lang ]]; then
                        (( OPTIND <= $# )) || die "--lang $codes"
                        OPTARG=${!OPTIND}; ((OPTIND+=1))
                    else OPTARG=${OPTARG#*=}; fi; opt=i ;;
                large) opt=w ;; new) opt=n ;; reset) opt=r ;; help) opt=h ;;
                turns|seed|load)
                    opt=${OPTARG:0:1}
                    (( OPTIND <= $# )) || die "${msg[errNum]} --$OPTARG"
                    OPTARG=${!OPTIND}; ((OPTIND+=1)) ;;
                turns=*|seed=*|load=*) opt=${OPTARG:0:1}; OPTARG=${OPTARG#*=} ;;
                *) die "${msg[errArg]} --$OPTARG" ;;
            esac
        fi
        case $opt in
            n|r) [[ $mode == resume ]] || die "${msg[errConflict]} (--new/--reset)"
                 mode=$opt ;;
            l) [[ $OPTARG =~ ^[1-9][0-9]{0,9}$ ]] || die "${msg[errNum]} --load"
               slot=$OPTARG ;;
            t) [[ $OPTARG =~ ^(0|[1-9][0-9]{0,5})$ ]] || die "${msg[errArg]} --turns (0..999999)"
               turns=$OPTARG ;;
            s) [[ $OPTARG =~ ^[1-9][0-9]{0,9}$ ]] && ((OPTARG < 2147483647)) ||
                   die "${msg[errArg]} --seed (1..2147483646)"
               seed=$OPTARG ;;
            i) select_lang "$OPTARG" ;;
            w) large=1 ;;
            h) want_help=1 ;;
            :) die "${msg[errArg]} -$OPTARG" ;;
            *) die "${msg[errArg]} -$OPTARG" ;;
        esac
    done
    if ((want_help)); then usage; exit 0; fi
    shift "$((OPTIND - 1))"
    (( $# == 0 )) || die "${msg[errArg]} $1"
    [[ -z $slot || ( $mode == resume && -z $seed ) ]] || die "${msg[errConflict]} (--load/--new/--reset/--seed)"
    if [[ -z $turns && -t 0 && -t 1 && ${TERM:-dumb} != dumb ]]; then interactive=1; fi
    turns=${turns:-0}
}

dependencies() {
    local tool missing=''
    (( BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 3) )) ||
        die "Bash 4.3+"
    for tool in sqlite3 jq bc awk flock mktemp rm cat; do
        command -v "$tool" >/dev/null || missing+=" $tool"
    done
    if ((interactive)); then command -v tput >/dev/null || missing+=' tput'; fi
    [[ -z $missing ]] || die "${msg[errMissing]}$missing
Debian/Mint: sudo apt install sqlite3 jq bc mawk util-linux ncurses-bin coreutils"
    local major minor
    IFS=. read -r major minor _ <<<"$(sqlite3 -batch -init /dev/null :memory: 'SELECT sqlite_version();')"
    ((major > 3 || (major == 3 && minor >= 37))) || die "SQLite 3.37+ (STRICT)"
}

# Convert the immutable rules to tab-separated records once per session.
load_config() {
    jq -er '(.tiers[] | ["T", .name,.capacity,.power,.rent,.pfh,.hac]),
            (.policies[] | ["U", .tax,.target,.shock]),
            (.events[] | ["X", .name,.weight,.sun,.demand,.wear,.drift])
            | @tsv' > "$tmp/rules" <<'JSON'
{
  "tiers": [
    {"name":"Relay",  "capacity":96,  "power":0.95, "rent":34, "pfh":0,   "hac":0},
    {"name":"Vector", "capacity":150, "power":0.80, "rent":55, "pfh":100, "hac":1050},
    {"name":"Helix",  "capacity":228, "power":0.68, "rent":85, "pfh":180, "hac":2300}
  ],
  "policies": [
    {"tax":5,  "target":0.84, "shock":1.00},
    {"tax":15, "target":0.95, "shock":0.76},
    {"tax":25, "target":1.05, "shock":0.54},
    {"tax":35, "target":1.13, "shock":0.34}
  ],
  "events": [
    {"name":"Quiet markets",    "weight":51,"sun":1,   "demand":0,     "wear":0, "drift":0},
    {"name":"Solar bloom",      "weight":9, "sun":1.55,"demand":0,     "wear":0, "drift":0},
    {"name":"Dust front",       "weight":9, "sun":0.42,"demand":0,     "wear":0, "drift":0},
    {"name":"Inference rush",   "weight":9, "sun":1,   "demand":0.35,  "wear":0, "drift":0},
    {"name":"Attention strike", "weight":9, "sun":1,   "demand":-0.38, "wear":0, "drift":0},
    {"name":"Coolant failure",  "weight":6, "sun":0.88,"demand":0,     "wear":12,"drift":0},
    {"name":"Rogue fork",       "weight":7, "sun":1,   "demand":-0.05, "wear":0, "drift":18}
  ]
}
JSON
    # Effective weekly rates for a 4% reserve yield and a 30% credit line.
    bc -l <<< 'scale=15; e(l(1.04)/52)-1; e(l(1.30)/52)-1' > "$tmp/rates"
    mapfile -t rates < "$tmp/rates"
    [[ ${#rates[@]} == 2 && ${rates[0]} =~ ^0?\.[0-9]+$ && ${rates[1]} =~ ^0?\.[0-9]+$ ]] ||
        die "${msg[errState]} (bc -l)"
}

db() {
    sqlite3 -batch -bail -init /dev/null -noheader -separator $'\t' \
        -cmd '.timeout 3000' -cmd 'PRAGMA foreign_keys=ON; PRAGMA trusted_schema=OFF; PRAGMA synchronous=FULL;' \
        ./economy.db "$@"
}

db_init() {
    [[ -z $slot || -f economy.db ]] || die "${msg[errSlot]}"
    [[ ! -L economy.db && ( ! -e economy.db || -f economy.db ) ]] || die "${msg[errPath]}"
    exec 9>>./economy.db
    flock -n 9 || die "${msg[errLock]}"
    local signature
    signature=$(db 'PRAGMA application_id; PRAGMA user_version; SELECT count(*) FROM sqlite_schema;')
    if [[ $signature == $'0\n0\n0' ]]; then
        db <<'SQL'
BEGIN IMMEDIATE;
PRAGMA application_id = 1196574276;
PRAGMA user_version = 1;
CREATE TABLE campaigns(
  id INTEGER PRIMARY KEY AUTOINCREMENT, seed INTEGER NOT NULL,
  started TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
) STRICT;
CREATE TABLE weeks(
  game INTEGER NOT NULL REFERENCES campaigns ON DELETE CASCADE, week INTEGER NOT NULL,
  pfh_m INTEGER NOT NULL CHECK(pfh_m>=0), mwh_m INTEGER NOT NULL CHECK(mwh_m>=0),
  hac_m INTEGER NOT NULL, health REAL NOT NULL CHECK(health BETWEEN 0 AND 100),
  drift REAL NOT NULL CHECK(drift BETWEEN 0 AND 100),
  tier INTEGER NOT NULL CHECK(tier BETWEEN 1 AND 3), grid INTEGER NOT NULL CHECK(grid BETWEEN 0 AND 4),
  load INTEGER NOT NULL, ubi INTEGER NOT NULL, guard INTEGER NOT NULL, sale INTEGER NOT NULL,
  rng INTEGER NOT NULL CHECK(rng BETWEEN 1 AND 2147483646),
  status TEXT NOT NULL CHECK(status IN ('ACTIVE','INSOLVENT','OFFLINE','TAKEOVER')),
  PRIMARY KEY(game,week)
) STRICT;
CREATE TABLE prices(
  game INTEGER, week INTEGER, pfh REAL NOT NULL CHECK(pfh>0), mwh REAL NOT NULL CHECK(mwh>0),
  demand REAL NOT NULL, PRIMARY KEY(game,week),
  FOREIGN KEY(game,week) REFERENCES weeks ON DELETE CASCADE
) STRICT;
CREATE TABLE ledger(
  game INTEGER NOT NULL, week INTEGER NOT NULL, item TEXT NOT NULL,
  pfh_m INTEGER NOT NULL, mwh_m INTEGER NOT NULL, hac_m INTEGER NOT NULL,
  FOREIGN KEY(game,week) REFERENCES weeks ON DELETE CASCADE
) STRICT;
CREATE INDEX ledger_week ON ledger(game,week);
CREATE TABLE events(
  game INTEGER NOT NULL, week INTEGER NOT NULL, event TEXT NOT NULL,
  FOREIGN KEY(game,week) REFERENCES weeks ON DELETE CASCADE
) STRICT;
CREATE INDEX events_week ON events(game,week);
COMMIT;
SQL
        db 'PRAGMA journal_mode=WAL;' >/dev/null
    elif [[ $signature != $'1196574276\n1\n'* ]]; then
        die "${msg[errDb]}"
    fi
    if [[ -n $slot ]]; then
        [[ $(db "SELECT count(*) FROM campaigns WHERE id=$slot;") == 1 ]] || die "${msg[errSlot]} $slot"
        return
    fi
    local current erase=''
    current=$(db 'SELECT coalesce(max(id),0) FROM campaigns;')
    if [[ $current != 0 && $mode == resume ]]; then
        [[ -z $seed ]] || die "${msg[errSeed]}"
        return
    fi
    if [[ $mode == r ]]; then erase='DELETE FROM campaigns WHERE id=(SELECT max(id) FROM campaigns);'; fi
    seed=${seed:-$((1 + (RANDOM << 15) + RANDOM))}
    db <<SQL
BEGIN IMMEDIATE;
$erase
INSERT INTO campaigns(seed) VALUES($seed);
INSERT INTO weeks SELECT max(id),0,75000,90000,420000,100,8,1,0,80,15,1,75,$seed,'ACTIVE' FROM campaigns;
INSERT INTO prices VALUES((SELECT max(id) FROM campaigns),0,1.65,0.85,1);
INSERT INTO ledger SELECT game,week,'Opening grant',pfh_m,mwh_m,hac_m
  FROM weeks WHERE game=(SELECT max(id) FROM campaigns) AND week=0;
INSERT INTO events VALUES((SELECT max(id) FROM campaigns),0,'Charter issued');
COMMIT;
SQL
}

snapshot() {
    local active='(SELECT max(id) FROM campaigns)'
    if [[ -n $slot ]]; then active=$slot; fi
    db "SELECT * FROM (
        SELECT 'W',w.*,p.pfh,p.mwh,p.demand,c.seed,
          (SELECT group_concat(event,' / ') FROM events e WHERE e.game=w.game AND e.week=w.week)
        FROM weeks w JOIN prices p USING(game,week) JOIN campaigns c ON c.id=w.game
        WHERE w.game=$active ORDER BY w.week DESC LIMIT 52
    ) ORDER BY week;" > "$tmp/state"
    [[ -s $tmp/state ]] || die "${msg[errState]}"
}

build_engine() {
    catalogue > "$tmp/dictionary"
    cat > "$tmp/engine.awk" <<'AWK'
$1=="T" { name[++tiers]=$2; cap[tiers]=$3; power[tiers]=$4; rent[tiers]=$5
          chip[tiers]=$6; cost[tiers]=$7 }
$1=="U" { target[$2]=$3; pass[$2]=$4 }
$1=="X" { label[++nx]=$2; cutoff[nx]=(weight+=$3); sunlight[nx]=$4
          shock[nx]=$5; wear[nx]=$6; hazard[nx]=$7 }
$1=="W" {
    record=$0; game=$2; w=$3; P=$4/1000; E=$5/1000; H=$6/1000; hp=$7; drift=$8; tier=$9; grid=$10
    load=$11; tax=$12; guard=$13; sale=$14; rng=$15; status=$16
    px=$17; ex=$18; demand=$19; seed=$20; news=$21
    pHist[++n]=px; eHist[n]=ex; dHist[n]=demand*100; rHist[n]=drift; history[n]=news
}
function min(a,b)     { return (a<b ? a : b) }
function max(a,b)     { return (a>b ? a : b) }
function clip(x,a,b)  { return min(b,max(a,x)) }
function milli(x)     { return int(x*1000+(x<0 ? -0.5 : 0.5)) }
function round3(x)    { return milli(x)/1000 }
function quote(s)     { gsub(/\047/,"\047\047",s); return "\047" s "\047" }
function solar()      { return 68+22*grid }
function tank()       { return 180+35*grid }
# Park-Miller: the product stays below 2^53, exact in a binary64 mantissa.
function random01()   { rng=(rng*48271)%2147483647; return rng/2147483647 }

# Only post() moves inventories. Round each leg once, then add integer milli-units.
function post(item,p,e,h) {
    p=milli(p); e=milli(e); h=milli(h)
    if (previewing) { flow[item,1]=p/1000; flow[item,2]=e/1000; flow[item,3]=h/1000 }
    if (!p && !e && !h) return
    P=(milli(P)+p)/1000; E=(milli(E)+e)/1000; H=(milli(H)+h)/1000
    if (previewing) return
    rows=rows sprintf("INSERT INTO ledger VALUES(%d,%d,%s,%.0f,%.0f,%.0f);\n",
                      game,w,quote(item),p,e,h)
}
function log_event(s) {
    if (previewing) return
    rows=rows sprintf("INSERT INTO events VALUES(%d,%d,%s);\n",game,w,quote(s))
}
function commit_week() {
    print "BEGIN IMMEDIATE;"
    printf "INSERT INTO weeks VALUES(%d,%d,%.0f,%.0f,%.0f,%.3f,%.3f,",game,w,milli(P),milli(E),milli(H),hp,drift
    printf "%d,%d,%d,%d,%d,%d,%d,%s);\n",tier,grid,load,tax,guard,sale,rng,quote(status)
    printf "INSERT INTO prices VALUES(%d,%d,%.3f,%.3f,%.3f);\n",game,w,px,ex,demand
    printf "%sCOMMIT;\n",rows
}

# One discretionary order executes at the opening quotes, before the shock.
function quote_order() {
    fee=parts=trade=0; reason=""; job="Hold"
    if (order=="m") {
        if (hp>=100) { reason=tr("fullHp"); return }
        job=sprintf("Service +%.1f HP",min(26,100-hp)); fee=55
    }
    if (order=="f") {
        if (drift<=0) { reason=tr("noDrift"); return }
        job=sprintf("Purge -%.1f drift",min(35,drift)); fee=65
    }
    if (order=="u") {
        if (tier==tiers) { reason=tr("topTier"); return }
        job="Fit " name[tier+1]; fee=cost[tier+1]; parts=chip[tier+1]
    }
    if (order=="g") {
        if (grid==4) { reason=tr("topSolar"); return }
        job="Solar +22 MWh"; fee=390+170*grid; parts=35
    }
    if (order=="b") { trade=min(40,tank()-E); job="Buy MWh" }
    if (order=="s") { trade=-min(40,E); job="Sell MWh" }
    if (order=="b" || order=="s") {
        if (trade==0) { reason=tr("noSpace"); return }
        job=sprintf("%s (%.3f)",job,max(trade,-trade))
        fee=round3(trade*ex*(trade>0 ? 1.03 : 0.97))
    }
    if (fee>max(0,H) || parts>P) reason=tr("noFunds")
}
function execute_order() {
    post(job,-parts,trade,-fee)
    if (order=="m") hp=min(100,hp+26)
    if (order=="f") drift=max(0,drift-35)
    if (order=="u") tier++
    if (order=="g") grid++
}
function autopilot() {
    order="-"; load=(E>100 ? 100 : 80); tax=(demand<0.85 ? 25 : 15)
    guard=(drift>22 ? 2 : 1); sale=(P<185 ? 25 : 50)
    if (drift>=50 && H>=65) order="f"
    else if (hp<74 && H>=55) order="m"
    else if (grid<tier && H>=540+170*grid && P>=35) order="g"
    else if (tier<tiers && H>=cost[tier+1]+160 && P>=chip[tier+1]) order="u"
    else if (grid<4 && H>=570+170*grid && P>=35) order="g"
    else if (E<12 && H>=round3(40*ex*1.03)) order="b"
}
function trigger_event(    draw) {
    draw=random01()*weight
    for (ev=1; ev<nx && draw>=cutoff[ev]; ev++) {}
    log_event(label[ev])
}
function calc_market_tick(    fair,scarcity) {
    demand=round3(clip(0.74*demand+0.26*target[tax]+pass[tax]*shock[ev]-0.08*breach,0.45,1.6))
    fair=1.72*demand*2/(1+sold/105)
    scarcity=(40+drawMW+2*guard+max(trade,0))/(40+generated+max(-trade,0))
    px=round3(clip(0.65*px+0.35*fair,0.45,3.8))
    ex=round3(clip(0.60*ex+0.40*0.85*scarcity^0.85,0.28,3.2))
}
function tick(preview,    interest,wanted,gross,util,over,odds) {
    previewing=preview; if (preview) delete flow
    w++; rows=""
    interest=(H<0 ? H*debit : min(H,5000)*credit)
    execute_order()
    trigger_event()
    post("Reserve interest",0,0,interest)
    post("Storage decay",0,-0.035*E,0)
    generated=round3(solar()*sunlight[ev])
    post("Generation",0,generated,0)
    post("Plant and cluster",0,0,-rent[tier]-9-4*grid)
    post("Containment",0,-2*guard,-8*guard)
    wanted=cap[tier]*(load/100)*(0.55+0.0045*hp)
    gross=round3(min(wanted,E/power[tier]))
    drawMW=round3(min(E,gross*power[tier]))
    if (gross+0.001<wanted) log_event("Power throttled")
    post("Inference",gross,-drawMW,0)
    post("UBI transfer",-gross*tax/100,0,0)
    ubiOut=round3(gross*tax/100)
    if (E>tank()) post("Curtailment",0,tank()-E,0)

    util=gross/cap[tier]; over=max(0,util-0.85)
    hp=round3(max(0,hp-0.75-2.2*util^2-9*max(0,util-1)-wear[ev]))
    drift=max(0,drift+1+5*util^2+22*over+(100-hp)/28-5.4*guard+hazard[ev])
    odds=clip((drift-18)*0.005-0.012*guard,0,0.6)
    risk=100*odds; curtailed=max(0,wanted-gross)
    breach=(!preview && random01()<odds)
    if (breach) {
        log_event("Rogue breach")
        post("Rogue diversion",-P*0.24,0,-45)
        drift+=11; hp=max(0,hp-7)
    }
    drift=round3(min(100,drift)); hp=round3(hp)
    sold=round3(P*sale/100)
    post("Compute auction",-sold,0,px*sold/(1+0.001*sold))
    calc_market_tick()
    if (hp<=0) status="OFFLINE"
    else if (drift>=100) status="TAKEOVER"
    else if (H < -250) status="INSOLVENT"
    if (status!="ACTIVE") log_event(status)
    if (!preview) commit_week()
}
# Market wire. Rich interprets the style tokens, the plain terminal strips them.
function ink(style,s) { return "[" style "]" s "[/]" }
function delta(v,f)   { return ink(v>0?"up":v<0?"down":"muted",sprintf(f,v)) }
function box(c,t,b)   { print "@" c "|" t "|" b }
# Price signals, never inventory curves. Each series has its own scale.
function spark(a,    i,k,start,lo,hi,s) {
    start=max(1,n-19); lo=hi=a[start]; s=""
    for (i=start;i<=n;i++) { lo=min(lo,a[i]); hi=max(hi,a[i]) }
    for (i=start;i<=n;i++) {
        k=hi==lo ? 4 : int(7*(a[i]-lo)/(hi-lo)+0.00001)
        s=s substr("01234567",1+k,1)
    }
    return sprintf("%20s",s)
}

# The storage language is invariant. Localise only the human-facing output.
$1=="Z" {
    dictionary[$2]=$(col)
    if (second) other[$2]=$(second)
    if ($2=="native") for (language=3;language<=NF;language++) native[language-2]=$language
}
$1=="J" { item[++items]=$2; jp[items]=$3; je[items]=$4; jh[items]=$5 }
function tr(id) { return dictionary[id] }
# With LC_ALL=C, mawk counts bytes. Count the display cells of our alphabets.
function pad(s,width,    plain) {
    plain=s
    gsub(/\340\270[\261\264-\272]|\340\271[\207-\216]/,"",plain)
    gsub(/[\200-\277]/,"",plain)
    return s sprintf("%*s",max(0,width-length(plain)),"")
}
function setup(    i) {
    split("quiet bloom dust rush strike coolant fork",ids," ")
    for (i=1;i<=nx;i++) eventKey[label[i]]=ids[i]
    eventKey["Power throttled"]="throttle"; eventKey["Rogue breach"]="breach"
    eventKey["Charter issued"]="start"
    split("load ubi guard sale",axes," "); dictionary["ubi"]="UBI"
    split("40 60 80 100 120",loads," "); split("5 15 25 35",taxes," "); split("0 25 50 75 100",sales," ")
}
function translateEvents(s,    row,i,event,out) {
    split(s,row," / ")
    for (i=1;i<=length(row);i++) {
        event=row[i]
        out=out (i==1?"":" · ") tr(event in eventKey?eventKey[event]:event)
    }
    return out
}
function footer(main) {
    print "! [Enter] " tr(main?"settle":"back") "   [K] " tr("charts") "   [E] " tr("news") "   [J] " tr("journal") "   [?] " tr("help") "   [Q] " tr("exit")
    print "[I] " tr("language") " · " native[col-2] "   [P] " tr("parallel") " · " (second?native[second-2]:tr("none")) "   [D] " tr("compare")
}
function languages(    i) {
    box("sea",tr("language"),"GRIDFALL 2.0")
    for (i=1;i<=length(native);i++) print "[" i "] " ink(i==col-2?"up":"body",native[i]) (i==col-2?"  ◆":"")
    print ""; print tr("langHint"); print tr("parallelHint")
}
function help(    i) {
    box("sea",tr("ruleTitle"),"GRIDFALL 2.0")
    for (i=1;i<=13;i++) print ink(i==13?"down":i==11?"sky":"body",tr("rule" i))
    print tr("parallelHint"); print tr("compareHint")
}
function ledgerName(s,    orig,keys,i) {
    split("Opening grant|Reserve interest|Storage decay|Generation|Plant and cluster|Containment|Inference|UBI transfer|Curtailment|Compute auction|Rogue diversion",orig,"[|]")
    split("opening interest decay generation plant safety inference ubiEntry cut computeSale breach",keys," ")
    for (i=1;i<=11;i++) if (orig[i]==s) return tr(keys[i])
    if (s~/^Service /) return tr("repair")
    if (s~/^Purge /) return tr("purge")
    if (s~/^Buy MWh/) return tr("powerBuy")
    if (s~/^Sell MWh/) return tr("powerSell")
    if (s~/^Solar /) return tr("expand")
    if (s~/^Fit (Vector|Helix)$/) return tr("upgrade") " " substr(s,5)
    return "?"
}
function legs(itemName,a,b,c) {
    print pad(itemName,26) delta(a/1000,"%+13.3f") delta(b/1000,"%+13.3f") delta(c/1000,"%+13.3f")
}
function journal(    i,a,b,c) {
    box("sky",tr("journal"),tr("week") " " w)
    printf "%s%13s%13s%13s\n",pad(tr("record"),26),"PFh","MWh","HAC"
    for (i=1;i<=items;i++) {
        legs(ledgerName(item[i]),jp[i],je[i],jh[i]); a+=jp[i]; b+=je[i]; c+=jh[i]
    }
    print ""; legs(tr("change"),a,b,c)
}
function quoteLine(unit,a,future,c,    diff,f) {
    diff=(n>1 ? 100*(a[n]/a[n-1]-1) : 0)
    f=(c=="violet"?"%7.1f%%":"%8.3f")
    printf "%s %s %s  %s   %s %s\n",ink(c,pad(unit,11)),sprintf(f,a[n]),
        (n==1?"       -":delta(diff,"%+7.1f%%")),ink(c,"~" spark(a) "~"),sprintf(f,future),
        delta(100*(future/a[n]-1),"%+6.1f%%")
}
function holding(unit,old,now,id,prev,v,c,    k,bar) {
    k=clip(int(v/12.5+0.5),0,8)
    bar=substr("########",1,k) substr("........",1,8-k)
    printf "%-4s%11.2f%11.2f %s   %s %s %s%5.1f%%\n",unit,old,now,delta(now-old,"%+10.2f"),
        pad(tr(id),9),ink(c,"~" bar "~"),(prev<0?"    ":sprintf("%3d→",prev+0.5)),v
}
function bulletin(    key,tone,headline,impact,hint) {
    key=ids[ev]; headline=key "Title"; tone="gold"
    if (key=="quiet") {
        tone="sea"; headline="normalTitle"
        impact=sprintf("%s %.1f PFh   ·   UBI %.1f PFh   ·   %s %.1f MWh",tr("sale"),sold,ubiOut,tr("solar"),generated)
        if (curtailed>0.01) { tone="gold"; headline="lowEnergy" }
        else if (risk>8) { tone="down"; headline="riskTitle" }
        else if (hp<50) headline="wearTitle"
        else if (demand<0.85) headline="weakTitle"
        else if (px>pHist[n]*1.04) headline="riseTitle"
        else if (px<pHist[n]*0.96) headline="fallTitle"
        else if (E>=tank()) headline="fullTitle"
    } else if (key=="bloom" || key=="dust") {
        tone=key=="bloom"?"up":"gold"
        if (key=="bloom") hint=oldE>0?"surplusHint":"adjustLoad"
        else hint=(oldE>=tank()?"fullHint":curtailed>0.01?"shortHint":"enough")
        impact=sprintf("%s %+.0f%% → %.2f MWh   ·   %s",tr("solar"),100*(sunlight[ev]-1),generated,tr(hint))
    } else if (key=="rush" || key=="strike") {
        tone=key=="rush"?"up":"down"
        impact=sprintf("%s %+.0f %s   ·   [T] UBI %d%% → %+.1f %s",tr("shock"),shock[ev]*100,tr("points"),tax,shock[ev]*pass[tax]*100,tr("points"))
    } else if (key=="coolant") {
        tone="down"; impact=tr("health") " −12   ·   " tr("solar") " −12%   ·   " (oldHP<100?"[M] " tr("repair"):tr("adjustLoad"))
    } else {
        tone="down"; impact=tr("drift") " +18   ·   [C] " tr("guard") (oldD>0?"   ·   [F] " tr("purge"):"")
    }
    box(tone,sprintf("GRIDFALL  /  %s %d    %s %02d%s",tr("syndicate"),game,tr("week"),w,w<=52?"/52":" · " tr("openPlay")),
        sprintf("W%02d   %s",w-1,translateEvents(news)))
    print ink(tone,tr(headline))
    if (second) print ink("violet",other[headline])
    print impact
}

# Each alternative starts from the same saved row and the same random state.
function project(which,value,    a) {
    split(record,a,"\t")
    P=a[4]/1000; E=a[5]/1000; H=a[6]/1000; hp=a[7]; drift=a[8]; tier=a[9]; grid=a[10]
    w=a[3]; rng=a[15]; status=a[16]; px=a[17]; ex=a[18]; demand=a[19]
    load=(which==1?value:v[1]); tax=(which==2?value:v[2])
    guard=(which==3?value:v[3]); sale=(which==4?value:v[4])
    order=v[5]; quote_order(); issue=reason
    if (issue!="") { order="-"; quote_order() }
    tick(1)
}
function comparison(sideOnly,    i,q,selected,axis,countOptions,key) {
    axis=tr(axes[dimension]); key=substr("LTCV",dimension,1)
    if (!sideOnly) box("violet",tr("counter") "   /   [" key "] " axis,tr("sameShock"))
    if (!sideOnly) printf "%s%10s%11s%11s   %s %s %s\n",pad(axis,11),"Δ PFh","Δ MWh","Δ HAC",pad(tr("health"),9),pad(tr("drift"),9),tr("risk")
    countOptions=(dimension==3 || dimension==2) ? 4 : 5
    for (i=1;i<=countOptions;i++) {
        q=dimension==1?loads[i]:dimension==2?taxes[i]:dimension==3?i-1:sales[i]
        selected=(q==v[dimension]); project(dimension,q)
        if (op=="panel" && n<8 && width>=115)
            print selected+0,q (dimension==3?"/3":"%"),px,ex,drift > outlook
        if (sideOnly) continue
        printf "%s%s%s%s   %6.1f%%   %6.1f%%   %s\n",ink(selected?"focus":"body",sprintf("%s %3d%-6s",selected?">":" ",q,dimension==3?"/3":"%")),
            delta(P-oldP,"%+10.2f"),delta(E-oldE,"%+11.2f"),delta(H-oldH,"%+11.2f"),hp,drift,
            ink(risk>10?"down":"sea",sprintf("%6.1f%%",risk))
    }
    if (!sideOnly && countOptions==4) print ink("muted",tr(dimension==3?"rule5":"rule4"))
    project(0,0)
}
function flowcell(key,value) { return pad(tr(key),13) delta(value,"%+8.2f") }
function flows(    orderInfo) {
    orderInfo=sprintf("%s   %+.1f PFh   %+.1f MWh   %+.2f HAC",tr("order"),-parts,trade,-fee)
    box("gold",tr("flows"),fee || parts || trade ? orderInfo : tr("assume"))
    print "PFh   " flowcell("gross",flow["Inference",1]) "  " flowcell("ubi",flow["UBI transfer",1]) "  " flowcell("auction",flow["Compute auction",1])
    print "MWh   " flowcell("genShort",generated) "  " flowcell("draw",-drawMW-2*guard) "  " flowcell("waste",flow["Storage decay",2]+flow["Curtailment",2])
    print "HAC   " flowcell("revenue",flow["Compute auction",3]) "  " flowcell("running",flow["Plant and cluster",3]-8*guard) "  " flowcell("interest",flow["Reserve interest",3])
}
function wire(maxrows,    i,idx) {
    box("sea",tr("eventLog"),tr("vsLast"))
    print ink("muted",pad(tr("week"),10) " PFh       MWh      " pad(tr("drift"),10) " " tr("news"))
    for (i=n;i>=max(1,n-maxrows+1);i--) {
        idx=i-n+baseWeek
        printf "W%-4d %s %s  %6.1f%%   %s\n",idx,
            (i>1?delta(100*(pHist[i]/pHist[i-1]-1),"%+7.1f%%"):"       -"),
            (i>1?delta(100*(eHist[i]/eHist[i-1]-1),"%+7.1f%%"):"       -"),
            rHist[i],ink(history[i]~/breach/?"down":"body",translateEvents(history[i]))
    }
}
function chart(a,title,tone,    i,j,k,lo,hi,y,s,mark,span,h) {
    k=n-min(n-1,back); hi=lo=a[1]; span=max(1,min(3,int((width-18)/n)))
    h=max(5,min(36,height-12))
    for (i=1;i<=n;i++) { hi=max(hi,a[i]); lo=min(lo,a[i]) }
    box(tone,tr("chartTitle") "   /   " title,"[1] PFh  [2] MWh  [3] " tr("demand") "  [4] " tr("drift"))
    print ink("muted",sprintf("W%02d – W%02d    ·    %s %.3f    %s %.3f",w-n+1,w,tr("low"),lo,tr("high"),hi))
    for (j=h-1;j>=0;j--) {
        s=""
        for (i=1;i<=n;i++) {
            y=clip((hi==lo?h*4:1+int((h*8-1)*(a[i]-lo)/(hi-lo)+0.00001))-8*j,0,8)
            mark=y>0?"~" (y-1) "~":(i==k?"|":" ")
            mark=mark (span>=2?mark:"") (span>=3?mark:"")
            s=s (i==k ? "[focus]" mark "[/]" : mark)
        }
        printf "%8.3f  %s\n",lo+(hi-lo)*(j+1)/h,ink(tone,s)
    }
    printf "%8.3f  %s\n",lo,ink("gold",sprintf("%*s^",(k-1)*span,""))
    printf "W%02d   %s  %s    %s\n",w+k-n,ink(tone,sprintf("%.3f",a[k])),
        (k>1?delta(a[k]-a[k-1],"%+.3f"):""),translateEvents(history[k])
    print ink("muted",tr("scrub"))
}
function buttons(a,b,c,d) { print pad(a,19) pad(b,17) pad(c,17) d }
function panel(    selected,flag,info,room,showCost) {
    oldP=P; oldE=E; oldH=H; oldHP=hp; oldD=drift
    if (status!="ACTIVE") {
        box("down","GRIDFALL  /  " tr(status),tr("week") " " w)
        printf "%s   %.2f PFh   %.2f MWh   %.2f HAC\n",tr("end"),P,E,H
        print translateEvents(news); print tr("restart"); return
    }
    quote_order(); selected=tr("hold")
    if (order=="u") selected=tr("upgrade") " " name[tier+1]
    if (order=="m") selected=tr("repair")
    if (order=="f") selected=tr("purge")
    if (order=="g") selected=tr("expand")
    if (order=="b" || order=="s") selected=sprintf("%+.2f MWh",trade)
    if (fee) selected=selected sprintf("  %+.2f HAC",-fee)
    if (parts) selected=selected sprintf("  -%d PFh",parts)
    showCost=fee || parts
    project(0,0); bulletin()
    if (op=="compare") {
        comparison(); print ink("muted",tr("compareHint"))
        if (issue!="") print ink("down",tr("blocked") "   " issue)
        flows(); return
    }
    print axes[dimension],px,ex,drift > outlook
    box("sea",tr("market") "   /   " tr("unit"),"* " tr("assume"))
    print ink("muted","            " pad(tr("close"),12) " 1W      " pad(tr("history") " 20 W",23) pad(tr("plan") "*",10) tr("trend"))
    quoteLine("PFh",pHist,px,"sky"); quoteLine("MWh",eHist,ex,"gold"); quoteLine(tr("demand"),dHist,demand*100,"violet")
    info=sprintf("%s %d PFh/W  ·  %s %d  ·  %s %d MWh",name[tier],cap[tier],tr("solar"),solar(),tr("tank"),tank())
    box("sky",tr("ops") "   /   " info,"")
    print ink("muted","          " pad(tr("now"),11) pad(tr("plan") "*",11) pad(tr("change"),10) pad(tr("safety"),15) tr("now") "→" tr("plan") "*")
    holding("PFh",oldP,P,"health",oldHP,hp,hp<35?"down":"up")
    holding("MWh",oldE,E,"drift",oldD,drift,drift>50?"down":"gold")
    holding("HAC",oldH,H,"risk",-1,risk,risk>10?"down":"sea")
    buttons("[L] " tr("load") " " load "%","[T] UBI " tax "%","[C] " tr("guard") " " guard "/3","[V] " tr("sale") " " sale "%")
    buttons("[B] " tr("powerBuy"),"[S] " tr("powerSell"),"[M] " tr("repair"),"[F] " tr("purge"))
    buttons("[U] " tr("upgrade"),"[G] " tr("expand"),"[N] " tr("cancel"),"[A] " tr("auto"))
    flag=(curtailed>0.01?sprintf("%s -%.1f PFh",tr("throttle"),curtailed):"")
    if (status!="ACTIVE") flag=tr("alert") "   " tr(status)
    if (issue!="") print ink("down",tr("blocked") "   " issue "  " (showCost?selected:""))
    else print ink("gold",tr("plan") "   " selected) "    " ink("down",flag)
    room=height-24-(second>0)
    if (room>=8) { comparison(); room-=8 }
    else if (n<8 && width>=115) comparison(1)
    if (room>=5) { flows(); room-=5 }
    if (room>=4) wire(room-3)
}
END {
    if (!n || !nx || !tiers || !(tax in target)) { print tr("errState") > "/dev/stderr"; exit 2 }
    if (plan!="") {
        split(plan,v," "); load=v[1]; tax=v[2]; guard=v[3]; sale=v[4]; order=v[5]
    }
    if (op!="auto" && op!="settle" && op!="report") {
        setup(); baseWeek=w
        if (op=="panel" || op=="compare") panel()
        if (op=="wire") wire(max(1,height-7))
        if (op=="journal") journal()
        if (op=="rules") help()
        if (op=="languages") languages()
        if (op=="chart") {
            if (asset==1) chart(pHist,"HAC / PFh","sky")
            if (asset==2) chart(eHist,"HAC / MWh","gold")
            if (asset==3) chart(dHist,tr("demand") " (%)","violet")
            if (asset==4) chart(rHist,tr("drift") " (%)","down")
        }
        footer(op=="panel")
    }
    if (op=="report") {
        printf "game=%d seed=%d week=%d status=%s PFh=%.3f MWh=%.3f HAC=%.3f ",game,seed,w,status,P,E,H
        printf "health=%.3f drift=%.3f tier=%s grid=%d HAC_per_PFh=%.3f HAC_per_MWh=%.3f\n",hp,drift,name[tier],grid,px,ex
    }
    if (op=="auto" || op=="settle") {
        for (turn=0;turn<count && status=="ACTIVE";turn++) {
            if (op=="auto") autopilot()
            quote_order()
            if (reason!="") {
                if (op=="auto") { print reason > "/dev/stderr"; exit 3 }
                print reason > notice
                break
            }
            tick()
        }
    }
}
AWK
    : > "$tmp/entries"
}

model() {
    awk -F '\t' -v width="${cols:-80}" -v height="${lines:-24}" -v asset="${asset:-1}" \
        -v back="${back:-0}" -v op="$1" -v count="${2:-1}" -v plan="${plan:-}" \
        -v credit="${rates[0]}" -v debit="${rates[1]}" -v outlook="$tmp/outlook" \
        -v notice="$tmp/notice" -v col="$column" -v second="$parallel" -v dimension="$topic" \
        -f "$tmp/engine.awk" "$tmp/dictionary" "$tmp/rules" "$tmp/state" "$tmp/entries"
}

# Terminal presentation. Cache capabilities and paint one buffered frame per key.
init_ui() {
    local normal show leave colors
    home=$(tput cup 0 0) || die "tput cup / --turns N"
    el=$(tput el); ed=$(tput ed); normal=$(tput sgr0 || :)
    show=$(tput cnorm || :); leave=$(tput rmcup || :)
    restore="$normal$show$leave"
    accent=''; colors=$(tput colors || :)
    if [[ -z ${NO_COLOR+x} ]] && (( ${colors:-0} >= 8 )); then
        accent="$(tput bold || :)$(tput setaf 6 || :)"
    fi
    reset_style=$normal
    tput smcup || :
    tput civis || :
    page=panel message='' asset=1 back=0 rich=0
    resized=0
    trap 'resized=1' WINCH
    if ((large)); then request_window; fi
    if [[ ${GRIDFALL_PLAIN:-0} != 1 ]] && command -v python3 >/dev/null; then
        start_painter
    fi
}

# XTWINOPS is optional. Read the actual size on each frame, even when ignored.
request_window() {
    local h w
    h=$(tput lines); w=$(tput cols); original="$h;$w"
    if ((h<43)); then h=43; fi
    if ((w<128)); then w=128; fi
    if [[ $original != "$h;$w" ]]; then
        requested="$h;$w"
        printf '\033[8;%st' "$requested"
    fi
}

# One optional Rich process owns only presentation. The shell keeps the screen,
# controls, database and game loop if Python or the renderer is unavailable.
start_painter() {
    cat > "$tmp/display.py" <<'PY'
import io, sys, re
from pathlib import Path
from rich.console import Console, Group
from rich.panel import Panel
from rich.table import Table
from rich.text import Text
from rich.theme import Theme

root=Path(sys.argv[1])
pal=dict(sea="#53dbce",sky="#62bcff",gold="#ffc56b",up="#6ad6a2",down="#ff7185",
         muted="#91a4bf",body="#dde7f8",violet="#c0a0ff",focus="bold #152436 on #ffcb70",
         key="bold #60e5d8 on #203944")
theme=Theme(pal)
locales={}
for row in (root/"dictionary").read_text().splitlines():
    _,key,*values=row.split("\t")
    locales[key]=values
def tr(key): return locales[key][column-3]
def markup(s):
    s=re.sub(r"~([0-7 #.]+)~",lambda m:m[1].translate(str.maketrans("01234567#.","▁▂▃▄▅▆▇█▰▱")),s)
    if colors!="off":
        s=re.sub(r"\[([A-Z0-9?]|Enter)\]",r"[key] \1 [/]",s)
    return Text.from_markup(s,style="body",emoji=False)
def frames():
    content=(root/"screen").read_text().rstrip("\n").split("\n! ")
    groups=[]
    for section in content[0].lstrip("@").split("\n@"):
        header,*lines=section.splitlines()
        color,title,sub=header.split("|",2)
        texts=[markup(x) for x in lines]
        if title.startswith("GRIDFALL") and "   " in lines[0] and tr("end") not in lines[0]:
            texts[0].stylize("bold #101827 on "+pal[color],0,texts[0].plain.index("   "))
        groups.append(Panel(Group(*texts),title=Text(" "+title+" ",style="bold "+pal[color]),
            subtitle=Text(" "+sub+" ",style="muted") if sub else None,title_align="left",
            subtitle_align="right",border_style=color,padding=(0,1)))
    return Group(*groups,*(markup(x) for x in content[-1].splitlines()))
def sidebar(width,available):
    rows=[x.split("\t") for x in (root/"state").read_text().splitlines()][-min(52,width-5):]
    head,*options=[line.split() for line in (root/"outlook").read_text().splitlines()]
    axis=head[0]
    def compare(index,color,h):
        # During the first seven turns the sidebar compares real alternatives.
        # Once enough closes exist it switches to price and drift history.
        series=[(selected=="1",label,float(values[index])) for selected,label,*values in options]
        peak=max(x for _,_,x in series) or 1
        stride=2 if h>=len(series)*2-1 else 1
        lines=[]
        for selected,label,value in series:
            length=round((width-22)*value/peak)
            line=Text()
            line.append(f"{'>' if selected else ' '}{label:>5}  ",style="focus" if selected else "muted")
            line.append(" " + "█"*length,color if not selected else "body")
            line.append("░"*(width-22-length),"#35475f")
            line.append(f" {value:7.3f}","body" if selected else color)
            lines.append(line)
        padded=Text("\n"*stride).join(lines)
        blank=h-1-(len(lines)-1)*stride
        out=Text("\n"*(blank//2))
        out.append(padded)
        out.append("\n"*(blank-blank//2))
        return out
    def plot(field,name,color,index,h):
        v=[float(row[field]) for row in rows]; lo,hi=min(v),max(v)
        out=Text()
        if options:
            out=compare(index,color,h)
            subtitle=("UBI" if axis=="ubi" else tr(axis))+"  /  "+tr("plan")+"*"
        else:
            for y in reversed(range(h)):
                shade="#"+"".join(f"{int(b*(0.43+y*0.56/(h-1))):02x}" for b in bytes.fromhex(pal[color][1:]))
                for i,x in enumerate(v):
                    level=(x-lo)/(hi-lo) if hi!=lo else .5
                    b=max(0,min(8,1+round(level*(h*8-1))-8*y))
                    out.append(" ▁▂▃▄▅▆▇█"[b],"body" if i==len(v)-1 else color if b<8 else shade)
                if y:out.append("\n")
            subtitle=f"{lo:.3f} – {hi:.3f}  /  {len(v)} W"
        return Panel(out,title=f"{name}   {v[-1]:.3f}",subtitle=subtitle,border_style=color,title_align="left")
    h,extra=divmod(max(21,available)-6,3)
    return Group(plot(16,"PFh","sky",0,h+(extra>0)),
                 plot(17,"MWh","gold",1,h+(extra>1)),
                 plot(7,tr("drift")+" %","down",2,h))

print("ready",flush=True)
for request in sys.stdin:
    page,width,colors,height,column=request.split()
    width,height,column=map(int,(width,height,column))
    buf=io.StringIO()
    con=Console(file=buf,width=width,force_terminal=True,highlight=False,theme=theme,
                color_system=None if colors=="off" else colors,legacy_windows=False)
    board=frames()
    if page=="panel" and width>=114 and (root/"outlook").is_file():
        right=min(58,width-79)
        grid=Table.grid(padding=(0,1),expand=True)
        grid.add_column(ratio=1); grid.add_column(width=right)
        used=len(con.render_lines(board,con.options.update(width=width-right-1),pad=False))
        grid.add_row(board,sidebar(right,min(height-1,used))); board=grid
    con.print(board,overflow="crop",no_wrap=True)
    sys.stdout.write(buf.getvalue().rstrip("\n")+"\0");sys.stdout.flush()
PY
    coproc PAINT { exec python3 -I "$tmp/display.py" "$tmp" 9>&- 2>"$tmp/paint.log"; }
    local ready
    paint_out=${PAINT[0]:-} paint_in=${PAINT[1]:-}
    [[ -n $paint_out ]] || return 0
    if IFS= read -r -t 3 -u "$paint_out" ready && [[ $ready == ready ]]; then rich=1; fi
    palette=off
    if [[ -n $accent ]]; then
        palette=standard
        if ((colors>=256)); then palette=256; fi
        if [[ ${COLORTERM:-} =~ ^(truecolor|24bit)$ ]]; then palette=truecolor; fi
    fi
}
read_plan() {
    local state
    state=$(awk -F '\t' 'END {print $2,$3,$16,$11,$12,$13,$14}' "$tmp/state")
    read -r game week status load tax guard sale <<< "$state"
    order=- back=0
}
plain_screen() {
    awk -F '[|]' -v a="$accent" -v z="$reset_style" '
        /^@/{heading=$2; sub(/^[^|]*[|]/,""); sub(/^[^|]*[|]/,"")
             w=heading $0; gsub(/[\200-\277]/,"",w)
             print a "+-- " heading ($0==""?"":(length(w)>71?"\n    ":" / ") $0) z; next}
        {gsub(/\[[a-z\/]+\]|^! /,"")
         count=split($0,v,"~"); out=""
         for(i=1;i<=count;i++)
            if(i%2) out=out v[i]
            else for(j=1;j<=length(v[i]);j++){
                b=substr(v[i],j,1); out=out (b~/[0-7]/?substr(".:-=+*#@",b+1,1):b)
            }
         print "  " out}' "$tmp/screen"
}
render_ui() {
    local cols lines body frame
    resized=0
    cols=$(tput cols); lines=$(tput lines)
    if ((cols < 80 || lines < 24)); then
        printf '%s%s%s' "$home" "${msg[resize]}" "$ed"
        small=1; return
    fi
    small=0
    plan="$load $tax $guard $sale $order"
    if [[ $status != ACTIVE ]]; then rm -f -- "$tmp/outlook"; fi
    if [[ $page == journal ]]; then
        db "SELECT 'J',item,pfh_m,mwh_m,hac_m FROM ledger
            WHERE game=$game AND week=$week ORDER BY rowid;" > "$tmp/entries"
    fi
    model "$page" > "$tmp/screen"
    if ((rich)); then
        if ! { printf '%s %s %s %s %s\n' "$page" "$((cols-1))" "$palette" "$lines" "$column" >&"$paint_in" &&
               IFS= read -r -d '' -t 3 -u "$paint_out" body; } 2>/dev/null; then rich=0; fi
    fi
    if ((!rich)); then body=$(plain_screen); fi
    frame=$body
    if [[ -n $message ]] && ((lines>=25 || !parallel)); then frame+=$'\n'"$accent  $message$reset_style"; fi
    printf '%s%s%s%s' "$home" "${frame//$'\n'/$el$'\n'}" "$el" "$ed"
}
cycle() {
    local -n setting=$1
    shift
    local first=$1 value prev=''
    for value in "$@"; do
        if [[ $prev == "$setting" ]]; then setting=$value; return; fi
        prev=$value
    done
    setting=$first
}

handle_input() {
    local key action rc
    # Idle terminals need no repaint. Redraw on SIGWINCH even without a key.
    while :; do
        if IFS= read -rsn1 -t 0.35 key; then break; else rc=$?; fi
        if ((resized)); then resized=0; return; fi
        if ((rc<=128)); then exit 0; fi
    done
    # Cursor keys scrub the chart. Never let an escape code settle a week.
    if [[ $key == $'\e' ]]; then
        if IFS= read -rsn1 -t 0.05 key && [[ $key == '[' || $key == O ]]; then
            while IFS= read -rsn1 -t 0.05 key && [[ ! $key =~ [@-~] ]]; do :; done
        fi
        case $key in D|A) key=, ;; C|B) key=. ;; *) return ;; esac
    fi
    key=${key,,}; message=''
    if [[ $key == q ]]; then exit 0; fi
    if ((small)); then return; fi
    case $key in
        '?') page=rules; return ;;
        i) if [[ $page != languages ]]; then previous=$page; fi; page=languages; return ;;
        p) cycle parallel 0 "${columns[@]}"
           if ((parallel==column)); then cycle parallel 0 "${columns[@]}"; fi
           return ;;
        d) if [[ $page == compare ]]; then cycle topic 1 2 3 4; fi
           page=compare; return ;;
        j) page=journal; return ;;
        k) page=chart; return ;;
        e) page=wire; return ;;
    esac
    if [[ $page == languages ]]; then
        if [[ $key =~ ^[1-9]$ ]] && ((key<=${#tongues[@]})); then select_lang "${tongues[key-1]}"; fi
        page=$previous
        return
    fi
    if [[ $page == chart ]]; then
        case $key in
            [1-4]) asset=$key; return ;;
            ,) if ((back<51 && back<week)); then ((back+=1)); fi; return ;;
            .) if ((back>0)); then back=$((back-1)); fi; return ;;
        esac
    fi
    if [[ $page != panel ]]; then
        if [[ $page != compare || $key != [ltcv] ]]; then page=panel; return; fi
    fi
    if [[ $status != ACTIVE ]]; then return; fi
    case $key in
        l) topic=1; cycle load 40 60 80 100 120 ;;
        t) topic=2; cycle tax 5 15 25 35 ;;
        c) topic=3; cycle guard 0 1 2 3 ;;
        v) topic=4; cycle sale 0 25 50 75 100 ;;
        m|f|u|g|b|s|n) order=$key ;;
        ''|' '|a)
            action=settle
            if [[ $key == a ]]; then action=auto; fi
            : > "$tmp/notice"
            model "$action" | db
            if [[ -s $tmp/notice ]]; then message="${msg[blocked]}   $(<"$tmp/notice")"; return; fi
            snapshot
            read_plan
            if [[ $week == 52 && $status == ACTIVE ]]; then message="${msg[won]}"; fi ;;
        *) message="${msg[unknown]}" ;;
    esac
}

main() {
    local code default=en
    case ${system_locale,,} in c|c.*|posix) default=de ;; esac
    for code in "${tongues[@]}"; do
        if [[ ${system_locale,,} == "$code"* ]]; then default=$code; fi
    done
    select_lang "${GRIDFALL_LANG:-$default}"
    parse_args "$@"
    dependencies
    tmp=$(mktemp -d /tmp/gridfall.XXXXXXXX)
    load_config
    build_engine
    db_init
    snapshot
    if ((interactive)); then
        init_ui
        read_plan
        while :; do render_ui; handle_input; done
    fi
    if ((turns > 0)); then
        model auto "$turns" | db
        snapshot
    fi
    model report
}
main "$@"
