.pragma library

// Month / day / year progress math, shared by the dock tiles and the popup.
// kind: "month" | "day" | "year"; now: a Date.

function total(kind, now) {
    if (kind === "month")
        return new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate();
    return kind === "day" ? 24 : 52;
}

// "HH:MM" (24:00 allowed) -> minutes since midnight, or fallback when it is not a time.
function minutesOf(text, fallback) {
    const m = /^(\d{1,2}):(\d{2})$/.exec(String(text || "").trim());
    if (!m)
        return fallback;
    const h = Number(m[1]), mi = Number(m[2]);
    if (h > 24 || mi > 59 || (h === 24 && mi > 0))
        return fallback;
    return h * 60 + mi;
}

// Progress through the day between startText and endText. Outside the window it is
// 0% before the start and 100% after the end; an empty or backwards window is the
// whole day, which is also what happens when no window is given.
function dayFraction(now, startText, endText) {
    const start = minutesOf(startText, 0);
    const end = minutesOf(endText, 1440);
    const s = end > start ? start : 0;
    const e = end > start ? end : 1440;
    const minutes = now.getHours() * 60 + now.getMinutes() + now.getSeconds() / 60;
    return Math.max(0, Math.min(1, (minutes - s) / (e - s)));
}

function fraction(kind, now, dayStart, dayEnd) {
    const minutes = now.getHours() * 60 + now.getMinutes();
    if (kind === "month")
        return (now.getDate() - 1 + minutes / 1440) / total(kind, now);
    if (kind === "day")
        return dayFraction(now, dayStart, dayEnd);
    const start = new Date(now.getFullYear(), 0, 1);
    const end = new Date(now.getFullYear() + 1, 0, 1);
    return (now - start) / (end - start);
}

function caption(kind, now) {
    if (kind === "month")
        return Qt.formatDate(now, "MMM yyyy");
    return kind === "day" ? Qt.formatDate(now, "MMM d") : Qt.formatDate(now, "yyyy");
}
