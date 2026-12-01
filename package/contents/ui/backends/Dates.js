.pragma library

// Due dates are stored as local calendar days, "YYYY-MM-DD", so they sort and
// compare as plain strings and never shift with the time zone.

function pad(n) { return (n < 10 ? "0" : "") + n }

function iso(d) { return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate()) }

function today() { return iso(new Date()) }

function parse(s) {
    const p = s.split("-");
    return new Date(Number(p[0]), Number(p[1]) - 1, Number(p[2]));
}

function addDays(s, n) {
    const d = parse(s);
    d.setDate(d.getDate() + n);
    return iso(d);
}

// Whole days from `from` to `to` (both "YYYY-MM-DD").
function daysBetween(from, to) {
    return Math.round((parse(to) - parse(from)) / 86400000);
}

function isOverdue(due, todayIso) { return !!due && due < todayIso }
