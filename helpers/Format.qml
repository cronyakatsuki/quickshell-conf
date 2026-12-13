pragma Singleton

import QtQuick

QtObject {
  function truncate(s, n) {
    return s.length > n ? s.slice(0, n - 3) + "…" : s;
  }
}
