# Gridfall

[English manual](../README.md) · [Deutsch](#deutsch) · [ไทย](#ไทย) · [Македонски](#македонски)

## Deutsch

```sh
bash gridfall-2.0.sh --lang de --large
```

Versorge dein Rechenzentrum 52 Wochen lang. Rechenzeit (PFh) lässt sich gegen Aufmerksamkeit (HAC) verkaufen. Dazu brauchst du Strom (MWh). Zu viel Last beschleunigt den Verschleiss und erhöht das Risiko, dass die KI ausser Kontrolle gerät.

1. Lies die Meldung oben. Mit **P** liest du dieselbe Schlagzeile in einer zweiten Sprache. Mit **I** wechselst du die gesamte Oberfläche.
2. Ändere Last (**L**), UBI-Abgabe (**T**), Wachen (**C**) und Verkaufsanteil (**V**). **D** vergleicht die möglichen Einstellungen bei demselben Ereignis. Alle Prognosen setzen voraus, dass die KI unter Kontrolle bleibt.
3. Pro Woche kannst du einen Auftrag vormerken. Beispielsweise kaufst du mit **B** Strom, mit **S** verkaufst du ihn. **N** löscht den Auftrag.
4. **Enter** kehrt aus der Detailansicht zurück. Auf dem Hauptbildschirm rechnet **Enter** die Woche ab. **J** zeigt die Buchungen. **Q** beendet das Spiel. Die letzte abgerechnete Woche bleibt in `./economy.db` gespeichert.

Die Option `--new` beginnt eine neue Partie und behält die bisherigen. **`--reset` ersetzt die neueste Partie dauerhaft.**

## ไทย

```sh
bash gridfall-2.0.sh --lang th --large
```

ดูแลศูนย์ข้อมูลให้อยู่รอด 52 สัปดาห์ ใช้พลังงานไฟฟ้า (MWh) ผลิตกำลังประมวลผล (PFh) แล้วขายเพื่อรับเครดิตความสนใจจากมนุษย์ (HAC) หากเดินเครื่องหนักเกินไป อุปกรณ์จะเสื่อมเร็วและ AI อาจหลุดการควบคุม

1. อ่านข่าวประจำสัปดาห์ กด **P** เพื่อดูพาดหัวอีกภาษา หรือกด **I** เพื่อเปลี่ยนภาษาทั้งเกม
2. ปรับโหลดด้วย **L** ส่วนแบ่งรายได้พื้นฐานถ้วนหน้า (UBI) ด้วย **T** จำนวนยามด้วย **C** และสัดส่วนที่จะขายด้วย **V** กด **D** เพื่อเทียบแผนภายใต้เหตุการณ์เดียวกัน ทุกแผนสมมติว่า AI ยังอยู่ในการควบคุม
3. เลือกคำสั่งได้สัปดาห์ละหนึ่งรายการ เช่น กด **B** เพื่อซื้อไฟหรือ **S** เพื่อขายไฟ กด **N** เพื่อยกเลิกคำสั่ง
4. กด **Enter** เพื่อกลับจากหน้ารายละเอียด เมื่ออยู่หน้าหลัก กด **Enter** เพื่อจบสัปดาห์ กด **J** เพื่อดูบัญชี และ **Q** เพื่อออก เกมบันทึกสัปดาห์ล่าสุดที่เล่นจบไว้ใน `./economy.db`

ใช้ `--new` เพื่อเริ่มเกมใหม่และเก็บเกมเดิมไว้ **`--reset` จะลบเกมล่าสุดแล้วเริ่มใหม่ โดยกู้คืนเกมนั้นไม่ได้**

## Македонски

![Првата недела со македонски менија и германски наслов.](market-mk.png)

```sh
bash gridfall-2.0.sh --lang mk --large
```

Управувај со центарот за податоци 52 недели. Користи електрична енергија (MWh) за да обезбедиш пресметковна моќ (PFh). Продавај ја за кредити за човечко внимание (HAC). Преголемиот товар ја троши опремата и го зголемува ризикот вештачката интелигенција да излезе од контрола.

1. Прочитај ја неделната вест. Со **P** се прикажува наслов и на втор јазик. Со **I** се менува јазикот на целата игра.
2. Избери товар со **L**, стапка на универзален основен доход (UBI) со **T**, број на чувари со **C** и удел за продажба со **V**. Со **D** спореди ги плановите за истиот настан. Сите проекции претпоставуваат дека ВИ останува под контрола.
3. Избери еден налог неделно. На пример, купи струја со **B** или продај со **S**. Со **N** откажи го налогот.
4. Од деталниот приказ се враќаш со **Enter**. На главниот екран со **Enter** ја завршуваш неделата. Со **J** ги гледаш трансакциите, а со **Q** излегуваш од играта. Последната завршена недела се зачувува во `./economy.db`.

Со `--new` почнуваш нова игра и ги задржуваш претходните. **Со `--reset` трајно се заменува најновата игра.**
