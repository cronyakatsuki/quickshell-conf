// Small text helpers, shared by all widgets. A singleton so anything can
// just call Format.truncate(...) without passing instances around.
pragma Singleton

import QtQuick

QtObject {
  function truncate(s, n) {
    return s.length > n ? s.slice(0, n - 3) + "…" : s;
  }
}
