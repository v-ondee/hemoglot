hello = Hello, { $name }!
unread = { $count ->
    [one] You have { $count } unread message.
   *[other] You have { $count } unread messages.
}
meeting = We meet on { DATETIME($when, dateStyle: "full", timeStyle: "full") }.
goodbye = See you soon.
