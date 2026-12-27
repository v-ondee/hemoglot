# `goodbye` is left out to show the fallback to English.
hello = Bonjour, { $name } !
unread = { $count ->
    [one] Vous avez { $count } message non lu.
   *[other] Vous avez { $count } messages non lus.
}
meeting = Rendez-vous le { DATETIME($when, dateStyle: "full", timeStyle: "full") }.
