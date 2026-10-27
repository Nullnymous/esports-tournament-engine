// utils/http.js - small helpers shared by every controller

// turn a route param / body field into a positive whole number, or null
function toId(value) {
  const n = Number(value);
  return Number.isInteger(n) && n > 0 ? n : null;
}

// whole number >= 0, or null
function toCount(value) {
  const n = Number(value);
  return Number.isInteger(n) && n >= 0 ? n : null;
}

// 'YYYY-MM-DD' that is a real date
function isDate(value) {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value)) return false;
  const d = new Date(value + 'T00:00:00Z');
  return !Number.isNaN(d.getTime()) && d.toISOString().slice(0, 10) === value;
}

// log the real error for us, send a generic message to the browser
// (never send err.message - it can show table / column names)
function fail(res, err) {
  console.error(err);
  res.status(500).json({ error: 'Something went wrong. Please try again later.' });
}

// foreign key errors (short codes for the app account, long ones for root)
//   1452 / 1216 : the parent row does not exist
//   1451 / 1217 : other rows still point at this one
const isFkMissing = (err) => err.errno === 1452 || err.errno === 1216;
const isFkInUse = (err) => err.errno === 1451 || err.errno === 1217;
const isDuplicate = (err) => err.code === 'ER_DUP_ENTRY';
const isCheckFailed = (err) => err.errno === 3819;
const isSignal = (err) => err.sqlState === '45000';   // SIGNAL from our trigger

module.exports = { toId, toCount, isDate, fail, isFkMissing, isFkInUse, isDuplicate, isCheckFailed, isSignal };
