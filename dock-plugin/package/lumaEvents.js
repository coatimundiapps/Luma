// Lecture et calcul des événements Luma pour le plugin de dock.
// Le cache de l'application est lu en lecture seule : ~/.config/luma/events_cache.json
// Aucune dépendance : le fichier est importé comme ressource JavaScript QML.

var CODES = { "SU": 0, "MO": 1, "TU": 2, "WE": 3, "TH": 4, "FR": 5, "SA": 6 };

// ============================================================
// Langues
// Le widget suit la langue de Luma (config.json), sinon celle du bureau.
// ============================================================
var LANGS = {
    en: {
        events: "EVENTS", none: "No event", open: "Open Luma",         today: "Today", allDay: "all day",
        upcoming: "NEXT DAYS", snooze: "Snooze", dateFmt: "{dow}, {month} {d}, {y}",
        months: ["January", "February", "March", "April", "May", "June",
                 "July", "August", "September", "October", "November", "December"],
        daysShort: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"],
        daysLong: ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday",
                   "Friday", "Saturday"],
        header: ["M", "T", "W", "T", "F", "S", "S"]
    },
    fr: {
        events: "ÉVÉNEMENTS", none: "Aucun événement", open: "Ouvrir Luma",
        today: "Aujourd'hui", allDay: "journée",
        upcoming: "PROCHAINS JOURS", snooze: "Reporter",
        dateFmt: "{dow} {d} {month} {y}",
        months: ["janvier", "février", "mars", "avril", "mai", "juin",
                 "juillet", "août", "septembre", "octobre", "novembre", "décembre"],
        daysShort: ["dim.", "lun.", "mar.", "mer.", "jeu.", "ven.", "sam."],
        daysLong: ["dimanche", "lundi", "mardi", "mercredi", "jeudi",
                   "vendredi", "samedi"],
        header: ["L", "M", "M", "J", "V", "S", "D"]
    },
    de: {
        events: "TERMINE", none: "Keine Termine", open: "Luma öffnen",
        today: "Heute", allDay: "ganztägig",
        upcoming: "NÄCHSTE TAGE", snooze: "Später",
        dateFmt: "{dow}, {d}. {month} {y}",
        months: ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli",
                 "August", "September", "Oktober", "November", "Dezember"],
        daysShort: ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"],
        daysLong: ["Sonntag", "Montag", "Dienstag", "Mittwoch", "Donnerstag",
                   "Freitag", "Samstag"],
        header: ["M", "D", "M", "D", "F", "S", "S"]
    },
    es: {
        events: "EVENTOS", none: "Ningún evento", open: "Abrir Luma",
        today: "Hoy", allDay: "todo el día",
        upcoming: "PRÓXIMOS DÍAS", snooze: "Posponer",
        dateFmt: "{dow}, {d} de {month} de {y}",
        months: ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio",
                 "agosto", "septiembre", "octubre", "noviembre", "diciembre"],
        daysShort: ["dom.", "lun.", "mar.", "mié.", "jue.", "vie.", "sáb."],
        daysLong: ["domingo", "lunes", "martes", "miércoles", "jueves",
                   "viernes", "sábado"],
        header: ["L", "M", "X", "J", "V", "S", "D"]
    },
    ja: {
        events: "予定", none: "予定はありません", open: "Luma を開く",
        today: "今日", allDay: "終日",
        upcoming: "次の予定", snooze: "後で",
        dateFmt: "{y}年{month}{d}日（{dowShort}）",
        months: ["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月",
                 "9月", "10月", "11月", "12月"],
        daysShort: ["日", "月", "火", "水", "木", "金", "土"],
        daysLong: ["日曜日", "月曜日", "火曜日", "水曜日", "木曜日",
                   "金曜日", "土曜日"],
        header: ["月", "火", "水", "木", "金", "土", "日"]
    },
    pt: {
        events: "EVENTOS", none: "Nenhum evento", open: "Abrir Luma",
        today: "Hoje", allDay: "dia inteiro",
        upcoming: "PRÓXIMOS DIAS", snooze: "Adiar",
        dateFmt: "{dow}, {d} de {month} de {y}",
        months: ["janeiro", "fevereiro", "março", "abril", "maio", "junho",
                 "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"],
        daysShort: ["dom.", "seg.", "ter.", "qua.", "qui.", "sex.", "sáb."],
        daysLong: ["domingo", "segunda-feira", "terça-feira", "quarta-feira",
                   "quinta-feira", "sexta-feira", "sábado"],
        header: ["S", "T", "Q", "Q", "S", "S", "D"]
    },
    th: {
        events: "กิจกรรม", none: "ไม่มีกิจกรรม", open: "เปิด Luma",
        today: "วันนี้", allDay: "ทั้งวัน",
        upcoming: "วันถัดไป", snooze: "เลื่อน",
        dateFmt: "{dow} {d} {month} {y}",
        months: ["มกราคม", "กุมภาพันธ์", "มีนาคม", "เมษายน", "พฤษภาคม",
                 "มิถุนายน", "กรกฎาคม", "สิงหาคม", "กันยายน", "ตุลาคม",
                 "พฤศจิกายน", "ธันวาคม"],
        daysShort: ["อา.", "จ.", "อ.", "พ.", "พฤ.", "ศ.", "ส."],
        daysLong: ["วันอาทิตย์", "วันจันทร์", "วันอังคาร", "วันพุธ",
                   "วันพฤหัสบดี", "วันศุกร์", "วันเสาร์"],
        header: ["จ", "อ", "พ", "พ", "ศ", "ส", "อ"]
    },
    zh: {
        events: "事件", none: "没有事件", open: "打开 Luma",
        today: "今天", allDay: "全天",
        upcoming: "接下来", snooze: "稍后",
        dateFmt: "{y}年{month}{d}日 {dow}",
        months: ["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月",
                 "9月", "10月", "11月", "12月"],
        daysShort: ["日", "一", "二", "三", "四", "五", "六"],
        daysLong: ["星期日", "星期一", "星期二", "星期三", "星期四",
                   "星期五", "星期六"],
        header: ["一", "二", "三", "四", "五", "六", "日"]
    }
};

function normLang(code) {
    var value = String(code || "").toLowerCase();
    value = value.split("_")[0].split("-")[0];
    return LANGS[value] ? value : "en";
}

// config = contenu de ~/.config/luma/config.json, localeName = Qt.locale().name
function detectLang(config, localeName) {
    var pref = (config && config.language) ? String(config.language) : "auto";
    if (!pref || pref === "auto") {
        pref = String(localeName || "en");
    }
    return normLang(pref);
}

function langOf(lang) {
    return LANGS[normLang(lang)];
}

function tr(lang, key) {
    var table = langOf(lang);
    return table[key] !== undefined ? String(table[key]) : String(key);
}

function weekdays(lang) {
    return langOf(lang).header;
}

var COLORS = {
    "blue": "#3584e4",
    "green": "#2ec27e",
    "yellow": "#f5c211",
    "orange": "#ff7800",
    "red": "#e01b24",
    "purple": "#9141ac",
    "pink": "#e6219a",
    "teal": "#26a269",
    "gray": "#9a9996"
};

// ============================================================
// Dates (nombres de jours depuis l'époque, en UTC : pas de décalage)
// ============================================================
function pad2(n) {
    return (n < 10 ? "0" : "") + n;
}

function isoOfDate(d) {
    return d.getFullYear() + "-" + pad2(d.getMonth() + 1) + "-" + pad2(d.getDate());
}

function isoOfNum(n) {
    var d = new Date(n * 86400000);
    return d.getUTCFullYear() + "-" + pad2(d.getUTCMonth() + 1) + "-" + pad2(d.getUTCDate());
}

function numOfIso(iso) {
    var p = String(iso || "").split("-");
    if (p.length !== 3) {
        return null;
    }
    var y = parseInt(p[0], 10);
    var m = parseInt(p[1], 10);
    var d = parseInt(p[2], 10);
    if (!y || !m || !d) {
        return null;
    }
    return Math.round(Date.UTC(y, m - 1, d) / 86400000);
}

function weekdayNum(n) {
    return new Date(n * 86400000).getUTCDay();          // 0 = dimanche
}

function mondayOf(n) {
    var wd = weekdayNum(n);
    return n - ((wd + 6) % 7);
}

function monthOfNum(n) {
    var d = new Date(n * 86400000);
    return d.getUTCFullYear() * 12 + d.getUTCMonth();
}

function monthOfYear(n) {
    return new Date(n * 86400000).getUTCMonth();
}

function yearOfNum(n) {
    return new Date(n * 86400000).getUTCFullYear();
}

function dayOfNum(n) {
    return new Date(n * 86400000).getUTCDate();
}

// ============================================================
// Formatage
// ============================================================
function hhmm(d) {
    return pad2(d.getHours()) + ":" + pad2(d.getMinutes());
}

function shortDate(d, lang) {
    var table = langOf(lang);
    return table.daysShort[d.getDay()] + " " + d.getDate();
}

function monthTitle(year, month, lang) {
    var table = langOf(lang);
    return table.months[month] + " " + year;
}

function dayNumber(iso) {
    var n = numOfIso(iso);
    return n === null ? "" : String(dayOfNum(n));
}

function longDate(iso, lang) {
    var n = numOfIso(iso);
    if (n === null) {
        return "";
    }
    var table = langOf(lang);
    var d = new Date(n * 86400000);
    var fmt = table.dateFmt || "{dow} {d} {month} {y}";
    return fmt.replace("{dowShort}", table.daysShort[d.getUTCDay()])
              .replace("{dow}", table.daysLong[d.getUTCDay()])
              .replace("{d}", String(d.getUTCDate()))
              .replace("{month}", table.months[d.getUTCMonth()])
              .replace("{y}", String(d.getUTCFullYear()));
}

function colorOf(name) {
    return COLORS[String(name || "").toLowerCase()] || COLORS["blue"];
}

// Le dock n'a pas de police emoji : les drapeaux et pictogrammes sortent en
// carrés vides. On garde le texte, on retire ces caractères décoratifs.
function cleanTitle(text) {
    var source = String(text || "");
    var out = "";

    for (var i = 0; i < source.length; i++) {
        var code = source.charCodeAt(i);
        if (code >= 0xD800 && code <= 0xDFFF) {      // emoji hors plan de base
            continue;
        }
        if (code === 0x200D || code === 0xFE0F || code === 0x20E3) {
            continue;                               // liaisons et variantes
        }
        if (code >= 0x2600 && code <= 0x27BF) {      // symboles et dingbats
            continue;
        }
        out += source.charAt(i);
    }

    return out.replace(/\s+/g, " ").trim();
}

// ============================================================
// Lecture du cache
// ============================================================
// Qt ne lit les fichiers que par un nom relatif au dossier du plugin
// (install.sh y place un lien vers le cache de Luma).
function readCache(name) {
    if (!name) {
        return null;
    }
    var xhr = new XMLHttpRequest();
    try {
        xhr.open("GET", name, false);
        xhr.send(null);
        var text = xhr.responseText;
        if (!text) {
            return null;
        }
        return JSON.parse(text);
    } catch (e) {
        // Fichier absent (dock.json) ou lecture refusée : pas de données.
        return null;
    }
}

// ============================================================
// RRULE
// ============================================================
function parseRule(rrule) {
    var rule = { freq: "", interval: 1, byday: [], bymonthday: [], until: null };
    var parts = String(rrule || "").split(";");
    for (var i = 0; i < parts.length; i++) {
        var kv = parts[i].split("=");
        var key = String(kv[0] || "").toUpperCase();
        var val = String(kv[1] || "");
        if (key === "FREQ") {
            rule.freq = val.toUpperCase();
        } else if (key === "INTERVAL") {
            rule.interval = Math.max(1, parseInt(val, 10) || 1);
        } else if (key === "BYDAY") {
            var days = val.split(",");
            for (var j = 0; j < days.length; j++) {
                var code = days[j].trim().toUpperCase().slice(-2);
                if (CODES[code] !== undefined) {
                    rule.byday.push(CODES[code]);
                }
            }
        } else if (key === "BYMONTHDAY") {
            var md = val.split(",");
            for (var k = 0; k < md.length; k++) {
                var v = parseInt(md[k], 10);
                if (v) {
                    rule.bymonthday.push(v);
                }
            }
        } else if (key === "UNTIL") {
            rule.until = val;
        }
    }
    return rule;
}

function untilDay(until) {
    var s = String(until || "");
    if (s.length < 8) {
        return null;
    }
    return numOfIso(s.slice(0, 4) + "-" + s.slice(4, 6) + "-" + s.slice(6, 8));
}

function matchesRule(rule, start, occ) {
    var interval = rule.interval || 1;
    var wdStart = weekdayNum(start);
    var wdOcc = weekdayNum(occ);

    if (rule.freq === "DAILY") {
        if ((occ - start) % interval !== 0) {
            return false;
        }
        return rule.byday.length === 0 || rule.byday.indexOf(wdOcc) >= 0;
    }
    if (rule.freq === "WEEKLY") {
        var weeks = Math.round((mondayOf(occ) - mondayOf(start)) / 7);
        if (weeks < 0 || weeks % interval !== 0) {
            return false;
        }
        return rule.byday.length ? rule.byday.indexOf(wdOcc) >= 0 : wdOcc === wdStart;
    }
    if (rule.freq === "MONTHLY") {
        var months = monthOfNum(occ) - monthOfNum(start);
        if (months < 0 || months % interval !== 0) {
            return false;
        }
        var wanted = rule.bymonthday.length ? rule.bymonthday : [dayOfNum(start)];
        return wanted.indexOf(dayOfNum(occ)) >= 0;
    }
    if (rule.freq === "YEARLY") {
        var years = yearOfNum(occ) - yearOfNum(start);
        if (years < 0 || years % interval !== 0) {
            return false;
        }
        return monthOfYear(occ) === monthOfYear(start) && dayOfNum(occ) === dayOfNum(start);
    }
    return false;
}

// ============================================================
// Sélection des événements d'un jour
// ============================================================
function inSpan(ev, target) {
    var start = numOfIso(ev.date);
    if (start === null) {
        return false;
    }
    var end = numOfIso(ev.end_date || ev.date);
    if (end === null || end < start) {
        end = start;
    }
    return target >= start && target <= end;
}

function isExcluded(ev, occ) {
    var ex = ev.exdate || [];
    var iso = isoOfNum(occ);
    for (var i = 0; i < ex.length; i++) {
        if (String(ex[i]).slice(0, 10) === iso) {
            return true;
        }
    }
    return false;
}

function ruleOccursOn(ev, target, replaced) {
    var start = numOfIso(ev.date);
    if (start === null || target < start) {
        return false;
    }
    var end = numOfIso(ev.end_date || ev.date);
    var span = (end !== null && end > start) ? (end - start) : 0;
    var occ = target - span;
    if (occ < start) {
        return false;
    }
    if (replaced[(ev.uid || "") + "|" + isoOfNum(occ)]) {
        return false;
    }
    if (isExcluded(ev, occ)) {
        return false;
    }

    var rule = parseRule(ev.rrule);
    if (!rule.freq) {
        return false;
    }
    var last = untilDay(rule.until);
    if (last !== null && occ > last) {
        return false;
    }
    return matchesRule(rule, start, occ);
}

function summary(ev, iso, lang) {
    var time = ev.time_str || "";
    var end = ev.end_time_str || "";
    var label = time ? (time + (end && end !== time ? " – " + end : ""))
                    : tr(lang, "allDay");
    return {
        uid: ev.uid || "",
        title: cleanTitle(ev.title),
        allDay: !time,
        sortKey: time || "00:00",
        timeLabel: label,
        color: colorOf(ev.color),
        iso: iso
    };
}

function eventsOn(events, iso, lang) {
    var out = [];
    var target = numOfIso(iso);
    if (!events || target === null) {
        return out;
    }

    // Les occurrences modifiées (recurrence_id) remplacent celle de la série.
    var replaced = {};
    var i;
    for (i = 0; i < events.length; i++) {
        var ev = events[i];
        if (ev && ev.recurrence_id) {
            replaced[(ev.uid || "") + "|" + ev.recurrence_id] = true;
        }
    }

    for (i = 0; i < events.length; i++) {
        var e = events[i];
        if (!e || !e.date) {
            continue;
        }
        var found = false;
        if (e.rrule && !e.recurrence_id) {
            found = ruleOccursOn(e, target, replaced);
        } else {
            found = inSpan(e, target);
        }
        if (found) {
            out.push(summary(e, iso, lang));
        }
    }

    out.sort(function (a, b) {
        if (a.allDay !== b.allDay) {
            return a.allDay ? -1 : 1;
        }
        if (a.sortKey !== b.sortKey) {
            return a.sortKey < b.sortKey ? -1 : 1;
        }
        return a.title < b.title ? -1 : (a.title > b.title ? 1 : 0);
    });
    return out;
}

function hasEventsOn(events, iso) {
    return eventsOn(events, iso).length > 0;
}

// ============================================================
// Grille du mois (semaine du lundi, 42 cases)
// ============================================================
function monthGrid(year, month, events) {
    var first = Math.round(Date.UTC(year, month, 1) / 86400000);
    var offset = (weekdayNum(first) + 6) % 7;
    var here = year * 12 + month;
    var cells = [];

    for (var i = 0; i < 42; i++) {
        var n = first - offset + i;
        var d = new Date(n * 86400000);
        var iso = isoOfNum(n);
        cells.push({
            iso: iso,
            day: d.getUTCDate(),
            inMonth: (d.getUTCFullYear() * 12 + d.getUTCMonth()) === here,
            hasEvents: hasEventsOn(events, iso)
        });
    }
    return cells;
}
