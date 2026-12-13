// The clock. Time is a singleton that ticks once a minute and this just
// displays it — nothing ticking in here. No underline because a clock
// is not a stat, it is just there to be read.
import qs.services
import qs.components

Indicator {
  label: Time.time
  accent: Theme.lavender
  spacing: 0
}
